#!/usr/bin/env ruby
# frozen_string_literal: true

# Dummy scraper: if this runs and saves records, headless Chrome, chromedriver, selenium-webdriver
# and capybara all work on morph.io, including waiting for content that JavaScript adds over time.
#
# The test page (docs/ in this repo, served by GitHub Pages) adds one card every 500ms after
# Generate is clicked, then a "That's all folks!" div. Mechanize would see none of it.

Bundler.require

require "capybara"
require "selenium-webdriver"
require "scraperwiki"
require "scraper_utils"

# Drives the test page with headless Chrome via Capybara, the same way the multiple_dxp_t1 and
# multiple_cianywhere scrapers do
class Scraper
  URL = ENV.fetch("CHECK_AJAX_URL", "https://ianheggie-oaf.github.io/check-ajax-scraper/")
  COUNT = 5
  # 5 cards at 500ms each takes about 3 seconds, longer than Capybara's usual 2 second default,
  # so this only passes if the explicit wait below really waits
  MAX_WAIT_TIME = ENV.fetch("MORPH_MAX_WAIT_TIME", 60).to_i

  def self.register_driver
    headless = ENV["NOT_HEADLESS"].to_s == ""
    Capybara.register_driver :chrome do |app|
      options = ::Selenium::WebDriver::Chrome::Options.new
      options.add_argument("--no-sandbox")
      options.add_argument("--headless") if headless
      options.add_argument("--disable-dev-shm-usage")
      options.add_argument("--disable-accelerated-2d-canvas")
      options.add_argument("--no-first-run")
      options.add_argument("--disable-gpu")
      Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
    end
    # No implicit waiting: only the explicit wait for #end is allowed to wait
    Capybara.default_max_wait_time = 0
  end

  def self.browser_versions(session)
    capabilities = session.driver.browser.capabilities
    chromedriver = capabilities["chrome"]&.fetch("chromedriverVersion", nil).to_s.split.first
    "Chrome #{capabilities.browser_version}, chromedriver #{chromedriver}"
  end

  def self.scrape_cards(session)
    session.visit(URL)
    session.fill_in("count", with: COUNT.to_s)
    session.click_button("Generate")

    # The page adds content over time, so the end marker must not be there yet
    raise "#end appeared immediately: the page is not adding content over time" if session.has_css?("#end")
    raise "#end never appeared within #{MAX_WAIT_TIME}s" unless session.has_css?("#end", wait: MAX_WAIT_TIME)

    cards = session.all(".application")
    raise "Expected #{COUNT} cards once #end appeared, found #{cards.size}" unless cards.size == COUNT

    cards.map do |card|
      %w[reference address description date-received].to_h { |name| [name, card.find(".#{name}").text.strip] }
    end
  end

  def self.record_for(card, versions)
    {
      "council_reference" => card["reference"],
      "address" => card["address"],
      "description" => "#{card['description']} in #{versions}",
      "info_url" => URL,
      "date_scraped" => Date.today.to_s,
      "date_received" => card["date-received"],
    }
  end

  def self.run
    register_driver
    session = Capybara::Session.new(:chrome)
    begin
      versions = browser_versions(session)
      puts "Using #{versions}"
      cards = scrape_cards(session)
    ensure
      session.quit
    end

    cards.each { |card| ScraperUtils::DbUtils.save_record(record_for(card, versions)) }
    ScraperWiki.select("* FROM data").each { |row| puts row }
    puts "Finished - added #{cards.size} records"
  end
end

# Run the scraper whilst allowing this file to be required in tests without auto-execution
Scraper.run if __FILE__ == $PROGRAM_NAME

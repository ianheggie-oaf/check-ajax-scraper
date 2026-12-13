This is a scraper that runs on [Morph](https://morph.io). To get started [see the documentation](https://morph.io/documentation)

It checks that a headless browser works on morph.io: Chrome, chromedriver, selenium-webdriver and capybara, set up the same way as the `multiple_dxp_t1` and `multiple_cianywhere` scrapers.

## How it works

`docs/` holds a small test page, published with GitHub Pages at <https://ianheggie-oaf.github.io/check-ajax-scraper/>. Enter a number, click Generate, and the page adds that many fictional application cards, one every 500ms, followed by a "That's all folks!" div. None of it is in the HTML, so only a real browser sees it.

The scraper enters 5, clicks Generate, checks the end div is not there straight away, waits for it, then checks there are exactly 5 cards. Each record notes the Chrome and chromedriver versions used.

## Running it

    bundle exec ruby scraper.rb

Expected output ends with:

    Finished - added 5 records

To test changes to the page before publishing them, serve `docs/` locally and point the scraper at it:

    (cd docs && python3 -m http.server 8765) &
    CHECK_AJAX_URL=http://127.0.0.1:8765/ bundle exec ruby scraper.rb

Set `NOT_HEADLESS=1` to watch the browser.

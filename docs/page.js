// Adds N fictional application cards, one every DELAY_MS, then an end marker.
// A scraper must wait for #end, then check there are exactly N cards.
"use strict";

const DELAY_MS = 500;

function isoDate(daysFromToday) {
  const date = new Date();
  date.setDate(date.getDate() + daysFromToday);
  return date.toISOString().slice(0, 10);
}

function field(list, label, value, className) {
  const dt = document.createElement("dt");
  dt.textContent = label;
  const dd = document.createElement("dd");
  dd.className = className;
  dd.textContent = value;
  list.append(dt, dd);
}

function card(n) {
  const div = document.createElement("div");
  div.className = "application";
  const list = document.createElement("dl");
  field(list, "Reference", `check-ajax-${n}`, "reference");
  field(list, "Address", `${n} Fictional Street SAMPLEVILLE NSW 9999`, "address");
  field(list, "Description", `Build ${n} gigantic bikesheds rendered by JavaScript`, "description");
  field(list, "Lodged", isoDate(-n), "date-received");
  div.append(list);
  return div;
}

let timer = null;

function generate(count) {
  clearInterval(timer); // clicking Generate again starts over
  const results = document.getElementById("results");
  results.replaceChildren();
  let n = 0;
  timer = setInterval(() => {
    n += 1;
    if (n <= count) {
      results.append(card(n));
      return;
    }
    clearInterval(timer);
    const end = document.createElement("div");
    end.id = "end";
    end.textContent = "That's all folks!";
    results.append(end);
  }, DELAY_MS);
}

document.getElementById("generate-form").addEventListener("submit", (event) => {
  event.preventDefault();
  const count = parseInt(document.getElementById("count").value, 10);
  if (count > 0) generate(count);
});

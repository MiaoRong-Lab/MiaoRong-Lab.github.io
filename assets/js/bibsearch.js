import { highlightSearchTerm } from "./highlight-search-term.js";

const controls = document.querySelector(".bibsearch");
const input = document.getElementById("bibsearch");
const year = document.getElementById("paper-year");
const venue = document.getElementById("paper-venue");
const reset = document.getElementById("paper-clear");
const normalize = (s) => s.trim().toLowerCase().replace(/\s+/g, " ");
const { leader, students } = JSON.parse(controls.dataset.members);
const aliases = [leader, ...students].map(({ zh, en }) => [zh, normalize(en)]);
const papers = Array.from(document.querySelectorAll("ol.bibliography > li"), (item) => {
  const card = item.querySelector(".publication-card");
  const authors = normalize(card.querySelector(".author").textContent);
  const names = aliases.filter(([zh, en]) => authors.includes(zh) || authors.includes(en)).flat();
  return { item, ...card.dataset, text: normalize([card.textContent, ...names].join(" ")) };
});

function addOptions(select, key) {
  const values = [...new Set(papers.map((paper) => paper[key]).filter(Boolean))];
  values.sort((a, b) => (key === "year" ? Number(b) - Number(a) : a.localeCompare(b)));
  for (const value of values) select.add(new Option(value, value));
}
addOptions(year, "year");
addOptions(venue, "venue");

function filter() {
  const query = normalize(input.value);
  let count = 0;
  for (const paper of papers) {
    const match = (!year.value || year.value === paper.year) && (!venue.value || venue.value === paper.venue) && paper.text.includes(query);
    paper.item.hidden = !match;
    if (match) count++;
  }
  for (const list of document.querySelectorAll("ol.bibliography")) {
    list.hidden = !list.querySelector("li:not([hidden])");
    const heading = list.previousElementSibling;
    if (heading?.matches("h2.bibliography")) heading.hidden = list.hidden;
  }
  reset.disabled = !query && !year.value && !venue.value;
  const english = document.documentElement.lang === "en";
  const status = document.getElementById("paper-count");
  if (reset.disabled) {
    status.textContent = "";
  } else if (count === 0) {
    status.textContent = english ? "No matching publications. Try different filters." : "未找到匹配的论文，请调整筛选条件。";
  } else {
    status.textContent = english ? `Showing ${count} of ${papers.length} publications` : `显示 ${count} / ${papers.length} 篇论文`;
  }
  highlightSearchTerm({ search: query, selector: ".bibliography > li:not([hidden])" });
}

function update() {
  const url = new URL(location.href);
  for (const [name, value] of [
    ["q", input.value.trim()],
    ["year", year.value],
    ["venue", venue.value],
  ]) {
    if (value) url.searchParams.set(name, value);
    else url.searchParams.delete(name);
  }
  url.hash = "";
  history.replaceState(history.state, "", url);
  window.dispatchEvent(new Event("publicationfilters"));
  filter();
}

function restore() {
  const params = new URLSearchParams(location.search);
  // Keep old author links and direct links to a paper working.
  let hash = location.hash.slice(1);
  try {
    hash = decodeURIComponent(hash);
  } catch {
    // Preserve a literal percent sign in legacy links.
  }
  const target = document.getElementById(hash);
  const card = target?.closest(".publication-card");
  input.value = hash ? (target ? "" : hash) : params.get("q") || "";
  year.value = hash ? "" : params.get("year") || "";
  venue.value = hash ? "" : params.get("venue") || "";
  if (!year.value) year.selectedIndex = 0;
  if (!venue.value) venue.selectedIndex = 0;
  filter();
  card?.scrollIntoView();
}

input.addEventListener("input", (event) => {
  if (!event.isComposing) update();
});
input.addEventListener("compositionend", update);
year.addEventListener("change", update);
venue.addEventListener("change", update);
reset.addEventListener("click", () => {
  input.value = year.value = venue.value = "";
  update();
  input.focus();
});
window.addEventListener("hashchange", restore);
window.addEventListener("popstate", restore);
controls.hidden = false;
restore();

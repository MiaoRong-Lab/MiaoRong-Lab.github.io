const ninjaKeys = document.querySelector("ninja-keys");
const searchButton = document.querySelector("#search-toggle");
let loadingSearch = false;

// Once upgraded, ninja-keys handles its own shortcuts, including closing the palette.
function firstSearchShortcut(event) {
  if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "k" && !event.altKey && !event.shiftKey) {
    event.preventDefault();
    openSearchModal();
  }
}

async function openSearchModal() {
  if (loadingSearch) return;
  loadingSearch = true;
  searchButton.setAttribute("aria-busy", "true");
  try {
    const nav = $("#navbarNav");
    if (nav.hasClass("show")) nav.collapse("hide");

    await import(ninjaKeys.dataset.module);
    document.removeEventListener("keydown", firstSearchShortcut);
    ninjaKeys.classList.toggle("dark", determineComputedTheme() === "dark");
    await ninjaKeys.updateComplete;
    ninjaKeys.open();
  } catch (error) {
    console.error("Could not open site search", error);
    window.alert(document.documentElement.lang === "en" ? "Search failed to load. Please refresh the page." : "搜索加载失败，请刷新页面后重试。");
  } finally {
    loadingSearch = false;
    searchButton.removeAttribute("aria-busy");
  }
}

document.addEventListener("keydown", firstSearchShortcut);

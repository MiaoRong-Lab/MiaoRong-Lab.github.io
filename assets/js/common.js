// Preserve the current section or publication filters when switching languages.
function syncLanguageLink() {
  const link = document.querySelector(".language-link");
  if (!link) return;
  const target = new URL(link.href);
  target.search = location.search;
  target.hash = location.hash;
  link.href = target;
}
syncLanguageLink();
window.addEventListener("publicationfilters", syncLanguageLink);
window.addEventListener("hashchange", syncLanguageLink);
window.addEventListener("popstate", syncLanguageLink);

$(document).ready(function () {
  $("[data-publication-panel]").on("click", function () {
    const entry = this.closest(".publication-card");
    const expand = this.getAttribute("aria-expanded") === "false";
    entry.querySelectorAll("[data-publication-panel]").forEach((button) => {
      const open = button === this && expand;
      button.setAttribute("aria-expanded", String(open));
      document.getElementById(button.getAttribute("aria-controls"))?.classList.toggle("open", open);
    });
  });
  $("a").removeClass("waves-effect waves-light");

  // bootstrap-toc
  if ($("#toc-sidebar").length) {
    // remove related publications years from the TOC
    $(".publications h2").each(function () {
      $(this).attr("data-toc-skip", "");
    });
    var navSelector = "#toc-sidebar";
    var $myNav = $(navSelector);
    Toc.init($myNav);
    $("body").scrollspy({
      target: navSelector,
      offset: 100,
    });
  }

  // add css to jupyter notebooks
  const cssLink = document.createElement("link");
  cssLink.href = "../css/jupyter.css";
  cssLink.rel = "stylesheet";
  cssLink.type = "text/css";

  let jupyterTheme = determineComputedTheme();

  $(".jupyter-notebook-iframe-container iframe").each(function () {
    $(this).contents().find("head").append(cssLink);

    if (jupyterTheme == "dark") {
      $(this).bind("load", function () {
        $(this).contents().find("body").attr({
          "data-jp-theme-light": "false",
          "data-jp-theme-name": "JupyterLab Dark",
        });
      });
    }
  });

  // trigger popovers
  $('[data-toggle="popover"]').popover({
    trigger: "hover",
  });
});

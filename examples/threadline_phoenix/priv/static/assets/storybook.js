import "./operator-interactions.js";

const sidebar = document.getElementById("psb-sidebar");

// PhoenixStorybook 1.2 renders folder rows as disclosure toggles. Give the
// label a link to the folder while leaving its caret on the native toggle.
function linkComponentFolders() {
  for (const row of sidebar.querySelectorAll('[phx-value-path^="/dev/storybook/components/"]')) {
    const path = row.getAttribute("phx-value-path");
    const label = row.querySelector(":scope > span:last-child");
    if (!label || !/^\/dev\/storybook\/components\/[^/]+$/.test(path)) continue;

    const link = document.createElement("a");
    link.href = path;
    link.dataset.phxLink = "patch";
    link.dataset.phxLinkState = "push";
    link.className = label.className + " psb-folder-link";
    link.textContent = label.textContent.trim();
    label.replaceWith(link);
  }
}

if (sidebar) {
  linkComponentFolders();
  new MutationObserver(linkComponentFolders).observe(sidebar, { childList: true, subtree: true });
}

const screenPreview = "[data-threadline-screen-preview]";

// Static links can show hover without offering a destination or a tab stop.
function preparePreviewLink(link) {
  if (!link.matches("a[inert]") || !link.closest(screenPreview)) return;

  for (const attribute of ["href", "data-phx-link", "data-phx-link-state", "phx-click", "tabindex"]) {
    link.removeAttribute(attribute);
  }
  link.setAttribute("role", "link");
  link.setAttribute("aria-disabled", "true");
  link.setAttribute("data-threadline-preview-link", "");
  link.removeAttribute("inert");
}

function preparePreviewLinks(root) {
  if (root instanceof Element) preparePreviewLink(root);
  root.querySelectorAll?.("a[inert]").forEach(preparePreviewLink);
}

preparePreviewLinks(document);
new MutationObserver((records) => {
  for (const record of records) {
    if (record.type === "attributes") preparePreviewLink(record.target);
    else record.addedNodes.forEach(preparePreviewLinks);
  }
}).observe(document.body, {
  subtree: true,
  childList: true,
  attributeFilter: ["inert"],
});

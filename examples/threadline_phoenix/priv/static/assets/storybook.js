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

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

// Primitive state index: link each variation from a compact jump list at the
// top of the story, so reviewers can reach the happy, error, and boundary
// states without scrolling the whole page.
function installVariationNav() {
  for (const container of document.querySelectorAll('[id^="story-variations-"]')) {
    const blocks = [...container.querySelectorAll(":scope > .psb-variation-block")];
    const entries = blocks
      .map((block) => ({
        id: block.id,
        label: block.querySelector(".psb-variation-anchor-link")?.textContent?.trim() ?? "",
      }))
      .filter((entry) => entry.id && entry.label);
    const signature = JSON.stringify(entries);
    const existing = container.querySelector(":scope > .tl-storybook-variation-nav");

    if (entries.length < 2) {
      existing?.remove();
      continue;
    }
    if (existing?.dataset.signature === signature) continue;

    const nav = document.createElement("nav");
    nav.className = "tl-storybook-variation-nav";
    nav.dataset.signature = signature;
    nav.setAttribute("aria-label", "States");

    for (const entry of entries) {
      const link = document.createElement("a");
      link.href = `#${entry.id}`;
      link.textContent = entry.label;
      nav.append(link);
    }

    if (existing) existing.replaceWith(nav);
    else container.prepend(nav);
  }
}

// Section stories mark their wrapper with psb-section-states. Build the same
// pill jump list from the section titles so every section page navigates the
// same way as a screen page.
function installFlowNav() {
  for (const container of document.querySelectorAll(".psb-section-states")) {
    const sections = [...container.querySelectorAll(":scope > section.psb-user-flow__step[id]")];
    const entries = sections
      .map((section) => ({
        id: section.id,
        label: section.querySelector(".psb-user-flow__step-title")?.textContent?.trim() ?? "",
      }))
      .filter((entry) => entry.id && entry.label);
    const signature = JSON.stringify(entries);
    const existing = container.querySelector(":scope > .tl-storybook-variation-nav");

    if (entries.length < 2) {
      existing?.remove();
      continue;
    }
    if (existing?.dataset.signature === signature) continue;

    const nav = document.createElement("nav");
    nav.className = "tl-storybook-variation-nav";
    nav.dataset.signature = signature;
    nav.setAttribute("aria-label", "States");

    for (const entry of entries) {
      const link = document.createElement("a");
      link.href = `#${entry.id}`;
      link.textContent = entry.label;
      nav.append(link);
    }

    if (existing) existing.replaceWith(nav);
    else container.prepend(nav);
  }
}

function installStorybookNavs() {
  installVariationNav();
  installFlowNav();
}

installStorybookNavs();
new MutationObserver(installStorybookNavs).observe(document.body, {
  subtree: true,
  childList: true,
  characterData: true,
});

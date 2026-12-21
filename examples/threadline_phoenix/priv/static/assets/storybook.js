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

// State index: a compact button group at the top of any story that renders more
// than one state. Exactly one button is current; clicking it selects the state
// and jumps to its anchor. This is Storybook chrome, so it uses psb- classes and
// never Threadline product classes or tokens.
function stateEntries(container) {
  if (container.matches('[id^="story-variations-"]')) {
    return [...container.querySelectorAll(":scope > .psb-variation-block")]
      .map((block) => ({
        id: block.id,
        label: block.querySelector(".psb-variation-anchor-link")?.textContent?.trim() ?? "",
      }))
      .filter((entry) => entry.id && entry.label);
  }

  return [...container.querySelectorAll(":scope > section.psb-user-flow__step[id]")]
    .map((section) => ({
      id: section.id,
      label: section.querySelector(".psb-user-flow__step-title")?.textContent?.trim() ?? "",
    }))
    .filter((entry) => entry.id && entry.label);
}

function selectState(nav, id) {
  for (const button of nav.querySelectorAll("button")) {
    if (button.dataset.stateTarget === id) button.setAttribute("aria-current", "true");
    else button.removeAttribute("aria-current");
  }

  document.getElementById(id)?.scrollIntoView({ block: "start" });
  history.replaceState(null, "", `#${id}`);
}

function installStateNav() {
  for (const container of document.querySelectorAll('[id^="story-variations-"], .psb-section-states')) {
    const entries = stateEntries(container);
    const signature = JSON.stringify(entries);
    const existing = container.querySelector(":scope > .psb-state-nav");

    if (entries.length < 2) {
      existing?.remove();
      continue;
    }
    if (existing?.dataset.signature === signature) continue;

    const nav = document.createElement("nav");
    nav.className = "psb-state-nav";
    nav.dataset.signature = signature;
    nav.setAttribute("aria-label", "States");

    for (const [index, entry] of entries.entries()) {
      const button = document.createElement("button");
      button.type = "button";
      button.dataset.stateTarget = entry.id;
      button.textContent = entry.label;
      if (index === 0) button.setAttribute("aria-current", "true");
      button.addEventListener("click", () => selectState(nav, entry.id));
      nav.append(button);
    }

    if (existing) existing.replaceWith(nav);
    else container.prepend(nav);
  }
}

// Every user flow gets the same vertical, unnumbered step list, generated from
// its step titles so a flow cannot ship without one or with a step missing.
function installFlowSteps() {
  for (const flow of document.querySelectorAll(".psb-user-flow")) {
    // Screen state pages use the state button group, not a step list.
    if (flow.classList.contains("psb-screen-states")) continue;

    const steps = [...flow.querySelectorAll(":scope > section.psb-user-flow__step[id]")];
    const existing = flow.querySelector(":scope > .psb-flow-steps");
    if (steps.length < 2) {
      existing?.remove();
      continue;
    }

    const signature = JSON.stringify(steps.map((step) => step.id));
    if (existing?.dataset.signature === signature) continue;

    const nav = document.createElement("nav");
    nav.className = "psb-flow-steps";
    nav.dataset.signature = signature;
    nav.setAttribute("aria-label", "Steps");

    const list = document.createElement("ul");
    list.className = "psb-user-flow__steps";
    for (const step of steps) {
      const item = document.createElement("li");
      const link = document.createElement("a");
      link.href = `#${step.id}`;
      link.textContent = step.querySelector(".psb-user-flow__step-title")?.textContent?.trim() ?? "";
      item.append(link);
      list.append(item);
    }
    nav.append(list);

    // Drop any hand-written list so the generated one is the only one.
    for (const old of flow.querySelectorAll(
      ":scope > .psb-flow-steps, :scope > nav:has(.psb-user-flow__steps), :scope > ul.psb-user-flow__steps, :scope > ol.psb-user-flow__steps",
    )) {
      old.remove();
    }
    flow.prepend(nav);
  }
}

// A static preview declares itself; the catalog says so once, above the frame,
// so no control inside has to look disabled to explain it.
function installStaticPreviewNotes() {
  for (const preview of document.querySelectorAll('[data-threadline-static-preview="true"]')) {
    const host = preview.parentElement;
    if (!host || host.querySelector(":scope > .psb-static-preview-note")) continue;

    const note = document.createElement("p");
    note.className = "psb-static-preview-note";
    note.textContent = "Static preview — controls show this state but don’t run.";
    host.insertBefore(note, preview);
  }
}

function installStorybookChrome() {
  installStateNav();
  installFlowSteps();
  installStaticPreviewNotes();
}

installStorybookChrome();
new MutationObserver(installStorybookChrome).observe(document.body, {
  subtree: true,
  childList: true,
  characterData: true,
});

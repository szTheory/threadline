(function () {
  if (window.__tlExportSearchBound) return;
  window.__tlExportSearchBound = true;

  const historySelector = ".tl-export-history";
  const inputSelector = "[data-tl-export-search]";

  function normalize(value) {
    return value.toLocaleLowerCase().replaceAll("_", " ");
  }

  function filter(history) {
    const input = history.querySelector(inputSelector);
    if (!input) return;

    input.closest("[data-tl-export-search-control]").hidden = false;
    const terms = normalize(input.value).trim().split(/\s+/).filter(Boolean);
    let hasMatches = false;

    for (const group of history.querySelectorAll("[data-tl-export-group]")) {
      let groupMatches = false;
      for (const job of group.querySelectorAll("[data-tl-export-match]")) {
        const value = normalize(job.dataset.tlExportMatch);
        job.hidden = !terms.every(term => value.includes(term));
        groupMatches ||= !job.hidden;
      }
      group.hidden = !groupMatches;
      hasMatches ||= groupMatches;
    }

    history.querySelector("[data-tl-export-empty]").hidden = hasMatches;
  }

  document.addEventListener("input", event => {
    if (event.target.matches?.(inputSelector)) filter(event.target.closest(historySelector));
  });

  function initialize() {
    document.querySelectorAll(historySelector).forEach(filter);

    // Reapply the current search when LiveView adds or replaces rows during a refresh.
    new MutationObserver(records => {
      const histories = new Set();
      for (const record of records) {
        const history = record.target.closest?.(historySelector);
        if (history) histories.add(history);
        for (const node of record.addedNodes) {
          if (node.matches?.(historySelector)) histories.add(node);
          node.querySelectorAll?.(historySelector).forEach(item => histories.add(item));
        }
      }
      histories.forEach(filter);
    }).observe(document.body, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["data-tl-export-match"]
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initialize, { once: true });
  } else {
    initialize();
  }
})();

(function () {
  if (window.__tlTimelineRowNavigationBound) return;
  window.__tlTimelineRowNavigationBound = true;
  document.documentElement.classList.add("tl-timeline-row-navigation");

  document.addEventListener("click", function (event) {
    if (event.defaultPrevented || event.button !== 0 ||
        event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;

    const row = event.target.closest?.(".threadline-ui .tl-timeline-row");
    if (!row || event.target.closest("a, button, input, select, textarea, label, summary, [role='button'], [data-tl-copy], [contenteditable]")) return;
    if (window.getSelection()?.isCollapsed === false) return;

    row.querySelector("a[data-tl-row-transaction]")?.click();
  });
})();

(function () {
  if (window.__tlOverlayBound) return;
  window.__tlOverlayBound = true;

  function resetTooltip(event) {
    var wrapper = event.target.closest?.(".threadline-ui .tl-tooltip-wrapper");
    if (wrapper && !wrapper.contains(event.relatedTarget)) {
      wrapper.removeAttribute("data-tl-tooltip-dismissed");
    }
  }

  document.addEventListener("pointerout", resetTooltip);
  document.addEventListener("focusout", resetTooltip);

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape") {
      var dismissedValueTooltip = false;
      document.querySelectorAll(".threadline-ui .tl-tooltip-wrapper:is(:hover, :focus-within)").forEach(function (wrapper) {
        if (wrapper.classList.contains("tl-value-tooltip") &&
            wrapper.querySelector(".tl-tooltip")?.getClientRects().length) {
          dismissedValueTooltip = true;
        }
        wrapper.setAttribute("data-tl-tooltip-dismissed", "");
      });
      if (dismissedValueTooltip) event.stopPropagation();
    }

    var menu = event.target.closest?.(".threadline-ui .tl-shadow-popover");
    if (!menu || !["ArrowDown", "ArrowUp", "Home", "End"].includes(event.key)) return;

    var items = Array.from(menu.querySelectorAll('[role="menuitem"]'));
    if (!items.length) return;

    event.preventDefault();
    var index = items.indexOf(event.target.closest('[role="menuitem"]'));
    if (event.key === "Home") index = 0;
    if (event.key === "End") index = items.length - 1;
    if (event.key === "ArrowDown") index = (index + 1) % items.length;
    if (event.key === "ArrowUp") index = index <= 0 ? items.length - 1 : index - 1;
    items[index].focus();
  });
})();

(function () {
  if (window.__tlTabsBound) return;
  window.__tlTabsBound = true;

  function activate(list, selectedTab) {
    var tabs = Array.from(list.querySelectorAll('[role="tab"]'));

    tabs.forEach(function (tab) {
      var selected = tab === selectedTab;
      if (tab.getAttribute("aria-selected") !== String(selected)) {
        tab.setAttribute("aria-selected", String(selected));
      }
      if (tab.tabIndex !== (selected ? 0 : -1)) tab.tabIndex = selected ? 0 : -1;
      tab.classList.toggle("tl-tab--active", selected);

      var panelId = tab.getAttribute("aria-controls");
      var panel = panelId && document.getElementById(panelId);
      if (panel && panel.hidden === selected) panel.hidden = !selected;
    });
  }

  function bind(list) {
    var tabs = Array.from(list.querySelectorAll('[role="tab"]'));
    if (!tabs.length) return;

    var selected = tabs.find(function (tab) {
      return tab.getAttribute("aria-selected") === "true";
    }) || tabs[0];

    activate(list, selected);
  }

  function collectTabLists(node, lists) {
    if (!(node instanceof Element)) return;

    if (node.matches("[data-tl-tabs]")) lists.add(node);
    node.querySelectorAll("[data-tl-tabs]").forEach(function (list) {
      lists.add(list);
    });

    var owner = node.closest("[data-tl-tabs]");
    if (owner) lists.add(owner);

    var panelSelector = '[role="tabpanel"][aria-labelledby]';
    var panels = Array.from(node.querySelectorAll(panelSelector));
    if (node.matches(panelSelector)) panels.push(node);
    panels.forEach(function (panel) {
      var panelLabel = panel.getAttribute("aria-labelledby");
      var labelledTab = document.getElementById(panelLabel);
      var labelledList = labelledTab && labelledTab.closest("[data-tl-tabs]");
      if (labelledList) lists.add(labelledList);
    });
  }

  function tabForEvent(event) {
    var target = event.target instanceof Element ? event.target : event.target && event.target.parentElement;
    return target && target.closest('[data-tl-tabs] [role="tab"]');
  }

  document.addEventListener("click", function (event) {
    var tab = tabForEvent(event);
    if (!tab) return;

    var list = tab.closest("[data-tl-tabs]");
    if (list) activate(list, tab);
  });

  document.addEventListener("keydown", function (event) {
    var tab = tabForEvent(event);
    if (!tab) return;

    var list = tab.closest("[data-tl-tabs]");
    if (!list) return;

    var tabs = Array.from(list.querySelectorAll('[role="tab"]'));
    var currentIndex = tabs.indexOf(tab);
    if (currentIndex < 0 || !tabs.length) return;

    var vertical = list.getAttribute("aria-orientation") === "vertical";
    var previousKey = vertical ? "ArrowUp" : "ArrowLeft";
    var nextKey = vertical ? "ArrowDown" : "ArrowRight";
    var direction = window.getComputedStyle(list).direction;
    if (!vertical && direction === "rtl") {
      previousKey = "ArrowRight";
      nextKey = "ArrowLeft";
    }

    var nextIndex;
    if (event.key === "Home") nextIndex = 0;
    else if (event.key === "End") nextIndex = tabs.length - 1;
    else if (event.key === previousKey) nextIndex = (currentIndex - 1 + tabs.length) % tabs.length;
    else if (event.key === nextKey) nextIndex = (currentIndex + 1) % tabs.length;
    else return;

    event.preventDefault();
    tabs[nextIndex].focus();
    activate(list, tabs[nextIndex]);
  });

  function observeAddedTabLists() {
    document.querySelectorAll("[data-tl-tabs]").forEach(bind);

    new MutationObserver(function (records) {
      var lists = new Set();
      records.forEach(function (record) {
        if (record.type === "attributes") {
          collectTabLists(record.target, lists);
        } else {
          record.addedNodes.forEach(function (node) {
            collectTabLists(node, lists);
          });
        }
      });
      lists.forEach(bind);
    }).observe(document.documentElement, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["aria-selected", "hidden"]
    });
  }

  if (document.readyState !== "loading") observeAddedTabLists();
  else document.addEventListener("DOMContentLoaded", observeAddedTabLists, { once: true });
})();

(function () {
  if (window.__tlComboboxBound) return;
  window.__tlComboboxBound = true;

  const inputSelector = ".threadline-ui .tl-combobox > input[role=combobox]";
  const optionSelector = ".threadline-ui .tl-combobox [role=option]";

  function options(input) {
    return Array.from(input.nextElementSibling.querySelectorAll("[role=option]"));
  }

  function activate(input, option) {
    options(input).forEach(item => item.setAttribute("aria-selected", String(item === option)));
    if (option) {
      input.setAttribute("aria-activedescendant", option.id);
      option.scrollIntoView({ block: "nearest" });
    } else {
      input.removeAttribute("aria-activedescendant");
    }
  }

  function close(input) {
    input.setAttribute("aria-expanded", "false");
    activate(input, null);
  }

  function filter(input, query) {
    const matches = options(input).filter(option => {
      const match = [option.textContent, option.dataset.value ?? ""].some(value =>
        value.trim().toLowerCase().includes(query)
      );
      option.hidden = !match;
      return match;
    });
    activate(input, null);
    input.setAttribute("aria-expanded", String(matches.length > 0));
    return matches;
  }

  function choose(input, option) {
    input.value = option.dataset.value ?? option.textContent.trim();
    input.focus({ preventScroll: true });
    input.dispatchEvent(new Event("input", { bubbles: true }));
    close(input);
  }

  document.addEventListener("click", event => {
    if (event.target.matches?.(inputSelector)) filter(event.target, "");
    const option = event.target.closest?.(optionSelector);
    if (option) choose(option.closest(".tl-combobox").querySelector("input"), option);
  });

  document.addEventListener("mousedown", event => {
    if (event.target.closest?.(optionSelector)) event.preventDefault();
  });

  document.addEventListener("input", event => {
    if (event.target.matches?.(inputSelector)) {
      filter(event.target, event.target.value.trim().toLowerCase());
    }
  });

  document.addEventListener("focusout", event => {
    if (event.target.matches?.(inputSelector)) close(event.target);
  });

  document.addEventListener("keydown", event => {
    const input = event.target;
    if (!input.matches?.(inputSelector)) return;

    const expanded = input.getAttribute("aria-expanded") === "true";
    const active = document.getElementById(input.getAttribute("aria-activedescendant"));
    if (event.key === "Escape" && expanded) {
      event.preventDefault();
      event.stopPropagation();
      close(input);
    } else if (event.key === "Enter" && expanded && active) {
      event.preventDefault();
      choose(input, active);
    } else if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      const available = expanded ? options(input).filter(option => !option.hidden) : filter(input, "");
      if (!available.length) return;
      event.preventDefault();
      const current = available.indexOf(active);
      const next = event.key === "ArrowDown"
        ? (current + 1) % available.length
        : current <= 0 ? available.length - 1 : current - 1;
      activate(input, available[next]);
    }
  });
})();

(function () {
  if (window.__tlCopyBound) return;
  window.__tlCopyBound = true;
  var statusTimers = new WeakMap();
  var feedbackTimers = new WeakMap();
  var activationSelections = new WeakMap();
  function statusFor(control) {
    var owner = control.closest(".tl-ref") || control.parentElement;
    if (!owner) return null;
    var status = owner.querySelector("[data-tl-copy-status]");
    if (status) return status;

    status = document.createElement("span");
    status.className = "tl-copy-status";
    status.setAttribute("data-tl-copy-status", "");
    status.setAttribute("role", "status");
    status.setAttribute("aria-live", "polite");
    status.setAttribute("aria-atomic", "true");
    owner.appendChild(status);
    return status;
  }

  function showCopyToast(control, message, state) {
    var owner = control.closest(".threadline-ui");
    var template = owner?.querySelector(':scope > template[data-tl-copy-toast-template="' + state + '"]');
    if (!template) return false;

    var previous = owner.querySelector(":scope > .tl-copy-toast");
    if (previous) {
      window.clearTimeout(statusTimers.get(previous));
      previous.remove();
    }

    var toast = template.content.firstElementChild.cloneNode(true);
    owner.appendChild(toast);
    // Add the message after the live region is present so assistive technology
    // can observe the update without moving focus from the reference.
    window.requestAnimationFrame(function () {
      if (toast.isConnected) toast.querySelector("[data-tl-copy-message]").textContent = message;
    });
    statusTimers.set(toast, window.setTimeout(function () { toast.remove(); }, 4000));
    return true;
  }

  function announce(control, message, state) {
    if (control.hasAttribute("data-tl-copy-toast") && showCopyToast(control, message, state)) return;
    var status = statusFor(control);
    if (!status) return;
    var timer = statusTimers.get(status);
    if (timer) window.clearTimeout(timer);
    status.textContent = message;
    if (state) status.setAttribute("data-state", state);
    else status.removeAttribute("data-state");

    if (state !== "pending") {
      statusTimers.set(status, window.setTimeout(function () {
        status.textContent = "";
        status.removeAttribute("data-state");
        statusTimers.delete(status);
      }, 4000));
    } else {
      statusTimers.delete(status);
    }
  }

  function feedbackTarget(control) {
    if (control.matches("button.tl-copy")) return control;
    var group = control.closest(".tl-ref");
    return group ? group.querySelector("button.tl-copy") : null;
  }

  function clearFeedback(control) {
    var target = feedbackTarget(control);
    if (!target) return;
    target.classList.remove("is-copied");
    var timer = feedbackTimers.get(target);
    if (timer) window.clearTimeout(timer);
    feedbackTimers.delete(target);
  }

  function complete(control) {
    announce(control, control.hasAttribute("data-tl-copy-toast") ? "Copied to clipboard" : "Copied.", "success");
    var target = feedbackTarget(control);
    if (!target) return;
    target.classList.add("is-copied");
    var timer = feedbackTimers.get(target);
    if (timer) window.clearTimeout(timer);
    feedbackTimers.set(target, window.setTimeout(function () {
      target.classList.remove("is-copied");
      feedbackTimers.delete(target);
    }, 1200));
  }

  function fail(control) {
    if (control.hasAttribute("data-tl-copy-toast")) {
      var code = control.querySelector("code");
      if (code) code.textContent = control.getAttribute("data-tl-copy");
    }
    announce(control, "Copy failed. Select the value and copy it manually.", "error");
  }

  function selectionSnapshot() {
    var selection = window.getSelection();
    if (!selection) return null;
    var ranges = [];
    for (var i = 0; i < selection.rangeCount; i++) ranges.push(selection.getRangeAt(i).cloneRange());
    return { selection: selection, ranges: ranges };
  }

  function eventControl(e) {
    var target = e.target instanceof Element ? e.target : e.target && e.target.parentElement;
    return target && (target.closest("button[data-tl-copy-toast]") || target.closest("[data-tl-copy]"));
  }

  document.addEventListener("pointerdown", function (e) {
    var control = eventControl(e);
    if (control && !control.matches(":disabled, [aria-disabled='true']")) {
      activationSelections.set(control, selectionSnapshot());
    }
  }, true);

  function fallbackCopy(text, priorSelection) {
    var active = document.activeElement;
    var saved = priorSelection || selectionSnapshot();
    var selection = saved && saved.selection;
    var ranges = saved ? saved.ranges : [];
    var ta = document.createElement("textarea");
    ta.setAttribute("readonly", "");
    ta.setAttribute("data-tl-copy-fallback", "");
    ta.value = text;
    ta.style.position = "fixed";
    ta.style.top = "0";
    ta.style.left = "0";
    ta.style.opacity = "0";
    var copied = false;
    try {
      document.body.appendChild(ta);
      ta.focus({ preventScroll: true });
      ta.select();
      copied = document.execCommand("copy") === true;
    } catch (e) {
      copied = false;
    } finally {
      if (ta.parentNode) ta.parentNode.removeChild(ta);
      try {
        if (active && typeof active.focus === "function") active.focus({ preventScroll: true });
      } catch (e) {}
      if (selection) {
        window.setTimeout(function () {
          try {
            selection.removeAllRanges();
            ranges.forEach(function (range) { selection.addRange(range); });
          } catch (e) {}
        }, 0);
      }
    }
    return copied;
  }

  document.addEventListener("click", function (e) {
    var control = eventControl(e);
    if (!control || control.matches(":disabled, [aria-disabled='true']")) return;
    var text = control.getAttribute("data-tl-copy");
    if (text === null || text === "") return;
    if (control.closest(".tl-value-tooltip") && window.matchMedia("(hover: none)").matches) {
      control.focus({ preventScroll: true });
    }
    var priorSelection = activationSelections.get(control);
    activationSelections.delete(control);

    clearFeedback(control);
    if (!control.hasAttribute("data-tl-copy-toast")) announce(control, "Copying…", "pending");
    function fallback() {
      if (fallbackCopy(text, priorSelection)) complete(control);
      else fail(control);
    }

    try {
      var clipboard = navigator.clipboard;
      if (clipboard && typeof clipboard.writeText === "function") {
        Promise.resolve(clipboard.writeText(text)).then(function () { complete(control); }, fallback);
      } else {
        fallback();
      }
    } catch (e) {
      fallback();
    }
  });
})();

// The native input remains the form control. The popover edits a draft and
// applies it through the same input/change events as a native selection.
(function () {
  if (window.__tlCalendarBound || !HTMLElement.prototype.showPopover) return;
  window.__tlCalendarBound = true;
  document.documentElement.classList.add("tl-calendar-ready");

  const locale = navigator.language || document.documentElement.lang || "en";
  const monthTitle = new Intl.DateTimeFormat(locale, { month: "long", year: "numeric", timeZone: "UTC" });
  const monthShort = new Intl.DateTimeFormat(locale, { month: "short", timeZone: "UTC" });
  const monthLong = new Intl.DateTimeFormat(locale, { month: "long", timeZone: "UTC" });
  const dayTitle = new Intl.DateTimeFormat(locale, { dateStyle: "full", timeZone: "UTC" });
  const weekday = new Intl.DateTimeFormat(locale, { weekday: "short", timeZone: "UTC" });
  const weekdayLong = new Intl.DateTimeFormat(locale, { weekday: "long", timeZone: "UTC" });
  const calendarLocale = new Intl.Locale(locale);
  const weekStart = (calendarLocale.getWeekInfo?.().firstDay ?? calendarLocale.weekInfo?.firstDay ?? 1) % 7;
  let openPicker;

  function date(year, month, day = 1) {
    const result = new Date(0);
    result.setUTCFullYear(year, month, day);
    return result;
  }

  function fromKey(key) {
    const parts = /^(\d{4})-(\d{2})-(\d{2})/.exec(key);
    if (parts) return date(Number(parts[1]), Number(parts[2]) - 1, Number(parts[3]));
    const today = new Date();
    return date(today.getFullYear(), today.getMonth(), today.getDate());
  }

  function key(day) {
    return day.toISOString().split("T")[0];
  }

  function shift(day, offset) {
    return date(day.getUTCFullYear(), day.getUTCMonth(), day.getUTCDate() + offset);
  }

  function shiftMonth(day, offset) {
    const first = date(day.getUTCFullYear(), day.getUTCMonth() + offset);
    const lastDay = date(first.getUTCFullYear(), first.getUTCMonth() + 1, 0).getUTCDate();
    return shift(first, Math.min(day.getUTCDate(), lastDay) - 1);
  }

  function available(state, day) {
    return day >= state.min && day <= state.max;
  }

  function clampDay(state, day) {
    if (day < state.min) return state.min;
    if (day > state.max) return state.max;
    return day;
  }

  function monthAvailable(state, year, month) {
    return date(year, month + 1, 0) >= state.min && date(year, month) <= state.max;
  }

  function valueFor(state) {
    const { selected, hours, minutes, seconds } = state;
    if (!selected || !hours.value || !minutes.value || !hours.validity.valid || !minutes.validity.valid) return "";

    const hh = String(hours.valueAsNumber).padStart(2, "0");
    const mm = String(minutes.valueAsNumber).padStart(2, "0");
    const value = key(selected) + "T" + hh + ":" + mm;
    if (seconds.disabled) return value;

    const second = /^(\d{1,2})([.,]\d{1,3})?$/.exec(seconds.value);
    if (!second || Number(second[1]) > 59) return "";
    return value + ":" + second[1].padStart(2, "0") + (second[2]?.replace(",", ".") ?? "");
  }

  function updateApply(state) {
    const draft = valueFor(state);
    // Let the browser enforce the original field's min, max and step precisely.
    const validationInput = state.input.cloneNode(false);
    validationInput.value = draft;
    const valid = Boolean(draft) && Boolean(validationInput.value) && validationInput.validity.valid;
    const apply = state.panel.querySelector('[data-calendar-action="apply"]');
    apply.disabled = !valid;
    const invalid = Boolean(state.selected) && !valid;
    state.panel.querySelector("[data-calendar-error]").hidden = !invalid;
    if (invalid) state.time.setAttribute("aria-invalid", "true");
    else state.time.removeAttribute("aria-invalid");
  }

  function renderWeekdays(state) {
    const header = state.panel.querySelector("[data-calendar-weekdays]");
    const titles = Array.from({ length: 7 }, (_, index) => {
      const day = date(2024, 0, 7 + ((weekStart + index) % 7));
      const column = document.createElement("th");
      column.scope = "col";
      const label = document.createElement("abbr");
      label.title = weekdayLong.format(day);
      label.textContent = weekday.format(day);
      column.append(label);
      return column;
    });
    header.replaceChildren(...titles);
  }

  function renderDays(state) {
    const year = state.active.getUTCFullYear();
    const month = state.active.getUTCMonth();
    const first = date(year, month);
    const offset = (first.getUTCDay() - weekStart + 7) % 7;
    const rows = Array.from({ length: 6 }, (_, week) => {
      const row = document.createElement("tr");
      for (let index = 0; index < 7; index += 1) {
        const day = shift(first, week * 7 + index - offset);
        const cell = document.createElement("td");
        cell.setAttribute("role", "gridcell");
        const selected = Boolean(state.selected && +day === +state.selected);
        cell.setAttribute("aria-selected", String(selected));
        const button = document.createElement("button");
        button.type = "button";
        button.dataset.calendarDay = key(day);
        button.textContent = String(day.getUTCDate());
        button.setAttribute("aria-label", dayTitle.format(day));
        button.disabled = !available(state, day);
        button.tabIndex = +day === +state.active ? 0 : -1;
        if (day.getUTCMonth() !== month) button.dataset.otherMonth = "";
        if (+day === +state.today) button.setAttribute("aria-current", "date");
        cell.append(button);
        row.append(cell);
      }
      return row;
    });
    state.panel.querySelector("[data-calendar-days]").replaceChildren(...rows);
  }

  function renderMonths(state) {
    const year = state.active.getUTCFullYear();
    state.year.value = String(year);
    const months = Array.from({ length: 12 }, (_, index) => {
      const button = document.createElement("button");
      const first = date(year, index);
      button.type = "button";
      button.textContent = monthShort.format(first);
      button.setAttribute("aria-label", monthLong.format(first));
      button.dataset.calendarMonth = String(index);
      button.disabled = !monthAvailable(state, year, index);
      button.setAttribute("aria-pressed", String(index === state.active.getUTCMonth()));
      return button;
    });
    state.panel.querySelector("[data-calendar-months]").replaceChildren(...months);
  }

  function render(state) {
    const month = state.active.getUTCMonth();
    const year = state.active.getUTCFullYear();
    const title = monthTitle.format(state.active);
    state.panel.querySelector("[data-calendar-title]").textContent = title;
    const announcement = state.panel.querySelector("[data-calendar-announcement]");
    if (announcement.textContent !== title) announcement.textContent = title;
    state.panel.querySelector('[data-calendar-action="choose-month"]').setAttribute("aria-expanded", String(state.choosingMonth));
    state.panel.querySelector("[data-calendar-grid]").hidden = state.choosingMonth;
    state.panel.querySelector("[data-calendar-month-view]").hidden = !state.choosingMonth;
    const offset = state.choosingMonth ? 12 : 1;
    for (const [action, step] of [["previous", -offset], ["next", offset]]) {
      const button = state.panel.querySelector('[data-calendar-action="' + action + '"]');
      button.setAttribute("aria-label", (step < 0 ? "Previous " : "Next ") + (state.choosingMonth ? "year" : "month"));
      const start = state.choosingMonth ? date(year + Math.sign(step), 0) : date(year, month + step);
      const end = state.choosingMonth ? date(year + Math.sign(step), 11, 31) : date(year, month + step + 1, 0);
      button.disabled = end < state.min || start > state.max;
    }
    if (state.choosingMonth) renderMonths(state);
    else renderDays(state);
    updateApply(state);
    if (state.panel.matches(":popover-open")) position(state);
  }

  function focusDay(state) {
    state.panel.querySelector('[data-calendar-day][tabindex="0"]')?.focus({ preventScroll: true });
  }

  function position(state) {
    const bounds = state.trigger.parentElement.getBoundingClientRect();
    const viewport = window.visualViewport;
    const leftEdge = viewport?.offsetLeft ?? 0;
    const topEdge = viewport?.offsetTop ?? 0;
    const width = viewport?.width ?? innerWidth;
    const height = viewport?.height ?? innerHeight;
    const padding = 8;
    const gap = 6;
    state.panel.style.maxWidth = Math.max(0, width - 2 * padding) + "px";
    state.panel.style.maxHeight = Math.max(0, height - 2 * padding) + "px";
    const naturalHeight = state.panel.getBoundingClientRect().height;
    const below = topEdge + height - bounds.bottom - padding - gap;
    const above = bounds.top - topEdge - padding - gap;
    const placeBelow = below >= naturalHeight || below >= above;
    const available = placeBelow ? below : above;
    // Scroll when neither side has enough space, keeping the input visible.
    const anchored = available >= 160;
    if (anchored) state.panel.style.maxHeight = available + "px";
    const panel = state.panel.getBoundingClientRect();
    const left = Math.min(Math.max(leftEdge + padding, bounds.left), leftEdge + width - panel.width - padding);
    const top = anchored
      ? placeBelow ? bounds.bottom + gap : bounds.top - panel.height - gap
      : topEdge + (height - panel.height) / 2;
    state.panel.style.left = left + "px";
    state.panel.style.top = top + "px";
  }

  function close(state, restoreFocus) {
    if (state.panel.matches(":popover-open")) state.panel.hidePopover();
    if (restoreFocus) state.trigger.focus({ preventScroll: true });
  }

  function open(trigger) {
    const field = trigger.closest("[data-tl-datetime]");
    const input = field.querySelector('input[type="datetime-local"]');
    if (input.disabled || input.readOnly) return;
    if ([input.value, input.min, input.max].some(value => value && !/^\d{4}-/.test(value))) {
      input.showPicker?.();
      return;
    }
    if (openPicker?.trigger === trigger) return close(openPicker, true);
    if (openPicker) close(openPicker, false);

    const panel = field.querySelector("[data-date-picker]");
    const time = panel.querySelector("[data-calendar-time]");
    const [hours, minutes, seconds] = time.querySelectorAll("input");
    const year = panel.querySelector("[data-calendar-year]");
    const today = fromKey("");
    const selected = input.value ? fromKey(input.value) : null;
    const state = {
      input, trigger, panel, time, hours, minutes, seconds, year, selected, today, choosingMonth: false,
      min: input.min ? fromKey(input.min) : date(1, 0),
      max: input.max ? fromKey(input.max) : date(9999, 11, 31),
    };
    if (state.min > state.max) return;
    state.active = clampDay(state, selected || today);
    time.disabled = false;
    year.disabled = false;
    const preciseTime = input.step === "any" || Number(input.step || 60) % 60 !== 0 ||
      [input.value, input.min, input.max].some(value => /T\d{2}:\d{2}:\d{2}/.test(value));
    const [hour = "00", minute = "00", second = "00"] = input.value.split("T")[1]?.split(":") ?? [];
    hours.value = hour;
    minutes.value = minute;
    seconds.value = second;
    seconds.disabled = !preciseTime;
    seconds.parentElement.hidden = !preciseTime;
    year.min = state.min.getUTCFullYear();
    year.max = state.max.getUTCFullYear();
    const clear = panel.querySelector('[data-calendar-action="clear"]');
    clear.hidden = input.required;
    clear.disabled = !input.value;
    renderWeekdays(state);
    render(state);
    openPicker = state;
    panel.showPopover({ source: trigger });
    trigger.setAttribute("aria-expanded", "true");
    position(state);
    focusDay(state);
  }

  function commit(state, value) {
    if (!state.input.disabled && !state.input.readOnly && state.input.value !== value) {
      state.input.value = value;
      state.input.dispatchEvent(new Event("input", { bubbles: true }));
      state.input.dispatchEvent(new Event("change", { bubbles: true }));
    }
    close(state, true);
  }

  document.addEventListener("click", event => {
    const button = event.target.closest?.("[data-calendar-action], [data-calendar-day], [data-calendar-month]");
    if (!button || button.disabled) return;
    const action = button.dataset.calendarAction;
    if (action === "open") return open(button);
    const state = openPicker;
    if (!state?.panel.contains(button)) return;

    if (action === "apply") return commit(state, valueFor(state));
    if (action === "clear") return commit(state, "");

    if (action === "choose-month") {
      state.choosingMonth = !state.choosingMonth;
      render(state);
      if (state.choosingMonth) state.year.focus();
      else focusDay(state);
    } else if (action === "previous" || action === "next") {
      const direction = action === "previous" ? -1 : 1;
      state.active = clampDay(state, shiftMonth(state.active, direction * (state.choosingMonth ? 12 : 1)));
      render(state);
      if (button.disabled) state.panel.querySelector('[data-calendar-action="choose-month"]').focus();
    } else if (button.hasAttribute("data-calendar-month")) {
      state.active = clampDay(state, date(state.active.getUTCFullYear(), Number(button.dataset.calendarMonth)));
      state.choosingMonth = false;
      render(state);
      focusDay(state);
    } else {
      state.selected = fromKey(button.dataset.calendarDay);
      state.active = state.selected;
      render(state);
      focusDay(state);
    }
  });

  document.addEventListener("input", event => {
    const state = openPicker;
    if (!state?.panel.contains(event.target)) return;
    if (state.time.contains(event.target)) updateApply(state);
    event.stopPropagation();
  }, true);

  document.addEventListener("change", event => {
    const state = openPicker;
    if (!state?.panel.contains(event.target)) return;
    event.stopPropagation();
    if ((event.target === state.hours || event.target === state.minutes) && event.target.value && event.target.validity.valid) {
      event.target.value = String(event.target.valueAsNumber).padStart(2, "0");
    }
    if (event.target !== state.year) return;
    const year = state.year.valueAsNumber;
    if (Number.isInteger(year)) {
      const boundedYear = Math.min(Number(state.year.max), Math.max(Number(state.year.min), year));
      state.active = clampDay(state, date(boundedYear, state.active.getUTCMonth()));
    }
    render(state);
  }, true);

  document.addEventListener("keydown", event => {
    if (event.altKey && event.key === "ArrowDown" && event.target.matches?.("[data-tl-datetime] > input")) {
      event.preventDefault();
      open(event.target.nextElementSibling);
      return;
    }
    const state = openPicker;
    if (!state) return;
    if (event.key === "Escape") {
      event.preventDefault();
      event.stopImmediatePropagation();
      close(state, true);
      return;
    }
    if (event.key === "Enter" && (state.time.contains(event.target) || event.target === state.year)) {
      event.preventDefault();
      if (event.target === state.year) state.year.blur();
      else if (!state.panel.querySelector('[data-calendar-action="apply"]').disabled) commit(state, valueFor(state));
      return;
    }
    if (!state.panel.contains(event.target) || !event.target.hasAttribute("data-calendar-day")) return;
    const direction = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 }[event.key];
    let day;
    if (direction) day = shift(state.active, direction);
    else if (event.key === "PageUp" || event.key === "PageDown") {
      day = shiftMonth(state.active, (event.key === "PageUp" ? -1 : 1) * (event.shiftKey ? 12 : 1));
    } else if (event.key === "Home" || event.key === "End") {
      const weekdayOffset = (state.active.getUTCDay() - weekStart + 7) % 7;
      day = shift(state.active, (event.key === "Home" ? 0 : 6) - weekdayOffset);
    }
    if (!day) return;
    event.preventDefault();
    state.active = clampDay(state, day);
    render(state);
    focusDay(state);
  }, true);

  document.addEventListener("beforetoggle", event => {
    if (event.target === openPicker?.panel && event.newState === "closed") {
      openPicker.trigger.setAttribute("aria-expanded", "false");
      openPicker.time.disabled = true;
      openPicker.year.disabled = true;
      openPicker = null;
    }
  }, true);

  function reposition(event) {
    if (openPicker?.panel.isConnected && !openPicker.panel.contains(event.target)) position(openPicker);
    else if (openPicker && !openPicker.panel.isConnected) openPicker = null;
  }
  document.addEventListener("scroll", reposition, true);
  window.addEventListener("resize", () => {
    if (openPicker?.panel.isConnected) position(openPicker);
  });
  window.visualViewport?.addEventListener("resize", () => {
    if (openPicker?.panel.isConnected) position(openPicker);
  });
})();

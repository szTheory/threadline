if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Script do
    @moduledoc false

    import Phoenix.Component

    @interactions_path Path.join(__DIR__, "interactions.js")
    @external_resource @interactions_path
    @interactions File.read!(@interactions_path)

    @doc "Renders the embedded copy helper `<script>` (no-op when disabled)."
    def js(assigns) do
      assigns = assign(assigns, :script_html, script_html())

      ~H"""
      {@script_html}
      """
    end

    @doc """
    Whether the embedded copy helper is active. LiveViews gate the copy
    affordances on this so a disabled-script (CSP-strict) deployment shows the
    ids for native selection instead of an inert button.
    """
    def enabled?, do: embed_scripts?()

    defp script_html do
      if embed_scripts?() do
        Phoenix.HTML.raw(["<script>", script_body(), "</script>"])
      else
        Phoenix.HTML.raw("")
      end
    end

    defp embed_scripts? do
      Application.get_env(:threadline, :operator_surface_embed_scripts, true)
    end

    defp script_body do
      [
        mutation_binding(),
        timeline_window_binding(),
        time_display_binding(),
        @interactions
      ]
      |> IO.iodata_to_binary()
    end

    # The server renders UTC. When the operator chose Local, rewrite each
    # rendered <time> in their browser zone. Idempotent: the write is skipped
    # when the text already matches, so the MutationObserver cannot loop.
    defp time_display_binding do
      """
      (function () {
        if (window.__tlTimeBound) return;
        window.__tlTimeBound = true;

        var formatter = new Intl.DateTimeFormat(undefined, { dateStyle: "medium", timeStyle: "short" });

        function localize(root) {
          if (!root || root.getAttribute("data-tl-time") !== "local") return;
          root.querySelectorAll("time[datetime]").forEach(function (element) {
            var date = new Date(element.getAttribute("datetime"));
            if (isNaN(date.getTime())) return;
            var next = formatter.format(date);
            if (element.textContent.trim() !== next) element.textContent = next;
          });
        }

        function run() {
          document.querySelectorAll(".threadline-ui").forEach(localize);
        }

        if (document.readyState === "loading") {
          document.addEventListener("DOMContentLoaded", run);
        } else {
          run();
        }

        new MutationObserver(run).observe(document.documentElement, {
          subtree: true,
          childList: true,
          characterData: true
        });
      })();
      """
    end

    defp timeline_window_binding do
      """
      (function () {
        if (window.__tlWindowBound) return;
        window.__tlWindowBound = true;

        document.addEventListener("input", function (event) {
          var field = event.target;
          if (!(field instanceof HTMLInputElement) || !field.form) return;

          var start = field.hasAttribute("data-tl-window-start");
          if (!start && !field.hasAttribute("data-tl-window-end")) return;

          var other = field.form.querySelector(start ? "[data-tl-window-end]" : "[data-tl-window-start]");
          if (other) other[start ? "min" : "max"] = field.value;
        });
      })();
      """
    end

    defp mutation_binding do
      """
      (function () {
        if (window.__tlOperatorMutationBound) return;
        window.__tlOperatorMutationBound = true;

        var main = document.querySelector("[data-phx-main]");
        if (!main) return;

        var awaitingFreshRevision = null;
        var pendingControls = new WeakSet();

        function revision() {
          var marker = main.querySelector("[data-tl-mutation-revision]");
          return marker ? marker.getAttribute("data-tl-mutation-revision") : null;
        }

        function buttons() {
          return main.querySelectorAll(".threadline-ui button[data-tl-mutating]");
        }

        function disable(button) {
          if (!button.hasAttribute("disabled") || button.dataset.tlScriptDisabled === "true") {
            button.disabled = true;
            button.dataset.tlScriptDisabled = "true";
          }
        }

        function restore() {
          buttons().forEach(function (button) {
            if (button.dataset.tlScriptDisabled !== "true") return;
            if (button.dataset.tlServerDisabled !== "true") button.disabled = false;
            delete button.dataset.tlScriptDisabled;
            pendingControls.delete(button);
          });
        }

        function reconcile() {
          var classes = main.classList;
          var unavailable = classes.contains("phx-loading") ||
            classes.contains("phx-error") || classes.contains("phx-client-error");
          var errored = classes.contains("phx-error") || classes.contains("phx-client-error");
          var currentRevision = revision();

          if (errored && awaitingFreshRevision === null) awaitingFreshRevision = currentRevision;

          if (awaitingFreshRevision !== null && !errored &&
              currentRevision !== null && currentRevision !== awaitingFreshRevision) {
            awaitingFreshRevision = null;
          }

          if (unavailable || awaitingFreshRevision !== null) {
            buttons().forEach(disable);
            return;
          }

          restore();
        }

        document.addEventListener("click", function (event) {
          var target = event.target instanceof Element ? event.target : event.target && event.target.parentElement;
          var button = target && target.closest(".threadline-ui button[data-tl-mutating]");
          if (!button || button.matches(":disabled")) return;

          pendingControls.add(button);
          window.setTimeout(function () {
            if (pendingControls.has(button)) disable(button);
          }, 0);
        }, true);

        new MutationObserver(reconcile).observe(main, {
          attributes: true,
          attributeFilter: ["class", "data-tl-mutation-revision", "data-tl-server-disabled"],
          childList: true,
          subtree: true
        });

        reconcile();
      })();
      """
    end
  end
end

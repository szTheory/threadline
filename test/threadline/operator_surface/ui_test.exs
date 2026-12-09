defmodule Threadline.OperatorSurface.UITest do
  use ExUnit.Case, async: true
  import Phoenix.Component
  import Phoenix.LiveViewTest

  alias Threadline.OperatorSurface.Presentation
  alias Threadline.OperatorSurface.UI

  describe "button" do
    test "renders button with correct tl-button class" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Actions.button>Click Me</UI.Actions.button>
        """)

      assert html =~ "tl-button"
      assert html =~ "Click Me"
    end
  end

  describe "icon_button" do
    test "renders icon_button" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Actions.icon_button>X</UI.Actions.icon_button>
        """)

      assert html =~ "tl-button"
      assert html =~ "tl-button--icon"
      assert html =~ "X"
    end
  end

  describe "link" do
    test "renders link with correct interactive classes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Actions.link href="/">Home</UI.Actions.link>
        """)

      assert html =~ "tl-link"
      assert html =~ "tl-link--deep"
      assert html =~ ~s(href="/")
      assert html =~ "Home"
    end
  end

  describe "badge" do
    test "renders badge with static classes and no misleading affordances" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.badge variant="success">Active</UI.Display.badge>
        """)

      assert html =~ "tl-chip"
      assert html =~ "tl-chip--success"
      assert html =~ "Active"
      refute html =~ "href="
    end
  end

  describe "alert" do
    test "uses an assertive role for errors and a polite role for other feedback" do
      for {variant, role} <- [
            error: "alert",
            warning: "status",
            success: "status",
            info: "status"
          ] do
        assigns = %{variant: Atom.to_string(variant)}

        html =
          rendered_to_string(~H"""
          <UI.Display.alert variant={@variant}>Audit export update</UI.Display.alert>
          """)

        assert html =~ "tl-alert--#{variant}"
        assert html =~ "Audit export update"
        assert html =~ ~s(role="#{role}")
      end
    end
  end

  describe "divider" do
    test "renders divider component properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.divider />
        """)

      assert html =~ "tl-divider"
      assert html =~ "<hr"
    end
  end

  describe "spinner" do
    test "renders spinner component properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.spinner />
        """)

      assert html =~ "tl-spinner"
      assert html =~ "<svg"
    end
  end

  describe "avatar" do
    test "renders avatar component properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.avatar src="user.png" alt="User" />
        """)

      assert html =~ "tl-avatar"
      assert html =~ "src=\"user.png\""
      assert html =~ "alt=\"User\""
      assert html =~ "<img"
    end
  end

  describe "card" do
    test "renders card component properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.card>
          <:title>Card Title</:title>
          <:meta>Card Meta</:meta>
          Card Body
          <:actions><button>Action</button></:actions>
        </UI.Display.card>
        """)

      assert html =~ "tl-card"
      assert html =~ "tl-card__header"
      assert html =~ "tl-card__title"
      assert html =~ "Card Title"
      assert html =~ "tl-card__meta"
      assert html =~ "Card Meta"
      assert html =~ "tl-card__body"
      assert html =~ "Card Body"
      assert html =~ "tl-card__actions"
      assert html =~ "<button>Action</button>"
    end

    test "renders card without optional slots" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.card>Body Only</UI.Display.card>
        """)

      assert html =~ "tl-card"
      assert html =~ "Body Only"
      refute html =~ "tl-card__header"
      refute html =~ "tl-card__actions"
    end
  end

  describe "stat_tile" do
    test "renders stat_tile component properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.stat_tile status="success" label="Total" value="1,234" />
        """)

      assert html =~ "tl-card--metric"
      assert html =~ "data-status=\"success\""
      assert html =~ "tl-card__metric-label"
      assert html =~ "Total"
      assert html =~ "tl-card__metric"
      assert html =~ "1,234"
    end
  end

  describe "empty_state" do
    test "renders empty_state properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.empty_state variant="unsupported">
          <:title>No items</:title>
          Nothing here
          <:actions><button>Add</button></:actions>
        </UI.Data.empty_state>
        """)

      assert html =~ "tl-empty"
      assert html =~ "tl-empty--unsupported"
      assert html =~ "tl-empty__title"
      assert html =~ "No items"
      assert html =~ "tl-empty__body"
      assert html =~ "Nothing here"
      assert html =~ "tl-empty__actions"
      assert html =~ "<button>Add</button>"
    end
  end

  describe "error_state" do
    test "renders error_state wrapping empty_state properly" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.error_state>
          <:title>Error Occurred</:title>
          Server failed
        </UI.Data.error_state>
        """)

      assert html =~ "tl-empty"
      assert html =~ "tl-empty--error"
      assert html =~ "tl-empty__title"
      assert html =~ "Error Occurred"
      assert html =~ "tl-empty__body"
      assert html =~ "Server failed"
    end
  end

  describe "code_block" do
    test "renders code block safely" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.code_block>{"{\"key\": \"value\"}"}</UI.Display.code_block>
        """)

      assert html =~ "<pre"
      assert html =~ "<code"
      assert html =~ "tl-code"
      assert html =~ "{&quot;key&quot;: &quot;value&quot;}"
    end
  end

  describe "modal" do
    test "renders modal with role dialog and aria-modal" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.modal id="test-modal">
          Modal Content
        </UI.Overlay.modal>
        """)

      assert html =~ "role=\"dialog\""
      assert html =~ "aria-modal=\"true\""
      assert html =~ "Modal Content"
      assert html =~ "phx-window-keydown"
    end
  end

  describe "drawer" do
    test "renders drawer with JS macros" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.drawer id="test-drawer">
          Drawer Content
        </UI.Overlay.drawer>
        """)

      assert html =~ "id=\"test-drawer\""
      assert html =~ "Drawer Content"
      assert html =~ "phx-window-keydown"
    end
  end

  @tag :overlay_focus_scope
  test "deferred container focus cannot override a preferred child control" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <UI.Overlay.modal id="focus-modal"><button data-tl-initial-focus>Keep</button></UI.Overlay.modal>
      <UI.Overlay.drawer id="focus-drawer"><button data-tl-initial-focus>Close</button></UI.Overlay.drawer>
      """)

    for id <- ["focus-modal", "focus-drawer"] do
      [content] = Regex.run(~r/<div[^>]*id="#{id}-content"[^>]*>/s, html)
      assert content =~ ~s(tabindex="-1")
      refute content =~ "phx-focus="
    end
  end

  describe "toast" do
    test "renders a persistent toast with explicit dismissal" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.toast id="test-toast" kind="info" title="Info">
          Toast Message
        </UI.Overlay.toast>
        """)

      refute html =~ "phx-click-away"
      assert html =~ "aria-label=\"Close\""
      assert html =~ ~s(role="status")
      assert html =~ "Toast Message"
    end
  end

  describe "tooltip" do
    test "renders tooltip with correct classes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.tooltip id="test-tooltip">
          <:trigger :let={description_id}>
            <button type="button" aria-describedby={description_id}>Hover me</button>
          </:trigger>
          Tooltip text
        </UI.Overlay.tooltip>
        """)

      assert html =~ "tl-tooltip"
      assert html =~ "Hover me"
      assert html =~ ~s(aria-describedby="test-tooltip")
      assert html =~ ~s(role="tooltip")
      assert html =~ "Tooltip text"
    end
  end

  describe "popover" do
    test "renders popover with aria-expanded toggles" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.popover id="test-popover">
          <:trigger>Click me</:trigger>
          Popover content
        </UI.Overlay.popover>
        """)

      assert html =~ "aria-expanded=\"false\""
      assert html =~ "aria-haspopup=\"dialog\""
      assert html =~ "aria-controls=\"test-popover\""
      assert html =~ "phx-click-away"
      assert html =~ "Popover content"
    end
  end

  describe "dropdown" do
    test "renders dropdown with ARIA bindings" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.dropdown id="test-dropdown">
          <:trigger>Menu</:trigger>
          Dropdown item
        </UI.Overlay.dropdown>
        """)

      assert html =~ "aria-haspopup=\"menu\""
      assert html =~ "aria-expanded=\"false\""
      assert html =~ "Dropdown item"
      assert html =~ "role=\"menu\""
      assert html =~ "aria-labelledby=\"test-dropdown-button\""
    end
  end

  describe "tabs" do
    test "renders tabs with APG tablist state and optional panel linkage" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Page.tabs>
          <:tab id="events-tab" controls="events-panel" active>Tab 1</:tab>
          <:tab id="evidence-tab" controls="evidence-panel">Tab 2</:tab>
        </UI.Page.tabs>
        """)

      assert html =~ "role=\"tablist\""
      assert html =~ "role=\"tab\""
      assert html =~ "aria-selected=\"true\""
      assert html =~ "aria-selected=\"false\""
      assert html =~ ~s(id="events-tab")
      assert html =~ ~s(aria-controls="events-panel")
      assert html =~ ~r/id="events-tab"[^>]*tabindex="0"/
      assert html =~ ~r/id="evidence-tab"[^>]*tabindex="-1"/
      assert html =~ "Tab 1"
      assert html =~ "Tab 2"
    end
  end

  describe "segmented_control" do
    test "renders segmented control with group role" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Page.segmented_control>
          <:segment active phx-click="set-window" phx-value-hours="24">Seg 1</:segment>
          <:segment phx-click="set-window" phx-value-hours="168">Seg 2</:segment>
        </UI.Page.segmented_control>
        """)

      assert html =~ "role=\"group\""
      assert html =~ "class=\"tl-segment tl-segment--active\""
      assert html =~ ~r/class="tl-segment\s*"/
      assert html =~ "aria-pressed=\"true\""
      assert html =~ "aria-pressed=\"false\""
      assert html =~ "phx-click=\"set-window\""
      assert html =~ "phx-value-hours=\"24\""
      assert html =~ "phx-value-hours=\"168\""
      assert html =~ "Seg 1"
    end
  end

  describe "accordion" do
    test "renders accordion disclosure with aria-expanded" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Overlay.accordion id="test-accordion" title="Section 1">
          Accordion content
        </UI.Overlay.accordion>
        """)

      assert html =~ "aria-expanded=\"false\""
      assert html =~ "aria-controls=\"test-accordion-content\""
      assert html =~ ~s(role="region")
      assert html =~ ~s(aria-labelledby="test-accordion-button")
      assert html =~ "Section 1"
      assert html =~ "Accordion content"
    end
  end

  describe "form components" do
    test "renders field with label, input, and connected aria-describedby for errors and help" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.field id="user-email" name="email" value="test@example" label="Email" type="email" help_text="Enter your email" errors={["Invalid format"]} />
        """)

      assert html =~ "tl-field"
      assert html =~ "tl-field--error"
      assert html =~ ~r/<label[^>]*for="user-email"[^>]*>\s*Email\s*<\/label>/
      assert html =~ ~r/<input[^>]*id="user-email"[^>]*>/
      assert html =~ ~r/<input[^>]*name="email"[^>]*>/
      assert html =~ ~r/<input[^>]*type="email"[^>]*>/
      assert html =~ ~r/<input[^>]*value="test@example"[^>]*>/

      # Check aria-describedby binding
      assert html =~ ~r/aria-describedby="[^"]*user-email-help[^"]*"/
      assert html =~ ~r/aria-describedby="[^"]*user-email-error[^"]*"/

      # Check help text and error text presence with correct IDs
      assert html =~ ~r/<p[^>]*id="user-email-help"[^>]*>\s*Enter your email\s*<\/p>/
      assert html =~ ~r/<p[^>]*id="user-email-error"[^>]*>.*Invalid format.*<\/p>/s

      # Test non-color validation applies to errors (e.g., error icon prefix)
      # Assuming an SVG icon is used for non-color validation
      assert html =~ "<svg"
    end

    test "standard inputs render correct HTML5 markup with BEM classes" do
      assigns = %{}

      # Text
      html =
        rendered_to_string(~H"""
        <UI.Form.input id="t1" name="t1" value="text" type="text" />
        """)

      assert html =~ "tl-control"
      assert html =~ ~s(type="text")

      # Textarea
      html =
        rendered_to_string(~H"""
        <UI.Form.input id="t2" name="t2" value="text" type="textarea" />
        """)

      assert html =~ "tl-control"
      assert html =~ ~s(<textarea)

      # Select
      html =
        rendered_to_string(~H"""
        <UI.Form.input id="t3" name="t3" value="1" type="select" options={[{"One", "1"}]} />
        """)

      assert html =~ "tl-control"
      assert html =~ ~s(<select)
      assert html =~ ~s(<option value="1")

      # Checkbox
      html =
        rendered_to_string(~H"""
        <UI.Form.input id="t4" name="t4" value="true" type="checkbox" />
        """)

      assert html =~ "tl-checkbox"
      assert html =~ ~s(type="checkbox")

      # Date
      html =
        rendered_to_string(~H"""
        <UI.Form.input id="t5" name="t5" value="2024-01-01" type="date" />
        """)

      assert html =~ "tl-control"
      assert html =~ ~s(type="date")
    end
  end

  describe "error_summary" do
    test "renders a focusable alert region with each message linked to its field" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.error_summary id="form-errors" errors={[{"email", "Email is invalid"}, {"name", "Name is required"}]} />
        """)

      assert html =~ ~s(role="alert")
      assert html =~ ~s(id="form-errors")
      # aria-labelledby points at the heading id
      assert html =~ ~r/aria-labelledby="form-errors-title"/
      assert html =~ ~r/id="form-errors-title"/
      # the summary itself is the focus target and each message links to the invalid field
      assert html =~ ~s(tabindex="-1")
      assert html =~ "phx-mounted"
      assert html =~ ~s(href="#email")
      assert html =~ ~s(href="#name")
      assert html =~ "Email is invalid"
      assert html =~ "Name is required"
      assert html =~ "<ul"
    end

    test "renders a heading from the title slot when provided" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.error_summary id="form-errors" errors={[{"email", "Email is invalid"}]}>
          <:title>Please fix the following</:title>
        </UI.Form.error_summary>
        """)

      assert html =~ "Please fix the following"
      assert html =~ ~s(href="#email")
    end

    test "renders a default heading when no title slot is supplied" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.error_summary id="form-errors" errors={[{"email", "Email is invalid"}]} />
        """)

      assert html =~ "There is a problem"
    end

    test "renders nothing when there are no errors" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.error_summary id="form-errors" errors={[]} />
        """)

      refute html =~ ~s(role="alert")
      refute html =~ "<ul"
    end
  end

  describe "field_group" do
    test "renders a fieldset and legend wrapping the inner content" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.field_group legend="Date range">
          <span>inner field</span>
        </UI.Form.field_group>
        """)

      assert html =~ "<fieldset"
      assert html =~ "<legend"
      assert html =~ "tl-filter-group"
      assert html =~ "tl-filter-group__legend"
      assert html =~ "Date range"
      assert html =~ "inner field"
    end

    test "passes through an extra class and global attributes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.field_group legend="Filters" class="extra-class" data-testid="grp">
          <span>content</span>
        </UI.Form.field_group>
        """)

      assert html =~ "tl-filter-group"
      assert html =~ "extra-class"
      assert html =~ ~s(data-testid="grp")
    end
  end

  describe "radio" do
    test "renders a radio group sharing one name with distinct ids and a checked selection" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.radio name="mode" value="b" options={[{"Option A", "a"}, {"Option B", "b"}]} />
        """)

      # both inputs share the same name
      assert html =~ ~s(name="mode")
      # exactly one name= group: both options reference mode
      assert length(Regex.scan(~r/name="mode"/, html)) == 2
      # distinct ids per option
      assert html =~ ~s(id="mode-a")
      assert html =~ ~s(id="mode-b")
      assert html =~ ~s(type="radio")
      # selected value is checked
      assert html =~ ~r/<input[^>]*id="mode-b"[^>]*checked/
      # each input has an associated visible label
      assert html =~ ~s(for="mode-a")
      assert html =~ ~s(for="mode-b")
      assert html =~ "Option A"
      assert html =~ "Option B"
    end
  end

  describe "switch" do
    test "renders a native checkbox styled as a switch with role and aria-checked" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.switch id="notify" name="notify" value={true} />
        """)

      assert html =~ ~s(role="switch")
      assert html =~ ~s(aria-checked="true")
      assert html =~ ~s(type="checkbox")
      assert html =~ ~s(id="notify")
      assert html =~ ~s(name="notify")
    end

    test "reflects unchecked state in aria-checked" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.switch id="notify" name="notify" value={false} />
        """)

      assert html =~ ~s(aria-checked="false")
      assert html =~ ~s(type="checkbox")
    end
  end

  describe "search" do
    test "renders a native search input carrying the control class" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.input id="q" name="q" value="" type="search" />
        """)

      assert html =~ ~s(type="search")
      assert html =~ "tl-control"
    end
  end

  describe "combobox" do
    test "renders a free-text combobox with linked options for keyboard selection" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Form.combobox id="city" name="city" value="" options={[{"Berlin", "berlin"}, {"Paris", "paris"}]} />
        """)

      assert html =~ ~s(role="combobox")
      assert html =~ ~s(aria-expanded="false")
      assert html =~ ~s(aria-haspopup="listbox")
      assert html =~ ~s(aria-controls="city-listbox")
      assert html =~ ~s(role="listbox")
      assert html =~ ~s(id="city-listbox")
      assert html =~ ~s(role="option")
      assert html =~ "Berlin"
      assert html =~ "Paris"
      assert html =~ ~s(id="city-option-0")
      assert html =~ ~s(id="city-option-1")
      assert html =~ ~s(aria-selected="false")
      assert html =~ ~s(name="city")
    end
  end

  describe "ref/1" do
    # A >40-char request or job ID so the visible (truncated) face differs from the full value.
    @long_ref "chg_00000000-0000-4000-8000-000000000171/correlation/abcdef0123456789"

    defp copy_targets(html) do
      Regex.scan(~r/data-tl-copy="([^"]*)"/, html) |> Enum.map(fn [_, v] -> v end)
    end

    test "binds data-tl-copy to the full value (== full, != visible) on a long ref" do
      assigns = %{value: @long_ref}

      html =
        rendered_to_string(~H"""
        <UI.Display.ref value={@value} kind="correlation" copy_label="Copy request or job ID" />
        """)

      # The mono code element carries the full value as the copy target and title.
      assert html =~ "tl-secondary-ref"
      assert html =~ ~s(data-tl-copy="#{@long_ref}")
      assert html =~ ~s(title="#{@long_ref}")
      assert html =~ "<details"
      assert html =~ ~s(<summary class="tl-button tl-button--ghost tl-disclosure-button">)
      assert html =~ "<span>Show full request or job id</span>"
      assert html =~ ~s(<code class="tl-value__full">#{@long_ref}</code>)

      # Every data-tl-copy binding equals the full value — never the truncated visible text.
      targets = copy_targets(html)
      assert targets != []
      assert html =~ "data-tl-copy-status"
      assert html =~ ~s(role="status")
      assert html =~ ~s(aria-live="polite")
      assert html =~ ~s(aria-atomic="true")

      assert Enum.all?(targets, &(&1 == @long_ref)),
             "every data-tl-copy must equal the full value"

      # The visible (truncated) face is shown but is NOT what gets copied (forensic D-02).
      visible = Presentation.ref(@long_ref, kind: :correlation).visible
      assert visible != @long_ref, "fixture must actually truncate so the test is meaningful"
      assert html =~ visible
      refute Enum.member?(targets, visible)
    end

    test "does not create a full-value disclosure for redacted tokens" do
      canary = "synthetic-secret-canary-239-6f71"

      assigns = %{
        token: %{text: "[REDACTED]", modifier: "tl-value--redacted", title: canary}
      }

      html =
        rendered_to_string(~H"""
        <UI.Display.value token={@token} label="secret before value" />
        """)

      assert html =~ "[REDACTED]"
      refute html =~ canary
      refute html =~ "<details"
      refute html =~ ~s(title=)
      refute html =~ "data-tl-copy"
      refute html =~ "aria-label"
    end

    test "copy_label is a required attr (omitting it warns at compile time — D-07)" do
      warnings =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          Code.compile_string("""
          defmodule Threadline.OperatorSurface.UITest.RefMissingLabel#{System.unique_integer([:positive])} do
            use Phoenix.Component
            alias Threadline.OperatorSurface.UI

            def render(assigns) do
              ~H"<UI.Display.ref value=\\"x\\" />"
            end
          end
          """)
        end)

      assert warnings =~ "copy_label",
             "omitting the required copy_label attr must emit a compile-time warning"
    end
  end

  describe "kv/1" do
    test "renders a tl-kv dl with dt from the required key attr and dd from the slot body" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.kv>
          <:item key="Correlation">corr-123</:item>
          <:item key="Actor">alice</:item>
        </UI.Display.kv>
        """)

      assert html =~ ~r/<dl class="tl-kv\s*"/
      assert html =~ "tl-kv__row"
      assert html =~ ~r/<dt[^>]*>\s*Correlation\s*<\/dt>/
      assert html =~ ~r/<dd[^>]*>.*corr-123.*<\/dd>/s
      assert html =~ ~r/<dt[^>]*>\s*Actor\s*<\/dt>/
      assert html =~ "alice"
    end
  end

  describe "data_table/1" do
    test "the :col label feeds both the <th> and every <td data-label> from one source" do
      assigns = %{rows: [%{a: "1", b: "2"}, %{a: "3", b: "4"}]}

      html =
        rendered_to_string(~H"""
        <UI.Data.data_table rows={@rows}>
          <:col :let={r} label="Status"><%= r.a %></:col>
          <:col :let={r} label="Count"><%= r.b %></:col>
        </UI.Data.data_table>
        """)

      assert html =~ "tl-table"
      assert html =~ "tl-table--responsive"
      # Header labels.
      assert html =~ ~r/<th[^>]*>\s*Status\s*<\/th>/
      assert html =~ ~r/<th[^>]*>\s*Count\s*<\/th>/
      # Each <td> carries data-label matching its column header.
      assert html =~ ~s(data-label="Status")
      assert html =~ ~s(data-label="Count")
      # No ARIA table roles (D-09).
      refute html =~ ~s(role="table")
      refute html =~ ~s(role="row")
      refute html =~ ~s(role="cell")
    end

    test "stream toggles phx-update=stream on the tbody; rows mode does not" do
      assigns = %{rows: [%{a: "1"}], stream: [{"runs-1", %{a: "1"}}]}

      rows_html =
        rendered_to_string(~H"""
        <UI.Data.data_table rows={@rows}>
          <:col :let={r} label="A"><%= r.a %></:col>
        </UI.Data.data_table>
        """)

      refute rows_html =~ ~s(phx-update="stream")

      stream_html =
        rendered_to_string(~H"""
        <UI.Data.data_table stream={@stream} row_id={fn {dom_id, _} -> dom_id end}>
          <:col :let={{_dom, r}} label="A"><%= r.a %></:col>
        </UI.Data.data_table>
        """)

      assert stream_html =~ ~s(phx-update="stream")
      assert stream_html =~ ~s(id="runs-1")
    end

    test "row_status emits a data-status stripe and :action slot hosts the kebab" do
      assigns = %{rows: [%{a: "1", status: "failed"}]}

      html =
        rendered_to_string(~H"""
        <UI.Data.data_table rows={@rows} row_status={fn r -> r.status end}>
          <:col :let={r} label="A"><%= r.a %></:col>
          <:action>menu</:action>
        </UI.Data.data_table>
        """)

      assert html =~ ~s(data-status="failed")
      assert html =~ "menu"
    end
  end

  describe "loading_state/1" do
    test "renders a role=status aria-busy block with a spinner and default text node" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.loading_state />
        """)

      assert html =~ ~s(role="status")
      assert html =~ ~s(aria-busy="true")
      assert html =~ "tl-spinner"
      assert html =~ "Loading audit changes"
    end

    test "accepts an inner_block override of the default text" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.loading_state>Loading cleanup history…</UI.Data.loading_state>
        """)

      assert html =~ "Loading cleanup history"
    end
  end

  describe "stale_banner/1" do
    test "renders a role=status warning strip above data with a refresh icon and as_of timestamp" do
      assigns = %{as_of: "2026-06-14 23:59 UTC"}

      html =
        rendered_to_string(~H"""
        <UI.Data.stale_banner as_of={@as_of} />
        """)

      assert html =~ "tl-alert"
      assert html =~ "tl-alert--warning"
      assert html =~ ~s(role="status")
      assert html =~ "tl-icon"
      assert html =~ "Could not refresh - showing last known audit data"
      assert html =~ "2026-06-14 23:59 UTC"
      assert html =~ "Retry"
    end

    test "names a custom object label in stale copy" do
      assigns = %{as_of: "2026-06-14 23:59 UTC"}

      html =
        rendered_to_string(~H"""
        <UI.Data.stale_banner as_of={@as_of} object_label="coverage status" />
        """)

      assert html =~
               "Could not refresh - showing last known coverage status from 2026-06-14 23:59 UTC. Retry."
    end
  end

  describe "empty_state variant extension (no_data / permission / unavailable)" do
    test "no_data renders role=status with a funnel icon and the filter heading" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.empty_state variant="no_data">
          <:title>No changes match these filters</:title>
          Clear the filter or widen the time range.
        </UI.Data.empty_state>
        """)

      assert html =~ "tl-empty--no_data"
      assert html =~ "No changes match these filters"
    end

    test "permission and unavailable are accepted variant values" do
      for variant <- ["permission", "unavailable"] do
        assigns = %{variant: variant}

        html =
          rendered_to_string(~H"""
          <UI.Data.empty_state variant={@variant}>
            <:title>Heading</:title>
            Body
          </UI.Data.empty_state>
          """)

        assert html =~ "tl-empty--#{variant}"
      end
    end
  end

  describe "data_state/1 — typed reason dispatch (DATA-03, D-13..D-16)" do
    @reason_cases [
      {:unauthorized, "alert", "You do not have access to this audit data", "lock"},
      {:no_data, "status", "No changes match these filters", "funnel"},
      {:source_down, "alert", "temporarily unavailable", "cloud_off"},
      {:redacted, "status", "Value redacted by policy", "eye_off"},
      {:pruned, "status", "Audit data pruned under retention", "archive"},
      {:loading, "status", "Loading audit changes", "spinner"},
      {:boom, "alert", "Could not load audit data", "warning"}
    ]

    defp data_state_html(reason) do
      assigns = %{reason: reason}

      rendered_to_string(~H"""
      <UI.Data.data_state reason={@reason} />
      """)
    end

    test "each typed reason renders its locked role + heading" do
      for {reason, role, heading, _icon} <- @reason_cases do
        html = data_state_html(reason)

        assert html =~ ~s(role="#{role}"),
               "reason #{inspect(reason)} should carry role=#{role}"

        assert html =~ heading,
               "reason #{inspect(reason)} should render heading fragment #{inspect(heading)}"
      end
    end

    test "the content-replacing states each use a distinct icon shape (D-16, no color alone)" do
      icon_paths = %{
        lock: "M6 11h12v9H6z",
        funnel: "M4 5h16l-6 7v6l-4 2v-8L4 5Z",
        cloud_off: "M3 3l18 18",
        eye_off: "M10.6 10.6a2 2 0 0 0 2.8 2.8",
        archive: "M9 11h6"
      }

      signatures =
        for reason <- [:unauthorized, :no_data, :source_down, :redacted, :pruned] do
          html = data_state_html(reason)
          assert html =~ "tl-icon"
          html
        end

      # Each state's expected glyph path is present.
      assert data_state_html(:unauthorized) =~ icon_paths.lock
      assert data_state_html(:no_data) =~ icon_paths.funnel
      assert data_state_html(:source_down) =~ icon_paths.cloud_off
      assert data_state_html(:redacted) =~ icon_paths.eye_off
      assert data_state_html(:pruned) =~ icon_paths.archive

      # No two content-replacing states share their whole rendered glyph set.
      first_paths =
        Enum.map(signatures, fn html ->
          ~r/<path[^>]*\bd="([^"]*)"/
          |> Regex.scan(html)
          |> Enum.map_join("|", fn [_, d] -> d end)
        end)

      assert length(Enum.uniq(first_paths)) == length(first_paths)
    end

    test "the three unavailable sub-cases state they are NOT a permissions issue" do
      for reason <- [:source_down, :redacted, :pruned] do
        assert data_state_html(reason) =~ "not a permissions issue",
               "unavailable reason #{inspect(reason)} must say it is not a permissions issue"
      end
    end

    test "state bodies state the cause and next action without blame" do
      assert data_state_html(:unauthorized) =~
               "The audit data exists; your account needs <code>audit:read</code>."

      assert data_state_html(:no_data) =~ "Clear a filter or widen the time range."

      assert data_state_html(:source_down) =~
               "Retry. If it fails again, check your application&#39;s logs."

      assert data_state_html(:redacted) =~
               "Check the redaction policy before relying on this view."

      assert data_state_html(:pruned) =~ "Check the retention window before relying on this view."

      assert data_state_html(:boom) =~
               "Retry. If it fails again, check your application's logs."
    end
  end

  describe "focus rescue (D-15) — error_state and permission heading" do
    test "error_state renders a tabindex=-1 heading and moves focus to it on mount" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.error_state>
          <:title>Could not load this timeline</:title>
          Retry, then check logs.
        </UI.Data.error_state>
        """)

      assert html =~ ~s(tabindex="-1")
      assert html =~ "phx-mounted"
    end

    test "the permission data-state renders a tabindex=-1 heading with focus moved on mount" do
      html = data_state_html(:unauthorized)

      assert html =~ ~s(tabindex="-1")
      assert html =~ "phx-mounted"
    end
  end

  # ===========================================================================
  # Phase 177 (GROUP-01 / GROUP-02) — RED Wave-0 component scaffolds.
  #
  # These pin the render + coordination contract for the five new meta-components
  # BEFORE any production code exists (Nyquist: tests precede code). They fail
  # today because UI.Display.stack/cluster, UI.Data.data_panel, UI.Page.toolbar/detail_header are undefined,
  # and turn GREEN in Plans 02 (stack/cluster/data_panel/toolbar) and 03
  # (detail_header + breadcrumb truncation). Do NOT add production code here.
  # ===========================================================================

  describe "stack/1 (D-02) [RED — Plan 02]" do
    test "owns vertical rhythm via gap classes and never raw child margins" do
      assigns = %{}

      section =
        rendered_to_string(~H"""
        <UI.Display.stack gap="section">
          <div>row a</div>
          <div>row b</div>
        </UI.Display.stack>
        """)

      assert section =~ "tl-stack"
      assert section =~ "tl-stack--section"
      assert section =~ "row a"

      default =
        rendered_to_string(~H"""
        <UI.Display.stack>
          <div>only</div>
        </UI.Display.stack>
        """)

      # Default gap is the stack rhythm.
      assert default =~ "tl-stack--stack"

      # The stack owns gap via flex — it must NOT push spacing through an inline
      # margin style on the element (that's the per-call-site class-soup D-02 kills).
      refute Regex.match?(~r/<div[^>]*style="[^"]*margin/, default)
    end
  end

  describe "cluster/1 (D-02) [RED — Plan 02]" do
    test "wraps horizontally and exposes a justify modifier" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Display.cluster justify="end">
          <button>search</button>
          <button>filter</button>
        </UI.Display.cluster>
        """)

      assert html =~ "tl-cluster"
      assert html =~ "tl-cluster--end"
      assert html =~ "search"
    end
  end

  describe "data_panel/1 (D-03 / D-06 / D-06c) [RED — Plan 02]" do
    test ":ok renders the data slot and a pager slot only when ok" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.data_panel state={:ok}>
          <:data><div id="the-data-table">rows</div></:data>
          <:pager><div id="the-pager">pager</div></:pager>
        </UI.Data.data_panel>
        """)

      assert html =~ "tl-data-panel"
      assert html =~ "the-data-table"
      # Pager renders in the :ok state.
      assert html =~ "the-pager"
    end

    test ":loading suppresses the data slot and shows the loading region" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.data_panel state={:loading}>
          <:data><div id="the-data-table">rows</div></:data>
          <:pager><div id="the-pager">pager</div></:pager>
        </UI.Data.data_panel>
        """)

      # The data slot is NOT rendered while loading (toolbar-disable is the page's job).
      refute html =~ "the-data-table"
      # A status loading region appears instead.
      assert html =~ ~s(role="status")
      assert html =~ ~s(aria-busy="true")
      assert html =~ "tl-spinner"
      assert html =~ "Loading audit changes"
      # Pager is hidden when not :ok.
      refute html =~ "the-pager"
    end

    test ":permission collapses the body to one message and suppresses the data slot" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
          <UI.Data.data_panel state={:permission} reason={:unauthorized}>
            <:data><div id="the-data-table">rows</div></:data>
          </UI.Data.data_panel>
        """)

      refute html =~ "the-data-table"
      assert html =~ "You do not have access to this audit data"
      # Focus-move on permission is delegated to the existing state family (D-06c):
      # the rendered output carries the focus-rescue heading, not a reinvention.
      assert html =~ ~s(tabindex="-1")
      assert html =~ "phx-mounted"
    end

    test "as_of renders a stale banner ABOVE the region regardless of state" do
      assigns = %{as_of: "2026-06-14 23:59 UTC"}

      for state <- [:ok, :loading] do
        assigns = Map.put(assigns, :state, state)

        html =
          rendered_to_string(~H"""
          <UI.Data.data_panel state={@state} as_of={@as_of}>
            <:data><div id="the-data-table">rows</div></:data>
          </UI.Data.data_panel>
          """)

        assert html =~ "tl-alert--warning", "stale banner must render for state #{inspect(state)}"
        assert html =~ "2026-06-14 23:59 UTC"

        # The stale banner sits ABOVE the data region container, never replacing it (D-176-14).
        banner_idx = :binary.match(html, "tl-alert--warning") |> elem(0)
        region_idx = :binary.match(html, "tl-data-panel__region") |> elem(0)

        assert banner_idx < region_idx,
               "stale banner must precede the data region (#{inspect(state)})"
      end
    end

    test ":permission/:unavailable without a typed reason fails loudly (never silently generic, D-176-16)" do
      assigns = %{}

      for state <- [:permission, :unavailable] do
        assigns = Map.put(assigns, :state, state)

        assert_raise ArgumentError, ~r/requires a typed :reason/, fn ->
          rendered_to_string(~H"""
          <UI.Data.data_panel state={@state}>
            <:data><div id="the-data-table">rows</div></:data>
          </UI.Data.data_panel>
          """)
        end
      end
    end

    test "an id state-keys the region so an in-place state swap replays the cross-fade (D-10.2)" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Data.data_panel id="txns" state={:loading}>
          <:data><div id="the-data-table">rows</div></:data>
        </UI.Data.data_panel>
        """)

      # The region id carries the state suffix so LiveView replaces it on a state swap.
      assert html =~ ~s(id="txns-region-loading")
    end
  end

  describe "toolbar/1 (D-06 / RESEARCH Pitfall 6) [RED — Plan 02]" do
    test "disabled emits aria-disabled + is-disabled and the controls carry HTML disabled" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Page.toolbar disabled={true}>
          <button disabled>Filter</button>
        </UI.Page.toolbar>
        """)

      assert html =~ "tl-toolbar"
      assert html =~ ~s(aria-disabled="true")
      assert html =~ "is-disabled"
      # pointer-events:none is the affordance; the HTML `disabled` attr is the
      # enforcement (the page sets it on controls from the same state assign).
      assert html =~ ~r/<button[^>]*\bdisabled/
    end

    test "enabled toolbar renders without the disabled coordination signals" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Page.toolbar disabled={false}>
          <button>Filter</button>
        </UI.Page.toolbar>
        """)

      assert html =~ "tl-toolbar"
      refute html =~ "is-disabled"
    end
  end

  describe "detail_header/1 (D-03) [RED — Plan 03]" do
    test "renders an <h2> title (not <h1>), a kv metadata block, and an actions cluster" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <UI.Page.detail_header title="tx_0192">
          <:metadata key="Actor">alice</:metadata>
          <:metadata key="When">just now</:metadata>
          <:actions><button>Export</button></:actions>
        </UI.Page.detail_header>
        """)

      assert html =~ "tl-detail-header"
      # page_header owns the single <h1>; the detail header is an <h2> (D-175-03).
      assert html =~ ~r/<h2[^>]*>\s*tx_0192\s*<\/h2>/
      refute html =~ "<h1"
      # Metadata is a kv block.
      assert html =~ "tl-kv"
      assert html =~ "Actor"
      assert html =~ "alice"
      # Actions render in a cluster.
      assert html =~ "tl-cluster"
      assert html =~ "Export"
    end
  end

  describe "page_header breadcrumbs (D-04 reconciled to D-14: keep list attr) [RED-ish — extends existing attr]" do
    test "renders the breadcrumb trail with the last crumb non-linked" do
      assigns = %{
        breadcrumbs: [
          %{label: "Timeline", href: "/audit/timeline"},
          %{label: "tx_0192"}
        ]
      }

      html =
        rendered_to_string(~H"""
        <UI.Page.page_header title="Transaction" breadcrumbs={@breadcrumbs} />
        """)

      assert html =~ ~s(<nav aria-label="Breadcrumb")
      # Ancestor crumb is a link.
      assert html =~ ~s(href="/audit/timeline")
      assert html =~ "Timeline"
      # Last crumb is the current location — rendered as plain text, not a link.
      assert html =~ ~r/<span[^>]*>\s*tx_0192\s*<\/span>/
    end
  end
end

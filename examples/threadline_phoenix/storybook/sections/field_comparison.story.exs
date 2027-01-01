defmodule ThreadlinePhoenixWeb.Storybook.Sections.FieldComparisonStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.ChangeDiff
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.{Presentation, Script}
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See how one captured field reads when it is new, changed, redacted, missing or long."
  end

  def source_doc do
    """
    Job: `job.acme-4521-investigation`. Route: `route.transaction`.

    The previews render `TransactionLive.field_comparison/1`, laid out as on the
    transaction page.

    Fixtures: `Fixtures.field_comparison_changes/0`, one stored row change per
    state, read through `Threadline.ChangeDiff`. The new reply and the closed
    ticket come from `Fixtures.acme_4521_transaction/0`. Current capture triggers
    store an earlier and a new value for every changed column, so the two
    states with a missing value need a row stored without one.

    Static previews: copying works; nothing reads the database.
    """
  end

  def render(assigns) do
    changes = Fixtures.field_comparison_changes()

    states =
      for {key, title, description} <- [
            {:insert, "New reply",
             "A new row has no earlier values, so each field shows what was saved."},
            {:update, "Ticket closed", "The earlier and the new value are both shown."},
            {:not_stored, "Table without earlier values",
             "This table doesn’t store earlier values, so only the new one shows."},
            {:redacted, "Redacted note edited",
             "A redacted column never shows what was typed, before or after."},
            {:null_value, "Ticket unassigned", "A cleared column shows null."},
            {:omitted, "Earlier value missing", "No earlier value was stored for this field."},
            {:absent, "New value missing",
             "The stored row has no value for this field after the change."},
            {:json, "Delivery details updated",
             "Structured values read as JSON and open in full."},
            {:long_text, "Long reply edited",
             "Long text is shortened in the middle and opens in full."}
          ] do
        %{
          id: Atom.to_string(key),
          title: title,
          description: description,
          fields: fields(Map.fetch!(changes, key))
        }
      end

    assigns = assign(assigns, :states, states)

    ~H"""
    <div class="psb-user-flow psb-section-states">
      <section :for={state <- @states} id={state.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href={"#" <> state.id}>{state.title}</a></h2>
          <p class="psb-user-flow__description">{state.description}</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js :if={state.id == "insert"} />
          <div class="tl-transaction-change-list">
            <div class="tl-change">
              <div class="tl-change__fields tl-diff">
                <TransactionLive.field_comparison
                  :for={field <- state.fields}
                  name={field["name"]}
                  before={before_token(field)}
                  after_value={Presentation.change_value_token(field, :after)}
                  copy
                  id_scope={"field-comparison-#{state.id}-#{field["name"]}"}
                />
              </div>
            </div>
          </div>
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp fields(change) do
    change
    |> ChangeDiff.from_audit_change(expand_insert_fields: true)
    |> Map.fetch!("field_changes")
  end

  # An earlier value is shown when one was stored, or marked as left out.
  defp before_token(field) do
    if Map.has_key?(field, "before") or Map.has_key?(field, "prior_state"),
      do: Presentation.change_value_token(field, :before)
  end
end

defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.AuditCleanup.Index do
  use PhoenixStorybook.Index

  def entry("retention_setup"), do: [name: "Check how cleanup is set up", index: 0]
  def entry("retention_health_check"), do: [name: "Check that cleanups are running", index: 1]

  def entry("retention_missing_history"),
    do: [name: "Find out why old changes are missing", index: 2]

  def entry("retention_start_cleanup"), do: [name: "Start an audit cleanup", index: 3]
  def entry("evidence_first_review"), do: [name: "Check an audit cleanup result", index: 4]
  def entry("evidence_repeat_review"), do: [name: "Review the same evidence again", index: 5]
end

defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.AuditCleanup.Index do
  use PhoenixStorybook.Index

  def entry("retention_health_check"), do: [name: "Check that cleanup is working", index: 0]

  def entry("retention_missing_history"),
    do: [name: "Find out why old changes are missing", index: 1]

  def entry("retention_retry_cleanup"),
    do: [name: "Run a failed cleanup again", index: 2]

  def entry("retention_start_cleanup"), do: [name: "Start an audit cleanup", index: 3]
  def entry("evidence_first_review"), do: [name: "Find the saved result for a cleanup", index: 4]
end

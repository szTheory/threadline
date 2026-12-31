defmodule ThreadlinePhoenixWeb.VendoredAssetsTest do
  @moduledoc """
  The example app serves a copy of the LiveView client. A copy left behind by a
  dependency bump pairs an old client with a new server.
  """

  use ExUnit.Case, async: true

  @served Path.expand("../../priv/static/assets/phoenix_live_view.esm.js", __DIR__)

  test "the served LiveView client is the locked dependency's own file" do
    locked = Application.app_dir(:phoenix_live_view, "priv/static/phoenix_live_view.esm.js")

    assert File.read!(@served) == File.read!(locked),
           "priv/static/assets/phoenix_live_view.esm.js differs from the locked " <>
             "phoenix_live_view #{Application.spec(:phoenix_live_view, :vsn)}: copy " <>
             "deps/phoenix_live_view/priv/static/phoenix_live_view.esm.js over it"
  end
end

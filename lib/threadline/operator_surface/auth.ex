if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Auth do
    @moduledoc """
    Uses host authorization callbacks to admit or halt Threadline operator LiveView mounts.
    """

    import Phoenix.LiveView

    alias Threadline.Semantics.ActorRef

    @typedoc "An option read by the operator LiveView authorization hook."
    @type on_mount_opt ::
            {:authorize_fn, function()}
            | {:scope_query_fn, function()}
            | Threadline.repo_opt()
            | {:schemas, %{optional(String.t() | atom()) => module()}}
            | {:theme, :dark | :light | :system | String.t()}
            | {:exports, boolean()}
            | {:export_authorize_fn, function()}
            | {:coverage_authorize_fn, function()}
            | {:policy_authorize_fn, function()}
            | {:evidence_authorize_fn, function()}

    @typedoc "String-keyed route parameters passed to an operator LiveView mount."
    @type on_mount_params :: %{optional(String.t()) => String.t()}

    @typedoc "An opaque host-defined value carried in the LiveView session."
    @type on_mount_session_value ::
            atom()
            | number()
            | bitstring()
            | pid()
            | port()
            | reference()
            | function()
            | tuple()
            | maybe_improper_list(on_mount_session_value(), on_mount_session_value())
            | %{optional(on_mount_session_value()) => on_mount_session_value()}

    @typedoc "String- or atom-keyed session values passed to an operator LiveView mount."
    @type on_mount_session :: %{
            optional(String.t() | atom()) => on_mount_session_value()
          }

    @doc """
    Allows or halts an operator LiveView mount using the host authorization callback.

    The callback receives the socket-shaped value and may return `:ok`, `true`,
    or `{:ok, scope}` to continue. Other results or callback exceptions halt the
    mount and redirect to `/`.

    ## Mount options

    - `:authorize_fn` — function. Optional here; the router macro requires a secure pipeline, this callback, or explicit acknowledgement.
    - `:scope_query_fn` — function. Optional. Applies host-owned query scoping.
    - `:repo` — `Ecto.Repo` module. Optional. Assigned to the LiveView socket.
    - `:schemas` — map from host table names to Ecto schema modules. Optional.
    - `:theme` — `:dark`, `:light`, or `:system`. Defaults to `:dark`.
    - `:exports` — boolean. Defaults to `true`; enables or disables export affordances.
    - `:export_authorize_fn` — function. Optional. Applies export-specific authorization.
    - `:coverage_authorize_fn` — function. Optional. Defaults to deny access to coverage.
    - `:policy_authorize_fn` — function. Optional. Defaults to deny access to policy views.
    - `:evidence_authorize_fn` — function. Optional. Defaults to deny access to evidence.

    Other mount options are consumed by the router macro or companion hooks.

    ## Returns

    - `{:cont, socket}` — authorization allows the mount.
    - `{:halt, socket}` — authorization denies or errors; the socket is redirected.
    """
    @spec on_mount(
            [on_mount_opt()],
            on_mount_params(),
            on_mount_session(),
            Phoenix.LiveView.Socket.t()
          ) :: {:cont, Phoenix.LiveView.Socket.t()} | {:halt, Phoenix.LiveView.Socket.t()}

    def on_mount(opts, _params, session, socket) do
      authorize_fn = Keyword.get(opts, :authorize_fn, fn _socket -> true end)
      scope_query_fn = Keyword.get(opts, :scope_query_fn)
      repo = Keyword.get(opts, :repo)
      schemas = Keyword.get(opts, :schemas, %{})
      {theme, time} = display_preferences(session, opts)

      socket =
        socket
        |> maybe_assign_session_user(session)
        |> maybe_assign_session_actor(session)
        |> Phoenix.Component.assign(:threadline_theme, theme)
        |> Phoenix.Component.assign(:threadline_time, time)
        |> Phoenix.Component.assign(:threadline_repo, repo)
        |> Phoenix.Component.assign(:threadline_schemas, schemas)
        |> Phoenix.Component.assign(:threadline_scope_query_fn, scope_query_fn)

      try do
        case authorize_fn.(socket) do
          :ok ->
            emit_telemetry(:granted, socket, nil)

            {:cont,
             socket
             |> Phoenix.Component.assign(:threadline_scope, nil)
             |> assign_exports_enabled(opts)
             |> assign_coverage_enabled(opts)
             |> assign_policy_enabled(opts)
             |> assign_evidence_enabled(opts)}

          true ->
            emit_telemetry(:granted, socket, nil)

            {:cont,
             socket
             |> Phoenix.Component.assign(:threadline_scope, nil)
             |> assign_exports_enabled(opts)
             |> assign_coverage_enabled(opts)
             |> assign_policy_enabled(opts)
             |> assign_evidence_enabled(opts)}

          {:ok, scope} when is_map(scope) ->
            socket =
              socket
              |> assign_fallback_actor(scope)
              |> Phoenix.Component.assign(:threadline_scope, scope)
              |> assign_exports_enabled(opts)
              |> assign_coverage_enabled(opts)
              |> assign_policy_enabled(opts)
              |> assign_evidence_enabled(opts)

            emit_telemetry(:granted, socket, scope)
            {:cont, socket}

          {:ok, scope} ->
            socket =
              socket
              |> Phoenix.Component.assign(:threadline_scope, scope)
              |> assign_exports_enabled(opts)
              |> assign_coverage_enabled(opts)
              |> assign_policy_enabled(opts)
              |> assign_evidence_enabled(opts)

            emit_telemetry(:granted, socket, nil)
            {:cont, socket}

          _ ->
            halt_unauthorized(socket, :denied)
        end
      rescue
        _ ->
          halt_unauthorized(socket, :error)
      end
    end

    defp halt_unauthorized(socket, result) do
      emit_telemetry(result, socket, nil)
      {:halt, redirect(socket, to: "/")}
    end

    defp emit_telemetry(result, _socket, scope) do
      Threadline.Telemetry.emit_operator_surface_authorize(result, nil, scope)
    end

    defp maybe_assign_session_actor(socket, session) when is_map(session) do
      case Map.get(session, "threadline_actor_ref") do
        serialized when is_binary(serialized) ->
          with {:ok, decoded} <- Jason.decode(serialized),
               {:ok, actor_ref} <- ActorRef.from_map(decoded) do
            Phoenix.Component.assign(socket, :threadline_actor_ref, actor_ref)
          else
            _ -> socket
          end

        _ ->
          socket
      end
    end

    defp maybe_assign_session_actor(socket, _session), do: socket

    defp assign_fallback_actor(socket, scope) when is_map(scope) do
      case scope_actor_ref(scope) do
        nil ->
          socket

        scope_actor_ref ->
          session_actor_ref = Map.get(socket.assigns, :threadline_actor_ref)
          reconcile_actor(socket, session_actor_ref, scope_actor_ref)
      end
    end

    # A session actor wins over the scope actor; a disagreement between them is
    # reported, never silently resolved. Without a session actor the scope actor
    # is assigned.
    defp reconcile_actor(socket, %ActorRef{} = session_actor_ref, scope_actor_ref) do
      if session_actor_ref != scope_actor_ref do
        emit_actor_mismatch(session_actor_ref, scope_actor_ref)
      end

      socket
    end

    defp reconcile_actor(socket, _session_actor_ref, scope_actor_ref) do
      Phoenix.Component.assign(socket, :threadline_actor_ref, scope_actor_ref)
    end

    defp scope_actor_ref(scope) when is_map(scope) do
      Map.get(scope, :actor_ref) || legacy_user_id_to_actor(Map.get(scope, :user_id))
    end

    defp legacy_user_id_to_actor(nil), do: nil

    defp legacy_user_id_to_actor(id) when is_binary(id) or is_integer(id) do
      case ActorRef.new(:user, to_string(id)) do
        {:ok, ref} -> ref
        _ -> nil
      end
    end

    defp emit_actor_mismatch(_session_actor_ref, _scope_actor_ref) do
      Threadline.Telemetry.emit_actor_ref_mismatch()
    end

    defp maybe_assign_session_user(socket, session) do
      case {socket.assigns[:current_user], session_user(session)} do
        {nil, nil} -> socket
        {nil, user} -> Phoenix.Component.assign(socket, :current_user, user)
        _ -> socket
      end
    end

    defp session_user(session) when is_map(session) do
      Map.get(session, "threadline_current_user") || Map.get(session, :threadline_current_user)
    end

    defp session_user(_session), do: nil

    defp display_preferences(session, opts) do
      session_theme = session["tl_theme"] || session[:tl_theme]
      theme_config = Keyword.get(opts, :theme, :dark)

      {
        normalize_theme(session_theme || theme_config),
        normalize_time(session["tl_time"] || session[:tl_time])
      }
    end

    defp normalize_theme(theme) when theme in [:light, "light"], do: "light"
    defp normalize_theme(theme) when theme in [:system, "system"], do: "system"
    defp normalize_theme(_theme), do: "dark"

    defp normalize_time(time) when time in [:local, "local"], do: "local"
    defp normalize_time(_time), do: "utc"

    defp assign_exports_enabled(socket, opts) do
      exports_enabled = Keyword.get(opts, :exports, true)
      export_authorize_fn = Keyword.get(opts, :export_authorize_fn)

      {enabled?, export_scope} =
        export_capability(exports_enabled, export_authorize_fn, socket)

      socket
      |> Phoenix.Component.assign(:threadline_exports_enabled, enabled?)
      |> Phoenix.Component.assign(:threadline_export_scope, export_scope)
    end

    defp export_capability(false, _export_authorize_fn, _socket), do: {false, nil}
    defp export_capability(true, nil, _socket), do: {true, nil}

    defp export_capability(true, export_authorize_fn, socket)
         when is_function(export_authorize_fn, 1) do
      mirror = %{assigns: socket.assigns}

      case export_authorize_fn.(mirror) do
        :ok -> {true, nil}
        true -> {true, nil}
        {:ok, scope} -> {true, scope}
        _ -> {false, nil}
      end
    rescue
      _ ->
        emit_export_authorize_error()
        {false, nil}
    end

    defp emit_export_authorize_error do
      Threadline.Telemetry.emit_export_authorize_error()
    end

    defp assign_coverage_enabled(socket, opts) do
      coverage_authorize_fn = Keyword.get(opts, :coverage_authorize_fn, fn _ -> false end)

      Phoenix.Component.assign(
        socket,
        :threadline_coverage_enabled,
        coverage_enabled_for_socket?(coverage_authorize_fn, socket)
      )
    end

    defp coverage_enabled_for_socket?(nil, _socket), do: false

    defp coverage_enabled_for_socket?(coverage_authorize_fn, socket)
         when is_function(coverage_authorize_fn, 1) do
      mirror = %{assigns: socket.assigns}

      case coverage_authorize_fn.(mirror) do
        :ok -> true
        true -> true
        {:ok, _scope} -> true
        _ -> false
      end
    rescue
      _ -> false
    end

    defp assign_policy_enabled(socket, opts) do
      policy_authorize_fn = Keyword.get(opts, :policy_authorize_fn, fn _ -> false end)

      socket
      |> Phoenix.Component.assign(:threadline_policy_authorize_fn, policy_authorize_fn)
      |> Phoenix.Component.assign(
        :threadline_policy_enabled,
        policy_enabled_for_socket?(policy_authorize_fn, socket)
      )
    end

    defp policy_enabled_for_socket?(nil, _socket), do: false

    defp policy_enabled_for_socket?(policy_authorize_fn, socket)
         when is_function(policy_authorize_fn, 1) do
      mirror = %{assigns: socket.assigns}

      case policy_authorize_fn.(mirror) do
        :ok -> true
        true -> true
        {:ok, _scope} -> true
        _ -> false
      end
    rescue
      _ -> false
    end

    defp assign_evidence_enabled(socket, opts) do
      evidence_authorize_fn = Keyword.get(opts, :evidence_authorize_fn, fn _ -> false end)

      Phoenix.Component.assign(
        socket,
        :threadline_evidence_enabled,
        evidence_enabled_for_socket?(evidence_authorize_fn, socket)
      )
    end

    defp evidence_enabled_for_socket?(nil, _socket), do: false

    defp evidence_enabled_for_socket?(evidence_authorize_fn, socket)
         when is_function(evidence_authorize_fn, 1) do
      mirror = %{assigns: socket.assigns}

      case evidence_authorize_fn.(mirror) do
        :ok -> true
        true -> true
        {:ok, _scope} -> true
        _ -> false
      end
    rescue
      _ -> false
    end
  end
end

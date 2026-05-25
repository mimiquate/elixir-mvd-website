defmodule ElixirMvdWebsite.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ElixirMvdWebsiteWeb.Telemetry,
      ElixirMvdWebsite.Repo,
      {DNSCluster,
       query: Application.get_env(:elixir_mvd_website, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ElixirMvdWebsite.PubSub},
      ElixirMvdWebsite.Cache,
      # Start the Finch HTTP client for sending emails
      {Finch, name: ElixirMvdWebsite.Finch},
      # Start a worker by calling: ElixirMvdWebsite.Worker.start_link(arg)
      # {ElixirMvdWebsite.Worker, arg},
      # Start to serve requests, typically the last entry
      ElixirMvdWebsiteWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ElixirMvdWebsite.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ElixirMvdWebsiteWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end

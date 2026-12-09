defmodule TekremIdeas.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TekremIdeas.Repo,
      {DNSCluster, query: Application.get_env(:tekrem_ideas, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: TekremIdeas.PubSub},
      {Finch, name: TekremIdeas.Finch},
      TekremIdeasWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: TekremIdeas.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    TekremIdeasWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end

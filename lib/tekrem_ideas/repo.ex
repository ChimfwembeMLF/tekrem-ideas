defmodule TekremIdeas.Repo do
  use Ecto.Repo,
    otp_app: :tekrem_ideas,
    adapter: Ecto.Adapters.Postgres
end

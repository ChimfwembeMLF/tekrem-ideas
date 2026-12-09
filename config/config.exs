import Config

config :tekrem_ideas,
  ecto_repos: [TekremIdeas.Repo],
  generators: [timestamp_type: :utc_datetime]

config :tekrem_ideas, TekremIdeasWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Phoenix.Endpoint.Cowboy2Adapter,
  render_errors: [
    formats: [html: TekremIdeasWeb.ErrorHTML, json: TekremIdeasWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: TekremIdeas.PubSub,
  live_view: [signing_salt: "tekremideas_lv_salt"]

config :tekrem_ideas, TekremIdeas.Mailer, adapter: Swoosh.Adapters.Local

config :esbuild,
    tekrem_ideas: [
    args: ~w(js/app.js --bundle --target=es2016 --outdir=../priv/static/assets),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
    ]

 config :tailwind,
       version: "3.4.6",
       tekrem_ideas: [
       args: ~w(
--config=tailwind.config.js
--input=css/app.css
--output=../priv/static/assets/app.css
       ),
       cd: Path.expand("../assets", __DIR__)
       ]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

# Use Pbkdf2 as the hashing algorithm
config :pbkdf2_elixir, :rounds, 160_000

import_config "#{config_env()}.exs"

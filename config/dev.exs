import Config

# config :tekrem_ideas, TekremIdeas.Repo,
#   username: "postgres",
#   password: "hannielic",
#   hostname: "localhost",
#   database: "tekrem_ideas_dev",
#   stacktrace: true,
#   show_sensitive_data_on_connection_error: true,
#   pool_size: 10


config :tekrem_ideas, TekremIdeas.Repo,
  username: "539091ab-85cd-4475-91e4-8eab8cd9023f-user",
  password: "pw-7a4cc326-536f-45cc-89df-48359c8a15ca",
  hostname: "us-central1-free-tier-barley.db.gigalixir.net",
  database: "539091ab-85cd-4475-91e4-8eab8cd9023f",
  stacktrace: true,
  show_sensitive_data_on_connection_error: true,
  pool_size: 10


config :tekrem_ideas, TekremIdeasWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "dev_secret_key_base_replace_in_prod_min64chars_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:default, ~w(--sourcemap=inline --watch)]},
    tailwind: {Tailwind, :install_and_run, [:default, ~w(--watch)]}
  ]

config :tekrem_ideas, TekremIdeasWeb.Endpoint,
  live_reload: [
    patterns: [
      ~r"priv/static/.*(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"priv/gettext/.*(po)$",
      ~r"lib/tekrem_ideas_web/(controllers|live|components)/.*(ex|heex)$"
    ]
  ]

config :tekrem_ideas, TekremIdeas.Mailer, adapter: TekremIdeas.Finch

config :logger, level: :debug
config :phoenix, :plug_init_mode, :runtime

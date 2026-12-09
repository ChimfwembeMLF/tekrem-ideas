import Config

config :tekrem_ideas, TekremIdeas.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "tekrem_ideas_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

config :tekrem_ideas, TekremIdeasWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "test_secret_key_base_replace_in_prod_min64chars_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
  server: false

config :tekrem_ideas, TekremIdeas.Mailer, adapter: Swoosh.Adapters.Test

config :logger, level: :warning
config :phoenix, :plug_init_mode, :runtime

# Faster hashing in tests
config :pbkdf2_elixir, :rounds, 1

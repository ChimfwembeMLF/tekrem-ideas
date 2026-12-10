import Config

if config_env() == :prod do
  database_url =
    System.get_env("DATABASE_URL") ||
      raise "environment variable DATABASE_URL is missing."

  maybe_ipv6 = if System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: []

  config :tekrem_ideas, TekremIdeas.Repo,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
    socket_options: maybe_ipv6

  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise "environment variable SECRET_KEY_BASE is missing. Run: mix phx.gen.secret"

  # Accept PHX_HOST with or without a scheme / trailing slash so that
  # check_origin and generated URLs stay correct regardless of formatting.
  host =
    (System.get_env("PHX_HOST") || "example.com")
    |> String.replace_prefix("https://", "")
    |> String.replace_prefix("http://", "")
    |> String.trim_trailing("/")

  port = String.to_integer(System.get_env("PORT") || "4000")

  config :tekrem_ideas, TekremIdeasWeb.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    http: [
      ip: {0, 0, 0, 0, 0, 0, 0, 0},
      port: port
    ],
    secret_key_base: secret_key_base,
    check_origin: [
      "//#{host}",
      "https://#{host}",
      "http://#{host}"
    ],
    server: true

  config :tekrem_ideas, TekremIdeas.Mailer,
    adapter: Swoosh.Adapters.Sendgrid,
    api_key: System.get_env("SENDGRID_API_KEY")
end

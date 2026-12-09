defmodule TekremIdeas.Accounts.UserToken do
  use Ecto.Schema
  import Ecto.Query

  @hash_algorithm :sha256
  @rand_size 32

  # Session tokens are valid for 60 days
  @session_validity_in_days 60

  schema "users_tokens" do
    field :token, :binary
    field :context, :string
    field :sent_to, :string

    belongs_to :user, TekremIdeas.Accounts.User

    timestamps(type: :utc_datetime, updated_at: false)
  end

  @doc "Builds a session token."
  def build_session_token(user) do
    token = :crypto.strong_rand_bytes(@rand_size)
    {token, %TekremIdeas.Accounts.UserToken{token: token, context: "session", user_id: user.id}}
  end

  @doc "Query to verify a session token."
  def verify_session_token_query(token) do
    query =
      from token in by_token_and_context_query(token, "session"),
        join: user in assoc(token, :user),
        where: token.inserted_at > ago(@session_validity_in_days, "day"),
        select: user

    {:ok, query}
  end

  @doc "Returns the token struct for a given context."
  def by_token_and_context_query(token, context) do
    from TekremIdeas.Accounts.UserToken, where: [token: ^token, context: ^context]
  end

  @doc "Returns all tokens for a given user."
  def by_user_and_contexts_query(user, :all) do
    from t in TekremIdeas.Accounts.UserToken, where: t.user_id == ^user.id
  end

  def by_user_and_contexts_query(user, [_ | _] = contexts) do
    from t in TekremIdeas.Accounts.UserToken,
      where: t.user_id == ^user.id and t.context in ^contexts
  end
end

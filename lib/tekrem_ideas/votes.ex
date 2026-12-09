defmodule TekremIdeas.Votes do
  @moduledoc "Context for upvoting ideas. Broadcasts real-time updates via PubSub."

  import Ecto.Query, warn: false
  alias TekremIdeas.Repo
  alias TekremIdeas.Votes.Vote
  alias TekremIdeas.Ideas

  @topic "votes"

  @doc "Returns true if the given user has voted on the given idea."
  def has_voted?(nil, _idea_id), do: false

  def has_voted?(user_id, idea_id) do
    Repo.exists?(from v in Vote, where: v.user_id == ^user_id and v.idea_id == ^idea_id)
  end

  @doc "Toggles a vote: adds if not present, removes if already voted."
  def toggle_vote(user_id, idea_id) do
    idea = Ideas.get_public_idea_by_slug_or_id(idea_id)

    cond do
      is_nil(idea) ->
        {:error, :not_found}

      has_voted?(user_id, idea_id) ->
        remove_vote(user_id, idea, idea_id)

      true ->
        add_vote(user_id, idea, idea_id)
    end
  end

  @doc "Subscribe to vote updates for a specific idea."
  def subscribe(idea_id) do
    Phoenix.PubSub.subscribe(TekremIdeas.PubSub, "#{@topic}:#{idea_id}")
  end

  @doc "Broadcast a vote update to all subscribers."
  def broadcast_vote_update(idea_id, vote_count) do
    Phoenix.PubSub.broadcast(
      TekremIdeas.PubSub,
      "#{@topic}:#{idea_id}",
      {:vote_updated, idea_id, vote_count}
    )
  end

  # ── Private ───────────────────────────────────────────────────────

  defp add_vote(user_id, idea, idea_id) do
    Ecto.Multi.new()
    |> Ecto.Multi.insert(:vote, Vote.changeset(%Vote{}, %{user_id: user_id, idea_id: idea_id}))
    |> Ecto.Multi.run(:idea, fn _repo, _changes ->
      Ideas.increment_vote_count(idea)
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{idea: updated_idea}} ->
        broadcast_vote_update(idea_id, updated_idea.vote_count)
        {:ok, :voted, updated_idea.vote_count}

      {:error, :vote, changeset, _} ->
        {:error, changeset}
    end
  end

  defp remove_vote(user_id, idea, idea_id) do
    Ecto.Multi.new()
    |> Ecto.Multi.delete_all(
      :vote,
      from(v in Vote, where: v.user_id == ^user_id and v.idea_id == ^idea_id)
    )
    |> Ecto.Multi.run(:idea, fn _repo, _changes ->
      Ideas.decrement_vote_count(idea)
    end)
    |> Repo.transaction()
    |> case do
      {:ok, %{idea: updated_idea}} ->
        broadcast_vote_update(idea_id, updated_idea.vote_count)
        {:ok, :unvoted, updated_idea.vote_count}

      {:error, _, changeset, _} ->
        {:error, changeset}
    end
  end
end

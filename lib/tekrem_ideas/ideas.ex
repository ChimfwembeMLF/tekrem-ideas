defmodule TekremIdeas.Ideas do
  @moduledoc "Context for project ideas — CRUD, search, filtering, and public access."

  import Ecto.Query, warn: false
  alias TekremIdeas.Repo
  alias TekremIdeas.Ideas.Idea
  alias TekremIdeas.Votes.Vote

  # ── User-scoped queries ───────────────────────────────────────────

  @doc "Returns a paginated, filtered list of ideas for a given user."
  def list_ideas(user_id, opts \\ []) do
    search = Keyword.get(opts, :search, "")
    status = Keyword.get(opts, :status, nil)
    category = Keyword.get(opts, :category, nil)
    sort = Keyword.get(opts, :sort, :newest)
    page = Keyword.get(opts, :page, 1)
    per_page = 6

    Idea
    |> where([i], i.user_id == ^user_id)
    |> filter_by_search(search)
    |> filter_by_status(status)
    |> filter_by_category(category)
    |> apply_sort(sort)
    |> paginate(page, per_page)
    |> Repo.all()
  end

  @doc "Returns the total count of ideas for pagination metadata."
  def count_ideas(user_id, opts \\ []) do
    search = Keyword.get(opts, :search, "")
    status = Keyword.get(opts, :status, nil)
    category = Keyword.get(opts, :category, nil)

    Idea
    |> where([i], i.user_id == ^user_id)
    |> filter_by_search(search)
    |> filter_by_status(status)
    |> filter_by_category(category)
    |> select([i], count(i.id))
    |> Repo.one()
  end

  @doc "Gets a single idea owned by the given user. Raises if not found."
  def get_user_idea!(user_id, id) do
    Repo.get_by!(Idea, id: id, user_id: user_id)
  end

  @doc "Gets a public idea by slug. Returns nil if not found or private."
  def get_public_idea_by_slug(slug) do
    Repo.get_by(Idea, slug: slug, is_public: true)
  end

  @doc "Gets a public idea by id (used internally for voting)."
  def get_public_idea_by_slug_or_id(id) when is_integer(id) do
    Repo.get(Idea, id)
  end

  def get_public_idea_by_slug_or_id(slug) when is_binary(slug) do
    case Integer.parse(slug) do
      {id, ""} -> Repo.get(Idea, id)
      _ -> get_public_idea_by_slug(slug)
    end
  end

  @doc "Creates a new idea for a user."
  def create_idea(user_id, attrs) do
    attrs = Map.put(attrs, "user_id", user_id)

    %Idea{}
    |> Idea.changeset(attrs)
    |> maybe_fix_slug_conflict()
    |> Repo.insert()
  end

  @doc "Updates an existing idea."
  def update_idea(%Idea{} = idea, attrs) do
    idea
    |> Idea.changeset(attrs)
    |> maybe_fix_slug_conflict()
    |> Repo.update()
  end

  @doc "Deletes an idea."
  def delete_idea(%Idea{} = idea) do
    Repo.delete(idea)
  end

  @doc "Returns an Ecto changeset for tracking changes."
  def change_idea(%Idea{} = idea, attrs \\ %{}) do
    Idea.changeset(idea, attrs)
  end

  # ── Explore / Public ──────────────────────────────────────────────

  @doc "Returns top public ideas sorted by vote count."
def list_public_ideas(opts \\ []) do
  search = Keyword.get(opts, :search, "")
  category = Keyword.get(opts, :category, nil)
  sort = Keyword.get(opts, :sort, "top")
  page = Keyword.get(opts, :page, 1)
  user_id = Keyword.get(opts, :user_id, nil)
  per_page = 6

  base_query =
    Idea
    |> where([i], i.is_public == true)
    |> filter_by_search(search)
    |> filter_by_category(category)

  total_count = Repo.aggregate(base_query, :count, :id)

  ideas =
    base_query
    |> apply_sort(sort)
    |> paginate(page, per_page)
    |> Repo.all()
    |> maybe_mark_voted(user_id)

  %{
    ideas: ideas,
    page: page,
    per_page: per_page,
    total_count: total_count,
    total_pages: ceil(total_count / per_page)
  }
end

defp apply_sort(query, "newest"), do: order_by(query, [i], desc: i.inserted_at)
defp apply_sort(query, "updated"), do: order_by(query, [i], desc: i.updated_at)
defp apply_sort(query, _top),     do: order_by(query, [i], [desc: i.vote_count, desc: i.inserted_at])

defp maybe_mark_voted(ideas, nil), do: Enum.map(ideas, &Map.put(&1, :user_voted, false))
defp maybe_mark_voted(ideas, user_id) do
  idea_ids = Enum.map(ideas, & &1.id)
  voted_ids =
    Vote
    |> where([v], v.user_id == ^user_id and v.idea_id in ^idea_ids)
    |> select([v], v.idea_id)
    |> Repo.all()
    |> MapSet.new()

  Enum.map(ideas, &Map.put(&1, :user_voted, MapSet.member?(voted_ids, &1.id)))
end

  @doc "Returns all distinct categories used by a user."
  def list_user_categories(user_id) do
    Idea
    |> where([i], i.user_id == ^user_id and not is_nil(i.category))
    |> select([i], i.category)
    |> distinct(true)
    |> Repo.all()
  end

  # ── Vote count management ─────────────────────────────────────────

  @doc "Increments the cached vote_count on an idea."
  def increment_vote_count(%Idea{} = idea) do
    idea
    |> Ecto.Changeset.change(vote_count: idea.vote_count + 1)
    |> Repo.update()
  end

  @doc "Decrements the cached vote_count on an idea (min 0)."
  def decrement_vote_count(%Idea{} = idea) do
    new_count = max(0, idea.vote_count - 1)

    idea
    |> Ecto.Changeset.change(vote_count: new_count)
    |> Repo.update()
  end

  # ── Private helpers ───────────────────────────────────────────────

  defp filter_by_search(query, nil), do: query
  defp filter_by_search(query, ""), do: query

  defp filter_by_search(query, search) do
    term = "%#{search}%"
    where(query, [i], ilike(i.title, ^term) or ilike(i.description, ^term))
  end

  defp filter_by_status(query, nil), do: query
  defp filter_by_status(query, ""), do: query
  defp filter_by_status(query, status), do: where(query, [i], i.status == ^status)

  defp filter_by_category(query, nil), do: query
  defp filter_by_category(query, ""), do: query
  defp filter_by_category(query, category), do: where(query, [i], i.category == ^category)

  defp apply_sort(query, :newest), do: order_by(query, [i], desc: i.inserted_at)
  defp apply_sort(query, :oldest), do: order_by(query, [i], asc: i.inserted_at)
  defp apply_sort(query, :votes), do: order_by(query, [i], desc: i.vote_count)
  defp apply_sort(query, :priority), do: order_by(query, [i], asc: i.priority, desc: i.inserted_at)
  defp apply_sort(query, _), do: apply_sort(query, :newest)

  defp paginate(query, page, per_page) do
    offset = (page - 1) * per_page
    query |> limit(^per_page) |> offset(^offset)
  end

  # Appends a random suffix to slug if there's a conflict
  defp maybe_fix_slug_conflict(changeset) do
    case Ecto.Changeset.get_change(changeset, :slug) do
      nil ->
        changeset

      slug ->
        if slug_taken?(slug) do
          suffix = :crypto.strong_rand_bytes(3) |> Base.url_encode64(padding: false) |> String.downcase()
          Ecto.Changeset.put_change(changeset, :slug, "#{slug}-#{suffix}")
        else
          changeset
        end
    end
  end

  defp slug_taken?(slug) do
    Repo.exists?(from i in Idea, where: i.slug == ^slug)
  end
end

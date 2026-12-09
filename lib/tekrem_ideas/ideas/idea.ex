defmodule TekremIdeas.Ideas.Idea do
  use Ecto.Schema
  import Ecto.Changeset

  @statuses ~w(draft in_progress launched archived)
  @slug_max_attempts 5

  schema "ideas" do
    field :title, :string
    field :slug, :string
    field :description, :string
    field :status, :string, default: "draft"
    field :category, :string
    field :tags, {:array, :string}, default: []
    field :is_public, :boolean, default: false
    field :priority, :integer, default: 0
    field :vote_count, :integer, default: 0

    belongs_to :user, TekremIdeas.Accounts.User
    has_many :votes, TekremIdeas.Votes.Vote

    timestamps(type: :utc_datetime)
  end

  @required_fields ~w(title user_id)a
  @optional_fields ~w(description status category tags is_public priority slug)a

  def changeset(idea, attrs) do
    idea
    |> cast(attrs, @required_fields ++ @optional_fields)
    |> validate_required(@required_fields)
    |> validate_length(:title, min: 3, max: 255)
    |> validate_length(:description, max: 10_000)
    |> validate_inclusion(:status, @statuses)
    |> maybe_generate_slug()
    |> unique_constraint(:slug)
  end

  def statuses, do: @statuses

  # ── Slug Generation ───────────────────────────────────────────────

  defp maybe_generate_slug(changeset) do
    case get_change(changeset, :title) do
      nil ->
        changeset

      title ->
        slug = Slug.slugify(title, separator: "-", lowercase: true)
        put_change(changeset, :slug, slug)
    end
  end
end

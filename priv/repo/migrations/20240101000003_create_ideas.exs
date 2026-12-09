defmodule TekremIdeas.Repo.Migrations.CreateIdeas do
  use Ecto.Migration

  def up do
    create table(:ideas) do
      add :title, :string, null: false
      add :slug, :string, null: false
      add :description, :text
      add :status, :string, null: false, default: "draft"
      add :category, :string
      add :tags, {:array, :string}, default: []
      add :is_public, :boolean, default: false, null: false
      add :priority, :integer, default: 0
      add :vote_count, :integer, default: 0, null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:ideas, [:slug])
    create index(:ideas, [:user_id])
    create index(:ideas, [:status])
    create index(:ideas, [:is_public])
    create index(:ideas, [:vote_count])

    # Full-text search: GIN index on tsvector of title + description
    execute """
    ALTER TABLE ideas
    ADD COLUMN search_vector tsvector
    GENERATED ALWAYS AS (
      to_tsvector('english',
        coalesce(title, '') || ' ' || coalesce(description, '')
      )
    ) STORED;
    """

    execute "CREATE INDEX ideas_search_vector_idx ON ideas USING GIN(search_vector);"
  end

  def down do
    drop table(:ideas)
  end
end

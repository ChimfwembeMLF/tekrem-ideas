defmodule TekremIdeas.Repo.Migrations.CreateVotes do
  use Ecto.Migration

  def change do
    create table(:votes) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :idea_id, references(:ideas, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:votes, [:user_id, :idea_id])
    create index(:votes, [:idea_id])
  end
end

defmodule TekremIdeas.Votes.Vote do
  use Ecto.Schema
  import Ecto.Changeset

  schema "votes" do
    belongs_to :user, TekremIdeas.Accounts.User
    belongs_to :idea, TekremIdeas.Ideas.Idea

    timestamps(type: :utc_datetime)
  end

  def changeset(vote, attrs) do
    vote
    |> cast(attrs, [:user_id, :idea_id])
    |> validate_required([:user_id, :idea_id])
    |> unique_constraint([:user_id, :idea_id], name: :votes_user_id_idea_id_index)
  end
end

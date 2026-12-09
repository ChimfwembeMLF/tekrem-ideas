defmodule TekremIdeasWeb.UsersController do
  use TekremIdeasWeb, :controller
  alias TekremIdeas.Accounts
  alias TekremIdeasWeb.UserAuth


  def create_user(conn, %{"user" => user_params}) do

    case Accounts.register_user(user_params) do
      {:ok, user} ->
          conn
          |> put_flash(:info, "Welcome to TekremIDEAs!")
          |> UserAuth.log_in_user(user, user_params)


      {:error, %Ecto.Changeset{} = changeset} ->
        conn
          |> put_flash(:error, traverse_errors(changeset.errors))
          |> redirect(to: ~p"/users/register")
    end
  end

  def traverse_errors(errors) do
    errors = for {key, {msg, _opts}} <- errors, do: "#{key} #{msg}"
    List.first(errors)
  end
end

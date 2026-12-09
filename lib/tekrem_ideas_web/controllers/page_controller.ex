defmodule TekremIdeasWeb.PageController do
  use TekremIdeasWeb, :controller

  def home(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: ~p"/ideas")
    else
      render(conn, :home, layout: false)
    end
  end
end

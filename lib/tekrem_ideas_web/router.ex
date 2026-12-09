defmodule TekremIdeasWeb.Router do
  use TekremIdeasWeb, :router

  import TekremIdeasWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TekremIdeasWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  # ── Public routes (no auth required) ─────────────────────────────
  scope "/", TekremIdeasWeb do
    pipe_through :browser

    get "/", PageController, :home

    # Public idea view (shareable URL)
    live "/ideas/:slug/public", IdeaLive.PublicShow, :show

    # Explore / leaderboard
    live "/explore", ExploreLive.Index, :index
    post "/users/create", UsersController, :create_user
    delete "/users/log_out", UserSessionController, :delete
  end

  # ── Auth routes ───────────────────────────────────────────────────
  scope "/", TekremIdeasWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    live_session :redirect_if_authenticated,
      on_mount: [{TekremIdeasWeb.UserAuth, :redirect_if_user_is_authenticated}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log_in", UserLive.Login, :new
    end

    post "/users/log_in", UserSessionController, :create
  end

  # ── Protected routes (must be logged in) ─────────────────────────
  scope "/", TekremIdeasWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated,
      on_mount: [{TekremIdeasWeb.UserAuth, :ensure_authenticated}] do
      # Ideas CRUD
      live "/ideas", IdeaLive.Index, :index
      live "/ideas/new", IdeaLive.Index, :new
      live "/ideas/:id/edit", IdeaLive.Index, :edit
      live "/ideas/:id/show", IdeaLive.Show, :show
      live "/ideas/:id/show/edit", IdeaLive.Show, :edit

      # Settings
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm_email/:token", UserLive.Settings, :confirm_email
    end
  end

  # ── Session management ────────────────────────────────────────────
  scope "/", TekremIdeasWeb do
    pipe_through :browser

    delete "/users/log_out", UserSessionController, :delete
  end

  # Dev-only routes
  if Application.compile_env(:tekrem_ideas, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser
      live_dashboard "/dashboard", metrics: TekremIdeasWeb.Telemetry
    end
  end
end

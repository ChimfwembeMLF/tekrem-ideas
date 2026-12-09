defmodule TekremIdeasWeb.UserLive.Login do
  use TekremIdeasWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    email = Phoenix.Flash.get(socket.assigns.flash, :email)
    form = to_form(%{"email" => email}, as: "user")

    {:ok, assign(socket, form: form, page_title: "Sign In")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gradient-to-br from-blue-50 to-white flex items-center justify-center px-4">
      <div class="w-full max-w-md">
        <div class="text-center mb-8">
          <h1 class="text-3xl font-bold text-gray-900">TekremIDEAs</h1>
          <p class="text-gray-500 mt-1">Welcome back</p>
        </div>

        <div class="bg-white rounded-2xl border border-gray-200 shadow-sm p-8">
          <h2 class="text-xl font-semibold text-gray-900 mb-6">Sign in to your account</h2>

          <.simple_form for={@form} id="login_form" action={~p"/users/log_in"} method="post">
            <.input field={@form[:email]} type="email" label="Email" required />
            <.input field={@form[:password]} type="password" label="Password" required />
            <.input field={@form[:remember_me]} type="checkbox" label="Keep me logged in" />
            <:actions>
              <.button class="w-full" phx-disable-with="Signing in...">
                Sign In
              </.button>
            </:actions>
          </.simple_form>

          <p class="mt-4 text-center text-sm text-gray-500">
            Don't have an account?
            <.link href={~p"/users/register"} class="text-blue-600 hover:text-blue-800 font-medium">Sign up</.link>
          </p>
        </div>
      </div>
    </div>
    """
  end
end

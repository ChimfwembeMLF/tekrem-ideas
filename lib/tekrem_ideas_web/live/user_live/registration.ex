defmodule TekremIdeasWeb.UserLive.Registration do
  use TekremIdeasWeb, :live_view

  alias TekremIdeas.Accounts
  alias TekremIdeas.Accounts.User

  @impl true
  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_registration(%User{})

    {:ok,
     socket
     |> assign(:page_title, "Create an Account")
     |> assign(:trigger_submit, false)
     |> assign(:check_errors, false)
     |> assign_form(changeset)}
  end


  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_registration(%User{}, user_params)
    {:noreply, assign_form(socket, Map.put(changeset, :action, :validate))}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")

    if changeset.valid? do
      assign(socket, form: form, check_errors: false)
    else
      assign(socket, form: form)
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gradient-to-br from-blue-50 to-white flex items-center justify-center px-4">
      <div class="w-full max-w-md">
        <div class="text-center mb-8">
          <h1 class="text-3xl font-bold text-gray-900">TekremIDEAs</h1>
          <p class="text-gray-500 mt-1">Capture your project ideas in one place</p>
        </div>

        <div class="bg-white rounded-2xl border border-gray-200 shadow-sm p-8">
          <h2 class="text-xl font-semibold text-gray-900 mb-6">Create an account</h2>

          <.simple_form for={@form}
             id="registration_form"
             action={~p"/users/create"}
             phx-change="validate">
            <.error :if={@check_errors}>
              Please fix the errors below.
            </.error>
            <.input field={@form[:email]} type="email" label="Email" required />
            <.input field={@form[:password]} type="password" label="Password" required />
            <:actions>
              <.button class="w-full" phx-disable-with="Creating account...">
                Create Account
              </.button>
            </:actions>
          </.simple_form>

          <p class="mt-4 text-center text-sm text-gray-500">
            Already have an account?
            <.link href={~p"/users/log_in"} class="text-blue-600 hover:text-blue-800 font-medium">Log in</.link>
          </p>
        </div>
      </div>
    </div>
    """
  end
end

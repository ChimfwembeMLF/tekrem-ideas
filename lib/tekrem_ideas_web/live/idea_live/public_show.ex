defmodule TekremIdeasWeb.IdeaLive.PublicShow do
  use TekremIdeasWeb, :live_view

  alias TekremIdeas.Ideas
  alias TekremIdeas.Votes
  alias TekremIdeas.Accounts


  @impl true
  def mount(%{"slug" => slug}, session, socket) do
     IO.inspect(session, label: "Current User in PublicShow")

    case Ideas.get_public_idea_by_slug(slug) do
      nil ->
        {:ok, socket |> put_flash(:error, "Idea not found.") |> redirect(to: ~p"/explore")}

      idea ->
        if connected?(socket), do: Votes.subscribe(idea.id)

        user_id = set_user_id(socket, session)

        has_voted = Votes.has_voted?(user_id, idea.id)

        {:ok,
         socket
         |> assign(:page_title, idea.title)
         |> assign(user_id: user_id)
         |> assign(:idea, idea)
         |> assign(:has_voted, has_voted)
         |> assign(:vote_count, idea.vote_count)}
    end
  end


  defp set_user_id(socket, session) do
    if socket.assigns[:current_user] do
          socket.assigns.current_user.id
      else
      if session["user_token"] do
        Accounts.get_user_by_session_token(session["user_token"]) |> case do
          nil -> nil
          user -> user.id
        end
      else
        nil
      end
    end
  end

  @impl true
  def handle_info({:vote_updated, _idea_id, vote_count}, socket) do
    {:noreply, assign(socket, :vote_count, vote_count)}
  end

  @impl true
  def handle_event("vote", _params, %{assigns: %{user_id: nil}} = socket) do
    {:noreply,
     socket
     |> put_flash(:error, "You must be logged in to vote.")
     |> redirect(to: ~p"/users/log_in")}
  end

  def handle_event("vote", _params, socket) do
    user_id = socket.assigns.user_id
    idea_id = socket.assigns.idea.id

    case Votes.toggle_vote(user_id, idea_id) do
      {:ok, :voted, count} ->
        {:noreply, socket |> assign(:has_voted, true) |> assign(:vote_count, count)}

      {:ok, :unvoted, count} ->
        {:noreply, socket |> assign(:has_voted, false) |> assign(:vote_count, count)}

      {:error, _} ->
        {:noreply, put_flash(socket, :error, "Something went wrong. Please try again.")}
    end
  end

   defp render_markdown(content) do
    content
    |> Earmark.as_html!()
    |> HtmlSanitizeEx.basic_html()
    |> Phoenix.HTML.raw()
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gradient-to-br from-blue-50 to-white flex items-start justify-center pt-16 px-4">
      <div class="w-full max-w-2xl">
        <!-- Back to explore -->
        <div class="mb-6">
          <.link href={~p"/explore"} class="text-sm text-blue-600 hover:text-blue-800 flex items-center gap-1">
            ← Explore ideas
          </.link>
        </div>

        <!-- Idea card -->
        <div class="bg-white rounded-2xl border border-gray-200 shadow-sm p-8">
          <div class="flex items-start justify-between gap-4 mb-4">
            <h1 class="text-2xl font-bold text-gray-900 leading-snug"><%= @idea.title %></h1>
            <span class={"text-sm font-medium px-3 py-1 rounded-full whitespace-nowrap #{status_color(@idea.status)}"}>
              <%= @idea.status |> String.replace("_", " ") |> String.capitalize() %>
            </span>
          </div>

          <%= if @idea.category do %>
            <div class="mb-3">
              <span class="bg-blue-50 text-blue-700 text-sm font-medium px-3 py-1 rounded-full">
                <%= @idea.category %>
              </span>
            </div>
          <% end %>

          <%= if @idea.description do %>
            <p class="text-gray-700 leading-relaxed mt-4 mb-6 whitespace-pre-wrap"><%= render_markdown(@idea.description) %></p>
          <% end %>

          <%= if length(@idea.tags || []) > 0 do %>
            <div class="flex flex-wrap gap-2 mb-6">
              <%= for tag <- @idea.tags do %>
                <span class="bg-gray-100 text-gray-600 text-sm px-2.5 py-1 rounded-full">#<%= tag %></span>
              <% end %>
            </div>
          <% end %>

          <!-- Vote section -->
          <div class="border-t border-gray-100 pt-6 flex items-center justify-between">
            <div class="text-sm text-gray-400">
              Shared on <%= Calendar.strftime(@idea.inserted_at, "%B %d, %Y") %>
            </div>

            <button
              phx-click="vote"
              class={"flex items-center gap-2 px-5 py-2.5 rounded-xl font-medium text-sm transition-all #{if @has_voted, do: "bg-blue-600 text-white hover:bg-blue-700", else: "bg-gray-100 text-gray-700 hover:bg-blue-50 hover:text-blue-700 border border-gray-200"}"}
            >
              <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
                <path fill-rule="evenodd" d="M3.293 9.707a1 1 0 010-1.414l6-6a1 1 0 011.414 0l6 6a1 1 0 01-1.414 1.414L11 5.414V17a1 1 0 11-2 0V5.414L4.707 9.707a1 1 0 01-1.414 0z" clip-rule="evenodd" />
              </svg>
              <%= @vote_count %> <%= if @has_voted, do: "Voted", else: "Upvote" %>
            </button>
          </div>
        </div>

        <!-- Share URL -->
        <div class="mt-4 bg-white rounded-xl border border-gray-200 p-4 flex items-center gap-3">
          <span class="text-xs text-gray-500 flex-1 font-mono truncate">
            <%= TekremIdeasWeb.Endpoint.url() %>/ideas/<%= @idea.slug %>/public
          </span>
          <button
            onclick={"navigator.clipboard.writeText('#{TekremIdeasWeb.Endpoint.url()}/ideas/#{@idea.slug}/public'); this.textContent='Copied!'"}
            class="text-xs font-medium text-blue-600 hover:text-blue-800 whitespace-nowrap"
          >
            Copy Link
          </button>
        </div>
      </div>
    </div>
    """
  end

  defp status_color("draft"), do: "bg-gray-100 text-gray-600"
  defp status_color("in_progress"), do: "bg-blue-100 text-blue-700"
  defp status_color("launched"), do: "bg-green-100 text-green-700"
  defp status_color("archived"), do: "bg-orange-100 text-orange-700"
  defp status_color(_), do: "bg-gray-100 text-gray-600"
end

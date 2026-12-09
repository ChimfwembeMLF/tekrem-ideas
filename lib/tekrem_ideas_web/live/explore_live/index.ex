defmodule TekremIdeasWeb.ExploreLive.Index do
  use TekremIdeasWeb, :live_view
  alias TekremIdeas.Accounts
  alias TekremIdeas.Ideas
  alias TekremIdeas.Votes


  @impl true
  def mount(_params, session, socket) do
    user_id = set_user_id(socket, session)

    {:ok,
     socket
     |> assign(:page_title, "Explore Ideas")
     |> assign(:user_id, user_id)
     |> assign(:search, "")
     |> assign(:category_filter, nil)
     |> assign(:sort, "top")
     |> assign(:page, 1)
     |> assign(:total_pages, 1)
     |> assign(:total_count, 0)
     |> load_ideas()}
  end

  defp set_user_id(socket, session) do
    if socket.assigns[:current_user] do
      socket.assigns.current_user.id
    else
      case session["user_token"] do
        nil -> nil
        token ->
          case Accounts.get_user_by_session_token(token) do
            nil -> nil
            user -> user.id
          end
      end
    end
  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    {:noreply, socket |> assign(:search, search) |> assign(:page, 1) |> load_ideas()}
  end

  def handle_event("filter_category", %{"category" => category}, socket) do
    category = if category == "", do: nil, else: category
    {:noreply, socket |> assign(:category_filter, category) |> assign(:page, 1) |> load_ideas()}
  end

  def handle_event("sort", %{"sort" => sort}, socket) do
    {:noreply, socket |> assign(:sort, sort) |> assign(:page, 1) |> load_ideas()}
  end

  def handle_event("prev_page", _, socket) do
    {:noreply, socket |> assign(:page, max(socket.assigns.page - 1, 1)) |> load_ideas()}
  end

  def handle_event("next_page", _, socket) do
    {:noreply, socket |> assign(:page, socket.assigns.page + 1) |> load_ideas()}
  end

  def handle_event("go_page", %{"page" => page}, socket) do
    {:noreply, socket |> assign(:page, String.to_integer(page)) |> load_ideas()}
  end

  def handle_event("toggle_vote", %{"id" => id}, socket) do
    case Votes.toggle_vote(socket.assigns.user_id, id ) do
     {:ok, :voted, _} -> {:noreply, load_ideas(socket)}
      {:error, _} -> {:noreply, socket}
    end
  end

  defp load_ideas(socket) do
    opts = [
      search: socket.assigns.search,
      category: socket.assigns.category_filter,
      sort: socket.assigns.sort,
      page: socket.assigns.page,
      user_id: socket.assigns.user_id
    ]

    result = Ideas.list_public_ideas(opts)

    socket
    |> assign(:ideas, result.ideas)
    |> assign(:total_pages, result.total_pages)
    |> assign(:total_count, result.total_count)
  end

  @categories ["Product", "Design", "Engineering", "Community"]

  defp category_tabs(assigns) do
    ~H"""
    <div class="flex items-center gap-1 px-6 border-b border-zinc-200 bg-white overflow-x-auto">
      <button
        phx-click="filter_category"
        phx-value-category=""
        class={[
          "text-sm px-3 py-2.5 rounded-lg whitespace-nowrap transition-colors",
          if(is_nil(@current), do: "font-medium text-zinc-900 bg-zinc-100", else: "text-zinc-500 hover:text-zinc-700 hover:bg-zinc-50")
        ]}
      >
        All
      </button>
      <%= for cat <- @categories do %>
        <button
          phx-click="filter_category"
          phx-value-category={cat}
          class={[
            "text-sm px-3 py-2.5 rounded-lg whitespace-nowrap transition-colors",
            if(@current == cat, do: "font-medium text-zinc-900 bg-zinc-100", else: "text-zinc-500 hover:text-zinc-700 hover:bg-zinc-50")
          ]}
        >
          <%= cat %>
        </button>
      <% end %>
    </div>
    """
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :categories, @categories)

    ~H"""
    <div class="min-h-screen bg-zinc-50">

      <%!-- Header --%>
      <div class="bg-white border-b border-zinc-200">
        <div class="max-w-3xl mx-auto px-6 pt-10 pb-0">
          <div class="flex items-start justify-between gap-4 mb-6">
            <div>
              <h1 class="text-xl font-semibold text-zinc-900">Explore ideas</h1>
              <p class="text-sm text-zinc-400 mt-1">
                Discover and upvote the best from the community
              </p>
            </div>
            <%= if @user_id do %>
              <.link
                href={~p"/ideas"}
                class="shrink-0 flex items-center gap-1.5 text-sm font-medium text-zinc-600 border border-zinc-200 hover:border-zinc-400 hover:text-zinc-900 px-3.5 py-1.5 rounded-lg transition-colors"
              >
                <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M9 18h6M10 22h4M12 2a7 7 0 0 1 7 7c0 2.38-1.19 4.47-3 5.74V17a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1v-2.26C6.19 13.47 5 11.38 5 9a7 7 0 0 1 7-7z"/>
                </svg>
                My ideas
              </.link>
            <% end %>
          </div>

          <%!-- Search --%>
          <div class="relative mb-5">
            <svg xmlns="http://www.w3.org/2000/svg" class="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-zinc-400 pointer-events-none" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M8 4a4 4 0 100 8 4 4 0 000-8zM2 8a6 6 0 1110.89 3.476l4.817 4.817a1 1 0 01-1.414 1.414l-4.816-4.816A6 6 0 012 8z" clip-rule="evenodd" />
            </svg>
            <form phx-change="search" phx-submit="search">
              <input
                type="text"
                name="search"
                value={@search}
                placeholder="Search ideas…"
                phx-debounce="300"
                class="w-full bg-zinc-50 border border-zinc-200 rounded-lg pl-9 pr-4 py-2.5 text-sm text-zinc-900 placeholder-zinc-400 focus:outline-none focus:ring-2 focus:ring-zinc-900 focus:bg-white transition-colors"
              />
            </form>
          </div>

          <%!-- Category tabs --%>
          <div class="flex items-center gap-1 overflow-x-auto -mx-6 px-6">
            <button
              phx-click="filter_category"
              phx-value-category=""
              class={[
                "text-sm px-3 py-2.5 rounded-t-lg whitespace-nowrap transition-colors border-b-2 -mb-px",
                if(is_nil(@category_filter),
                  do: "font-medium text-zinc-900 border-zinc-900",
                  else: "text-zinc-400 border-transparent hover:text-zinc-600")
              ]}
            >
              All
            </button>
            <%= for cat <- @categories do %>
              <button
                phx-click="filter_category"
                phx-value-category={cat}
                class={[
                  "text-sm px-3 py-2.5 rounded-t-lg whitespace-nowrap transition-colors border-b-2 -mb-px",
                  if(@category_filter == cat,
                    do: "font-medium text-zinc-900 border-zinc-900",
                    else: "text-zinc-400 border-transparent hover:text-zinc-600")
                ]}
              >
                <%= cat %>
              </button>
            <% end %>
          </div>
        </div>
      </div>

      <%!-- Content --%>
      <div class="max-w-3xl mx-auto px-6 py-6">

        <%= if Enum.empty?(@ideas) do %>
          <div class="text-center py-24">
            <div class="w-12 h-12 rounded-2xl bg-zinc-100 flex items-center justify-center mx-auto mb-4">
              <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-zinc-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75">
                <circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/>
              </svg>
            </div>
            <h3 class="text-sm font-semibold text-zinc-700">No ideas found</h3>
            <p class="text-sm text-zinc-400 mt-1">
              <%= if @search != "", do: "Try a different search term.", else: "Be the first to share an idea!" %>
            </p>
            <%= if is_nil(@user_id) do %>
              <.link
                href={~p"/users/register"}
                class="mt-4 inline-block text-sm font-medium bg-zinc-900 hover:bg-zinc-700 text-white px-4 py-2 rounded-lg transition-colors"
              >
                Get started
              </.link>
            <% end %>
          </div>

        <% else %>
          <%!-- Meta row --%>
          <div class="flex items-center justify-between mb-4">
            <p class="text-xs text-zinc-400">
              <%= @total_count %> <%= if @total_count == 1, do: "idea", else: "ideas" %>
              <%= if @search != "", do: "matching "#{@search}"" %>
            </p>
            <form phx-change="sort">
              <select
                name="sort"
                class="text-xs text-zinc-500 border border-zinc-200 rounded-lg px-2.5 py-1.5 bg-white focus:outline-none focus:ring-2 focus:ring-zinc-900 cursor-pointer"
              >
                <option value="top" selected={@sort == "top"}>Top voted</option>
                <option value="newest" selected={@sort == "newest"}>Newest first</option>
                <option value="updated" selected={@sort == "updated"}>Recently updated</option>
              </select>
            </form>
          </div>

          <%!-- Ideas list --%>
          <div class="flex flex-col gap-2.5">
            <%= for {idea, rank} <- Enum.with_index(@ideas, (@page - 1) * 6 + 1) do %>
              <div class="bg-white rounded-xl border border-zinc-200 hover:border-zinc-300 hover:shadow-sm transition-all p-4 flex gap-3 items-start group">

                <%!-- Rank --%>
                <span class="text-xs font-mono text-zinc-300 w-5 text-center shrink-0 pt-1">
                  <%= rank %>
                </span>

                <%!-- Body --%>
                <.link href={~p"/ideas/#{idea.slug}/public"} class="flex-1 min-w-0">
                  <div class="flex flex-wrap items-center gap-1.5 mb-1.5">
                    <span class="text-sm font-medium text-zinc-900"><%= idea.title %></span>
                    <%= if idea.category do %>
                      <span class="text-[11px] font-medium bg-zinc-100 text-zinc-500 px-2 py-0.5 rounded-full border border-zinc-200">
                        <%= idea.category %>
                      </span>
                    <% end %>
                    <%= for tag <- Enum.take(idea.tags || [], 3) do %>
                      <span class="text-[11px] bg-blue-50 text-blue-600 px-2 py-0.5 rounded-full">
                        <%= tag %>
                      </span>
                    <% end %>
                  </div>
                  <%= if idea.description do %>
                    <p class="text-xs text-zinc-400 line-clamp-2 leading-relaxed">
                      <%= idea.description %>
                    </p>
                  <% end %>
                </.link>

                <%!-- Vote button --%>
                <%= if @user_id do %>
                  <button
                    phx-click="toggle_vote"
                    phx-value-id={idea.id}
                    class={[
                      "flex flex-col items-center gap-1 border rounded-lg px-2.5 py-2 min-w-[44px] shrink-0 transition-all",
                      if(idea.user_voted,
                        do: "border-blue-300 bg-blue-50 text-blue-600",
                        else: "border-zinc-200 text-zinc-400 hover:border-blue-300 hover:bg-blue-50 hover:text-blue-500")
                    ]}
                  >
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-3.5 w-3.5" viewBox="0 0 20 20" fill="currentColor">
                      <path fill-rule="evenodd" d="M3.293 9.707a1 1 0 010-1.414l6-6a1 1 0 011.414 0l6 6a1 1 0 01-1.414 1.414L11 5.414V17a1 1 0 11-2 0V5.414L4.707 9.707a1 1 0 01-1.414 0z" clip-rule="evenodd" />
                    </svg>
                    <span class="text-xs font-semibold"><%= idea.vote_count %></span>
                  </button>
                <% else %>
                  <div class="flex flex-col items-center gap-1 border border-zinc-100 rounded-lg px-2.5 py-2 min-w-[44px] shrink-0 text-zinc-300">
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-3.5 w-3.5" viewBox="0 0 20 20" fill="currentColor">
                      <path fill-rule="evenodd" d="M3.293 9.707a1 1 0 010-1.414l6-6a1 1 0 011.414 0l6 6a1 1 0 01-1.414 1.414L11 5.414V17a1 1 0 11-2 0V5.414L4.707 9.707a1 1 0 01-1.414 0z" clip-rule="evenodd" />
                    </svg>
                    <span class="text-xs font-semibold"><%= idea.vote_count %></span>
                  </div>
                <% end %>

              </div>
            <% end %>
          </div>

          <%!-- Pagination --%>
          <%= if @total_pages > 1 do %>
            <div class="flex items-center justify-between mt-6 pt-5 border-t border-zinc-200">
              <button
                phx-click="prev_page"
                disabled={@page <= 1}
                class="flex items-center gap-1.5 text-sm font-medium px-3.5 py-2 rounded-lg border border-zinc-200 text-zinc-600 hover:border-zinc-400 hover:text-zinc-900 hover:bg-zinc-50 transition-all disabled:opacity-30 disabled:cursor-not-allowed disabled:hover:bg-transparent disabled:hover:border-zinc-200 disabled:hover:text-zinc-600"
              >
                <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M12.707 5.293a1 1 0 010 1.414L9.414 10l3.293 3.293a1 1 0 01-1.414 1.414l-4-4a1 1 0 010-1.414l4-4a1 1 0 011.414 0z" clip-rule="evenodd" />
                </svg>
                Previous
              </button>

              <%!-- Page number dots --%>
              <div class="flex items-center gap-1">
                <%= for p <- 1..@total_pages do %>
                  <button
                    phx-click="go_page"
                    phx-value-page={p}
                    class={[
                      "w-8 h-8 rounded-lg text-sm transition-colors",
                      if(p == @page,
                        do: "font-medium bg-zinc-900 text-white",
                        else: "text-zinc-500 hover:bg-zinc-100 hover:text-zinc-900")
                    ]}
                  >
                    <%= p %>
                  </button>
                <% end %>
              </div>

              <button
                phx-click="next_page"
                disabled={@page >= @total_pages}
                class="flex items-center gap-1.5 text-sm font-medium px-3.5 py-2 rounded-lg border border-zinc-200 text-zinc-600 hover:border-zinc-400 hover:text-zinc-900 hover:bg-zinc-50 transition-all disabled:opacity-30 disabled:cursor-not-allowed disabled:hover:bg-transparent disabled:hover:border-zinc-200 disabled:hover:text-zinc-600"
              >
                Next
                <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd" />
                </svg>
              </button>
            </div>
          <% end %>

        <% end %>
      </div>
    </div>
    """
  end
end

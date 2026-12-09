defmodule TekremIdeasWeb.IdeaLive.Index do
  use TekremIdeasWeb, :live_view

  alias TekremIdeas.Ideas
  alias TekremIdeas.Ideas.Idea

  @per_page 6

  @impl true
  def mount(_params, _session, socket) do
    user_id = socket.assigns.current_user.id
    categories = Ideas.list_user_categories(user_id)

    {:ok,
     socket
     |> assign(:page_title, "My Ideas")
     |> assign(:categories, categories)
     |> assign(:search, "")
     |> assign(:status_filter, nil)
     |> assign(:category_filter, nil)
     |> assign(:sort, :newest)
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> load_ideas()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params), do: socket

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Idea")
    |> assign(:idea, %Idea{})
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    idea = Ideas.get_user_idea!(socket.assigns.current_user.id, id)

    socket
    |> assign(:page_title, "Edit Idea")
    |> assign(:idea, idea)
  end

  @impl true
  def handle_info({TekremIdeasWeb.IdeaLive.FormComponent, {:saved, _idea}}, socket) do
    {:noreply,
     socket
     |> load_ideas()
     |> put_flash(:info, "Idea saved successfully!")
     |> push_patch(to: ~p"/ideas")}
  end

  @impl true
  def handle_event("filter", params, socket) do
    search = Map.get(params, "search", socket.assigns.search)

    status =
      case Map.get(params, "status", "") do
        "" -> nil
        s -> s
      end

    category =
      case Map.get(params, "category", "") do
        "" -> nil
        c -> c
      end

    sort =
      try do
        String.to_existing_atom(Map.get(params, "sort", "newest"))
      rescue
        ArgumentError -> :newest
      end

    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:status_filter, status)
     |> assign(:category_filter, category)
     |> assign(:sort, sort)
     |> assign(:page, 1)
     |> load_ideas()}
  end

  def handle_event("page", %{"dir" => dir}, socket) do
    current = socket.assigns.page
    total_pages = socket.assigns.total_pages

    new_page =
      case dir do
        "next" -> min(current + 1, total_pages)
        "prev" -> max(current - 1, 1)
        _ -> current
      end

    {:noreply,
     socket
     |> assign(:page, new_page)
     |> load_ideas()}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    idea = Ideas.get_user_idea!(socket.assigns.current_user.id, id)
    {:ok, _} = Ideas.delete_idea(idea)

    # If we deleted the last item on a non-first page, step back
    new_page = maybe_decrement_page(socket)

    {:noreply,
     socket
     |> assign(:page, new_page)
     |> put_flash(:info, "Idea deleted.")
     |> load_ideas()}
  end

  def handle_event("toggle_public", %{"id" => id}, socket) do
    idea = Ideas.get_user_idea!(socket.assigns.current_user.id, id)
    {:ok, _} = Ideas.update_idea(idea, %{is_public: !idea.is_public})

    {:noreply,
     socket
     |> put_flash(:info, if(idea.is_public, do: "Idea set to private.", else: "Idea is now public!"))
     |> load_ideas()}
  end

  defp load_ideas(socket) do
    user_id = socket.assigns.current_user.id
    per_page = socket.assigns.per_page
    page = socket.assigns.page

    opts = [
      search: socket.assigns.search,
      status: socket.assigns.status_filter,
      category: socket.assigns.category_filter,
      sort: socket.assigns.sort,
      page: page,
      per_page: per_page
    ]

    ideas = Ideas.list_ideas(user_id, opts)
    total = Ideas.count_ideas(user_id, opts)
    total_pages = max(ceil(total / per_page), 1)

    socket
    |> assign(:ideas, ideas)
    |> assign(:total_ideas, total)
    |> assign(:total_pages, total_pages)
  end

  defp maybe_decrement_page(socket) do
    %{page: page, ideas: ideas} = socket.assigns
    if length(ideas) == 1 and page > 1, do: page - 1, else: page
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-zinc-50 font-sans">

      <%!-- Top nav --%>
      <header class="bg-white border-b border-zinc-200 sticky top-0 z-10">
        <div class="max-w-6xl mx-auto px-6 h-14 flex items-center justify-between gap-4">

          <div class="flex items-center gap-3">
            <span class="text-lg font-semibold tracking-tight text-zinc-900">Ideas</span>
            <span class="hidden sm:inline-flex items-center rounded-full bg-zinc-100 px-2.5 py-0.5 text-xs font-medium text-zinc-500">
              <%= @total_ideas %> <%= if @total_ideas == 1, do: "idea", else: "ideas" %>
            </span>
          </div>

          <nav class="flex items-center gap-2">
            <.link
              navigate={~p"/explore"}
              class="hidden sm:inline-flex text-sm text-zinc-500 hover:text-zinc-900 px-3 py-1.5 rounded-lg hover:bg-zinc-100 transition-colors"
            >
              Explore
            </.link>
            <.link
              navigate={~p"/ideas/new"}
              class="inline-flex items-center gap-1.5 text-sm font-medium bg-zinc-900 text-white px-3.5 py-1.5 rounded-lg hover:bg-zinc-700 transition-colors"
            >
              <svg xmlns="http://www.w3.org/2000/svg" class="h-3.5 w-3.5" viewBox="0 0 20 20" fill="currentColor">
                <path fill-rule="evenodd" d="M10 3a1 1 0 011 1v5h5a1 1 0 110 2h-5v5a1 1 0 11-2 0v-5H4a1 1 0 110-2h5V4a1 1 0 011-1z" clip-rule="evenodd" />
              </svg>
              New idea
            </.link>
            <.link
              href={~p"/users/log_out"}
              method="delete"
              class="inline-flex text-sm text-zinc-500 hover:text-zinc-900 px-3 py-1.5 rounded-lg hover:bg-zinc-100 transition-colors"
            >
              Log out
            </.link>
          </nav>

        </div>
      </header>

      <main class="max-w-6xl mx-auto px-6 py-8">

        <%!-- Welcome --%>
        <div class="mb-8">
          <h1 class="text-2xl font-semibold tracking-tight text-zinc-900">
            Good to see you, <span class="text-zinc-400 font-normal"><%= @current_user.email %></span>
          </h1>
          <p class="mt-1 text-sm text-zinc-500">
            Your project ideas, all in one place.
            <.link patch={~p"/explore"} class="text-zinc-900 underline underline-offset-2 hover:text-zinc-600">
              Browse what others are building →
            </.link>
          </p>
        </div>

        <%!-- Filters --%>
        <form phx-change="filter" phx-submit="filter" class="mb-6 flex flex-wrap gap-2 items-center">

          <div class="relative flex-1 min-w-[180px] max-w-xs">
            <svg xmlns="http://www.w3.org/2000/svg" class="absolute left-3 top-1/2 -translate-y-1/2 h-3.5 w-3.5 text-zinc-400 pointer-events-none" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-4.35-4.35M17 11A6 6 0 1 1 5 11a6 6 0 0 1 12 0z" />
            </svg>
            <input
              type="text"
              name="search"
              value={@search}
              placeholder="Search…"
              phx-debounce="300"
              class="w-full pl-8 pr-3 py-2 text-sm bg-white border border-zinc-200 rounded-lg text-zinc-900 placeholder-zinc-400 focus:outline-none focus:ring-2 focus:ring-zinc-900/10 focus:border-zinc-400 transition-colors"
            />
          </div>

          <select
            name="status"
            class="text-sm bg-white border border-zinc-200 rounded-lg px-3 py-2 text-zinc-700 focus:outline-none focus:ring-2 focus:ring-zinc-900/10 focus:border-zinc-400 transition-colors cursor-pointer"
          >
            <option value="" selected={is_nil(@status_filter)}>All statuses</option>
            <%= for status <- Idea.statuses() do %>
              <option value={status} selected={@status_filter == status}>
                <%= status |> String.replace("_", " ") |> String.capitalize() %>
              </option>
            <% end %>
          </select>

          <%= if length(@categories) > 0 do %>
            <select
              name="category"
              class="text-sm bg-white border border-zinc-200 rounded-lg px-3 py-2 text-zinc-700 focus:outline-none focus:ring-2 focus:ring-zinc-900/10 focus:border-zinc-400 transition-colors cursor-pointer"
            >
              <option value="" selected={is_nil(@category_filter)}>All categories</option>
              <%= for cat <- @categories do %>
                <option value={cat} selected={@category_filter == cat}><%= cat %></option>
              <% end %>
            </select>
          <% end %>

          <select
            name="sort"
            class="text-sm bg-white border border-zinc-200 rounded-lg px-3 py-2 text-zinc-700 focus:outline-none focus:ring-2 focus:ring-zinc-900/10 focus:border-zinc-400 transition-colors cursor-pointer ml-auto"
          >
            <option value="newest"   selected={@sort == :newest}>Newest</option>
            <option value="oldest"   selected={@sort == :oldest}>Oldest</option>
            <option value="votes"    selected={@sort == :votes}>Most votes</option>
            <option value="priority" selected={@sort == :priority}>Priority</option>
          </select>

        </form>

        <%!-- Empty state --%>
        <%= if Enum.empty?(@ideas) do %>
          <div class="flex flex-col items-center justify-center py-24 text-center">
            <div class="w-14 h-14 rounded-2xl bg-zinc-100 flex items-center justify-center mb-5 text-2xl">💡</div>
            <h3 class="text-base font-semibold text-zinc-800">
              <%= if @search != "" or @status_filter || @category_filter,
                do: "No matching ideas",
                else: "No ideas yet" %>
            </h3>
            <p class="text-sm text-zinc-500 mt-1 mb-5 max-w-xs">
              <%= if @search != "" or @status_filter || @category_filter do %>
                Try adjusting your filters or search term.
              <% else %>
                Capture your first project idea and start building something great.
              <% end %>
            </p>
            <%= unless @search != "" or @status_filter || @category_filter do %>
              <.link
                patch={~p"/ideas/new"}
                class="inline-flex items-center gap-1.5 text-sm font-medium bg-zinc-900 text-white px-4 py-2 rounded-lg hover:bg-zinc-700 transition-colors"
              >
                Add your first idea
              </.link>
            <% end %>
          </div>

        <%!-- Ideas grid --%>
        <% else %>
          <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            <%= for idea <- @ideas do %>
              <article class="group bg-white border border-zinc-200 rounded-xl p-5 flex flex-col gap-4 hover:border-zinc-300 hover:shadow-sm transition-all">

                <div class="flex items-start justify-between gap-3">
                  <h2 class="text-sm font-semibold text-zinc-900 leading-snug"><%= idea.title %></h2>
                  <.status_badge status={idea.status} />
                </div>

                <%= if idea.description do %>
                  <p class="text-xs text-zinc-500 leading-relaxed line-clamp-2 -mt-1"><%= idea.description %></p>
                <% end %>

                <div class="flex flex-wrap gap-1.5">
                  <%= if idea.category do %>
                    <span class="inline-flex items-center rounded-full bg-blue-50 text-blue-700 text-[11px] font-medium px-2.5 py-0.5 ring-1 ring-inset ring-blue-100">
                      <%= idea.category %>
                    </span>
                  <% end %>
                  <%= for tag <- Enum.take(idea.tags || [], 3) do %>
                    <span class="inline-flex items-center rounded-full bg-zinc-100 text-zinc-600 text-[11px] px-2.5 py-0.5">
                      <%= tag %>
                    </span>
                  <% end %>
                </div>

                <div class="flex items-center justify-between text-[11px] text-zinc-400 pt-1 border-t border-zinc-100">
                  <span class="flex items-center gap-1">
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-3 w-3" viewBox="0 0 20 20" fill="currentColor">
                      <path fill-rule="evenodd" d="M14.707 12.707a1 1 0 01-1.414 0L10 9.414l-3.293 3.293a1 1 0 01-1.414-1.414l4-4a1 1 0 011.414 0l4 4a1 1 0 010 1.414z" clip-rule="evenodd"/>
                    </svg>
                    <%= idea.vote_count %> votes
                  </span>
                  <time class="tabular-nums"><%= Calendar.strftime(idea.inserted_at, "%b %d, %Y") %></time>
                </div>

                <div class="flex items-center gap-1.5 -mx-1">
                  <.link
                    patch={~p"/ideas/#{idea.id}/edit"}
                    class="flex-1 text-center text-xs font-medium text-zinc-600 py-1.5 rounded-lg hover:bg-zinc-100 transition-colors"
                  >
                    Edit
                  </.link>

                  <button
                    type="button"
                    phx-click="toggle_public"
                    phx-value-id={idea.id}
                    class={[
                      "flex-1 text-center text-xs font-medium py-1.5 rounded-lg transition-colors",
                      if(idea.is_public,
                        do: "text-emerald-700 hover:bg-emerald-50",
                        else: "text-zinc-500 hover:bg-zinc-100"
                      )
                    ]}
                  >
                    <%= if idea.is_public, do: "Public", else: "Private" %>
                  </button>

                  <%= if idea.is_public do %>
                    <.link
                      href={~p"/ideas/#{idea.slug}/public"}
                      target="_blank"
                      class="text-xs font-medium text-zinc-500 py-1.5 px-2.5 rounded-lg hover:bg-zinc-100 transition-colors"
                    >
                      Share ↗
                    </.link>
                  <% end %>

                  <button
                    type="button"
                    phx-click="delete"
                    phx-value-id={idea.id}
                    data-confirm="Delete this idea? This cannot be undone."
                    class="text-xs font-medium text-red-500 py-1.5 px-2.5 rounded-lg hover:bg-red-50 transition-colors"
                  >
                    Delete
                  </button>
                </div>

              </article>
            <% end %>
          </div>

          <%!-- Pagination --%>
          <%= if @total_pages > 1 do %>
            <div class="mt-8 flex items-center justify-between">

              <button
                type="button"
                phx-click="page"
                phx-value-dir="prev"
                disabled={@page == 1}
                class={[
                  "inline-flex items-center gap-1.5 text-sm font-medium px-4 py-2 rounded-lg border transition-colors",
                  if(@page == 1,
                    do: "border-zinc-100 text-zinc-300 cursor-not-allowed",
                    else: "border-zinc-200 text-zinc-600 hover:border-zinc-300 hover:bg-white"
                  )
                ]}
              >
                <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M12.707 5.293a1 1 0 010 1.414L9.414 10l3.293 3.293a1 1 0 01-1.414 1.414l-4-4a1 1 0 010-1.414l4-4a1 1 0 011.414 0z" clip-rule="evenodd" />
                </svg>
                Previous
              </button>

              <div class="flex items-center gap-1">
                <%= for p <- 1..@total_pages do %>
                  <button
                    type="button"
                    phx-click="page"
                    phx-value-dir={p}
                    class={[
                      "w-8 h-8 rounded-lg text-sm font-medium transition-colors",
                      if(p == @page,
                        do: "bg-zinc-900 text-white",
                        else: "text-zinc-500 hover:bg-zinc-100"
                      )
                    ]}
                  >
                    <%= p %>
                  </button>
                <% end %>
              </div>

              <button
                type="button"
                phx-click="page"
                phx-value-dir="next"
                disabled={@page == @total_pages}
                class={[
                  "inline-flex items-center gap-1.5 text-sm font-medium px-4 py-2 rounded-lg border transition-colors",
                  if(@page == @total_pages,
                    do: "border-zinc-100 text-zinc-300 cursor-not-allowed",
                    else: "border-zinc-200 text-zinc-600 hover:border-zinc-300 hover:bg-white"
                  )
                ]}
              >
                Next
                <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd" />
                </svg>
              </button>

            </div>

            <p class="mt-3 text-center text-xs text-zinc-400">
              Page <%= @page %> of <%= @total_pages %> · <%= @total_ideas %> <%= if @total_ideas == 1, do: "idea", else: "ideas" %>
            </p>
          <% end %>

        <% end %>

      </main>

      <%!-- New / Edit modal --%>
      <%= if @live_action in [:new, :edit] do %>
        <.live_component
          module={TekremIdeasWeb.IdeaLive.FormComponent}
          id={if @live_action == :new, do: :new, else: @idea.id}
          title={@page_title}
          action={@live_action}
          idea={@idea}
          current_user={@current_user}
          patch={~p"/ideas"}
        />
      <% end %>

    </div>
    """
  end

  defp status_badge(assigns) do
    {bg, text} =
      case assigns.status do
        "draft"       -> {"bg-zinc-100",   "text-zinc-500"}
        "in_progress" -> {"bg-blue-50",    "text-blue-700"}
        "launched"    -> {"bg-emerald-50", "text-emerald-700"}
        "archived"    -> {"bg-amber-50",   "text-amber-700"}
        _             -> {"bg-zinc-100",   "text-zinc-500"}
      end

    assigns = assign(assigns, bg: bg, text: text)

    ~H"""
    <span class={"inline-flex items-center rounded-full text-[10px] font-semibold tracking-wide uppercase px-2.5 py-0.5 whitespace-nowrap #{@bg} #{@text}"}>
      <%= @status |> String.replace("_", " ") %>
    </span>
    """
  end
end

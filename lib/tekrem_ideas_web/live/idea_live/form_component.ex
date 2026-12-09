defmodule TekremIdeasWeb.IdeaLive.FormComponent do
  use TekremIdeasWeb, :live_component

  alias TekremIdeas.Ideas

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id="idea-modal-backdrop"
      class="fixed inset-0 z-40 bg-zinc-950/40 backdrop-blur-sm"
      aria-hidden="true"
    >

    <div
      id="idea-modal"
      class="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none"
      role="dialog"
      aria-modal="true"
      aria-labelledby="idea-modal-title"
    >
      <div class="relative w-full max-w-4xl bg-white rounded-2xl shadow-xl pointer-events-auto flex flex-col max-h-[90vh]">

        <div class="flex items-start justify-between gap-4 px-6 pt-6 pb-5 border-b border-zinc-100 shrink-0">
          <div>
            <h2 id="idea-modal-title" class="text-base font-semibold text-zinc-900">
              <%= @title %>
            </h2>
            <p class="text-xs text-zinc-400 mt-0.5">
              <%= if @action == :new,
                do: "Fill in the details below to log your idea.",
                else: "Update the details for this idea." %>
            </p>
          </div>
          <.link
            patch={~p"/ideas"}
            class="text-zinc-400 hover:text-zinc-600 p-1.5 rounded-lg hover:bg-zinc-100 transition-colors shrink-0 mt-0.5"
            aria-label="Close"
          >
            <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd" />
            </svg>
          </.link>
        </div>

        <div class="overflow-y-auto px-6 py-5 flex flex-col gap-4">

          <.simple_form
            for={@form}
            id="idea-form"
            phx-target={@myself}
            phx-change="validate"
            phx-submit="save"
          >
            <div class="flex flex-col gap-1">
              <.input
                field={@form[:title]}
                type="text"
                label="Title"
                placeholder="What's your idea?"
              />
              <%= if @slug_preview do %>
                <p class="text-[11px] text-zinc-400 -mt-1">
                  Slug: <span class="font-mono text-zinc-600">/<%= @slug_preview %></span>
                </p>
              <% end %>
            </div>

            <.input
              field={@form[:description]}
              type="textarea"
              label="Description"
              placeholder="Describe your idea — problem it solves, target users, key features…"
              rows="4"
            />

            <div class="grid grid-cols-2 gap-3">
              <.input
                field={@form[:status]}
                type="select"
                label="Status"
                options={[
                  {"Draft", "draft"},
                  {"In Progress", "in_progress"},
                  {"Launched", "launched"},
                  {"Archived", "archived"}
                ]}
              />
              <.input
                field={@form[:priority]}
                type="number"
                label="Priority"
                min="0"
                placeholder="1 = highest"
              />
            </div>

            <.input
              field={@form[:category]}
              type="text"
              label="Category"
              placeholder="e.g. SaaS, Mobile App, Open Source"
            />

            <.input
              field={@form[:tags]}
              type="text"
              label="Tags"
              placeholder="fintech, b2b, api"
              value={Enum.join(@form[:tags].value || [], ", ")}
              name="idea[tags_string]"
            />

            <div class="flex items-center justify-between rounded-xl border border-zinc-200 bg-zinc-50 px-4 py-3">
              <div>
                <p class="text-sm font-medium text-zinc-800">Make public</p>
                <p class="text-xs text-zinc-400 mt-0.5">Anyone with the link can view and vote.</p>
              </div>
              <.input field={@form[:is_public]} type="checkbox" label="" />
            </div>

              <div class="flex items-center justify-end gap-2 pt-5 border-t border-zinc-100">
                <.link
                  patch={~p"/ideas"}
                  class="text-sm font-medium text-zinc-500 hover:text-zinc-900 px-4 py-2 rounded-lg hover:bg-zinc-100 transition-colors"
                >
                  Cancel
                </.link>
                <button
                  type="submit"
                  phx-disable-with="Saving…"
                  class="text-sm font-medium bg-zinc-900 hover:bg-zinc-700 text-white px-4 py-2 rounded-lg transition-colors"
                >
                  <%= if @action == :new, do: "Save idea", else: "Update idea" %>
                </button>
              </div>

          </.simple_form>
        </div>

      </div>
    </div>
    </div>
    """
  end

  @impl true
  def update(%{idea: idea} = assigns, socket) do
    changeset = Ideas.change_idea(idea)

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:slug_preview, nil)
     |> assign_form(changeset)}
  end

  @impl true
  def handle_event("validate", %{"idea" => idea_params}, socket) do
    idea_params = parse_tags(idea_params)

    changeset =
      socket.assigns.idea
      |> Ideas.change_idea(idea_params)
      |> Map.put(:action, :validate)

    slug_preview =
      case Ecto.Changeset.get_change(changeset, :slug) do
        nil -> nil
        slug -> slug
      end

    {:noreply,
     socket
     |> assign(:slug_preview, slug_preview)
     |> assign_form(changeset)}
  end

  def handle_event("save", %{"idea" => idea_params}, socket) do
    idea_params = parse_tags(idea_params)
    save_idea(socket, socket.assigns.action, idea_params)
  end

  defp save_idea(socket, :new, idea_params) do
    case Ideas.create_idea(socket.assigns.current_user.id, idea_params) do
      {:ok, idea} ->
        {:noreply,
         socket
           |> put_flash(:info, "Idea created successfully.")
           |> push_navigate(to: ~p"/ideas")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp save_idea(socket, :edit, idea_params) do
    case Ideas.update_idea(socket.assigns.idea, idea_params) do
      {:ok, idea} ->
         {:noreply,
         socket
           |> put_flash(:info, "Idea updated successfully")
           |> push_navigate(to: ~p"/ideas")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  defp notify_parent(msg), do: send(self(), {__MODULE__, msg})

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    assign(socket, :form, to_form(changeset))
  end

  defp parse_tags(%{"tags_string" => tags_str} = params) do
    tags =
      tags_str
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    params
    |> Map.put("tags", tags)
    |> Map.delete("tags_string")
  end

  defp parse_tags(params), do: params
end

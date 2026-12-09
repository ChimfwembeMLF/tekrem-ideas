defmodule TekremIdeasWeb.CoreComponents do
  @moduledoc """
  Provides core UI components.

  The components in this module use Tailwind CSS, a utility-first CSS framework.
  See the [Tailwind CSS documentation](https://tailwindcss.com) to learn how to
  customize the generated components in this module.

  Icons are provided by [heroicons](https://heroicons.com), using the
  [heroicons_elixir](https://github.com/mveytsman/heroicons_elixir) project.
  """
  use Phoenix.Component

  alias Phoenix.LiveView.JS
  import TekremIdeasWeb.Gettext

  @doc """
  Renders a modal.

  ## Examples

      <.modal id="confirm-modal">
        Are you sure?
        <:confirm>OK</:confirm>
        <:cancel>Cancel</:cancel>
      </.modal>

  JS commands may be passed to the `:on_cancel` and `on_confirm` attributes
  for the caller to react to each button press, for example:

      <.modal id="confirm" on_confirm={JS.push("delete")} on_cancel={JS.navigate(~p"/posts")}>
        Are you sure you?
        <:confirm>OK</:confirm>
        <:cancel>Cancel</:cancel>
      </.modal>
  """

  attr :id, :string, required: true
  attr :show, :boolean, default: false
  attr :on_cancel, JS, default: %JS{}
  attr :on_confirm, JS, default: %JS{}
  slot :inner_block, required: true
  slot :title
  slot :subtitle
  slot :confirm
  slot :cancel

  def modal(assigns) do
    ~H"""
    <div id={@id} phx-mounted={@show && show_modal(@id)} phx-remove={hide_modal(@id)} class="relative z-50 hidden">
      <div id={"#{@id}-bg"} class="fixed inset-0 bg-black bg-opacity-50 transition-opacity" aria-hidden="true" />
      <div
        class="fixed inset-0 overflow-y-auto"
        aria-labelledby={"#{@id}-title"}
        aria-describedby={"#{@id}-description"}
        role="dialog"
        aria-modal="true"
        tabindex="0"
      >
        <div class="flex min-h-full items-center justify-center p-4 text-center sm:p-0">
          <.focus_wrap
            id={"#{@id}-container"}
            phx-mounted={@show && show_modal(@id)}
            phx-window-keydown={hide_modal(@on_cancel, @id)}
            phx-key="escape"
            phx-click-away={hide_modal(@on_cancel, @id)}
            class="hidden relative transform overflow-hidden rounded-lg bg-white text-left shadow-xl transition-all sm:my-8 sm:w-full sm:max-w-4xl w-full"
          >
            <div class="bg-white px-6 py-8 sm:p-10">
              <div class="absolute top-0 right-0 pt-6 pr-6">
                <button
                  phx-click={hide_modal(@on_cancel, @id)}
                  type="button"
                  class="rounded-md bg-white text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-[#e55d0a] focus:ring-offset-2"
                  aria-label={gettext("close")}
                >
                  <span class="sr-only">Close</span>
                  <svg
                    class="h-8 w-8"
                    fill="none"
                    viewBox="0 0 24 24"
                    stroke-width="1.5"
                    stroke="currentColor"
                    aria-hidden="true"
                  >
                    <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>

              <div id={"#{@id}-content"} class="mt-4">
                <header :if={@title != []}>
                  <h2 id={"#{@id}-title"} class="text-3xl font-bold leading-9 text-gray-900 mb-4">
                    <%= render_slot(@title) %>
                  </h2>

                  <p :if={@subtitle != []} id={"#{@id}-description"} class="text-xl text-gray-500 mb-6">
                    <%= render_slot(@subtitle) %>
                  </p>
                </header>

                <div class="mt-6 text-lg">
                  <%= render_slot(@inner_block) %>
                </div>
              </div>
            </div>

            <div :if={@confirm != [] or @cancel != []} class="bg-gray-50 px-6 py-4 sm:flex sm:flex-row-reverse sm:px-10">
              <button
                :for={confirm <- @confirm}
                id={"#{@id}-confirm"}
                phx-click={@on_confirm}
                phx-disable-with
                type="button"
                class="inline-flex w-full justify-center rounded-md bg-[#222e49] px-6 py-3 text-lg font-semibold text-white shadow-sm hover:bg-[#e55d0a] sm:ml-4 sm:w-auto"
              >
                <%= render_slot(confirm) %>
              </button>

              <button
                :for={cancel <- @cancel}
                phx-click={hide_modal(@on_cancel, @id)}
                type="button"
                class="mt-3 inline-flex w-full justify-center rounded-md bg-white px-6 py-3 text-lg font-semibold text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 hover:bg-gray-50 sm:mt-0 sm:w-auto"
              >
                <%= render_slot(cancel) %>
              </button>
            </div>
          </.focus_wrap>
        </div>
      </div>
    </div>
    """
  end

  @doc """
    Modal for prompts
  """

  attr :id, :string, required: true
  attr :show, :boolean, default: false
  attr :on_cancel, JS, default: %JS{}
  attr :on_confirm, JS, default: %JS{}
  slot :inner_block, required: true
  slot :title
  slot :subtitle
  slot :confirm
  slot :cancel

  def alert_modal(assigns) do
    ~H"""
    <div id={@id} phx-mounted={@show && show_modal(@id)} phx-remove={hide_modal(@id)} class="relative z-50 hidden">
      <div id={"#{@id}-bg"} class="fixed inset-0 bg-black bg-opacity-50 transition-opacity" aria-hidden="true" />
      <div
        class="fixed inset-0 overflow-y-auto"
        aria-labelledby={"#{@id}-title"}
        aria-describedby={"#{@id}-description"}
        role="dialog"
        aria-modal="true"
        tabindex="0"
      >
        <div class="flex min-h-full items-center justify-center p-4 text-center">
          <.focus_wrap
            id={"#{@id}-container"}
            phx-mounted={@show && show_modal(@id)}
            phx-window-keydown={hide_modal(@on_cancel, @id)}
            phx-key="escape"
            phx-click-away={hide_modal(@on_cancel, @id)}
            class="hidden relative transform overflow-hidden rounded-lg bg-white text-left shadow-xl transition-all sm:my-8 sm:w-full sm:max-w-lg w-full"
          >
            <div class="bg-white px-4 py-6 sm:p-6">
              <div class="absolute top-0 right-0 pt-4 pr-4">
                <button
                  phx-click={hide_modal(@on_cancel, @id)}
                  type="button"
                  class="rounded-md bg-white text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-[#e55d0a] focus:ring-offset-2"
                  aria-label={gettext("close")}
                >
                  <span class="sr-only">Close</span>
                  <svg
                    class="h-6 w-6"
                    fill="none"
                    viewBox="0 0 24 24"
                    stroke-width="1.5"
                    stroke="currentColor"
                    aria-hidden="true"
                  >
                    <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>

              <div id={"#{@id}-content"} class="mt-2">
                <header :if={@title != []}>
                  <h2 id={"#{@id}-title"} class="text-xl font-semibold leading-6 text-gray-900 mb-2">
                    <%= render_slot(@title) %>
                  </h2>

                  <p :if={@subtitle != []} id={"#{@id}-description"} class="text-base text-gray-500 mb-4">
                    <%= render_slot(@subtitle) %>
                  </p>
                </header>

                <div class="mt-4 text-base">
                  <%= render_slot(@inner_block) %>
                </div>
              </div>
            </div>

            <div :if={@confirm != [] or @cancel != []} class="bg-gray-50 px-4 py-3 sm:flex sm:flex-row-reverse sm:px-6">
              <button
                :for={confirm <- @confirm}
                id={"#{@id}-confirm"}
                phx-click={@on_confirm}
                phx-disable-with
                type="button"
                class="inline-flex w-full justify-center rounded-md bg-[#222e49] px-4 py-2 text-sm font-semibold text-white shadow-sm hover:bg-[#e55d0a] sm:ml-3 sm:w-auto"
              >
                <%= render_slot(confirm) %>
              </button>

              <button
                :for={cancel <- @cancel}
                phx-click={hide_modal(@on_cancel, @id)}
                type="button"
                class="mt-3 inline-flex w-full justify-center rounded-md bg-white px-4 py-2 text-sm font-semibold text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 hover:bg-gray-50 sm:mt-0 sm:w-auto"
              >
                <%= render_slot(cancel) %>
              </button>
            </div>
          </.focus_wrap>
        </div>
      </div>
    </div>
    """
  end

  @doc """
  Renders flash notices at the top middle of the screen.
  ## Examples
  <.flash kind={:info} flash={@flash} />
  <.flash kind={:info} phx-mounted={show("#flash")}>Welcome Back!</.flash>
  """
  attr :id, :string, default: "flash", doc: "the optional id of flash container"
  attr :flash, :map, default: %{}, doc: "the map of flash messages to display"
  attr :title, :string, default: nil
  attr :kind, :atom, values: [:info, :error], doc: "used for styling and flash lookup"
  attr :autoshow, :boolean, default: true, doc: "whether to auto show the flash on mount"
  attr :close, :boolean, default: true, doc: "whether the flash can be closed"
  attr :rest, :global, doc: "the arbitrary HTML attributes to add to the flash container"
  slot :inner_block, doc: "the optional inner block that renders the flash message"

  def flash(assigns) do
    ~H"""
    <div
      :if={msg = render_slot(@inner_block) || Phoenix.Flash.get(@flash, @kind)}
      id={@id}
      phx-mounted={@autoshow && show("##{@id}") |> JS.hide(to: "##{@id}", transition: "fade-out", time: 15000)}
      phx-click={JS.push("lv:clear-flash", value: %{key: @kind}) |> hide("##{@id}")}

      data-timeout="15000"
      role="alert"
      style="z-index: 10000; position: fixed;"
      class={[
        "fixed hidden top-2 left-1/2 transform -translate-x-1/2 w-80 sm:w-96 rounded-lg p-3 shadow-lg shadow-zinc-900/20 ring-1",
        @kind == :info && "bg-[#222e49] text-white ring-[#222e49] fill-white",
        @kind == :error && "bg-rose-50 p-3 text-rose-900 shadow-md ring-rose-500 fill-rose-900"
      ]}
      {@rest}
    >
      <p :if={@title} class="flex items-center gap-1.5 text-[0.8125rem] font-semibold leading-6">
        <Heroicons.information_circle :if={@kind == :info} mini class="h-4 w-4" />
        <Heroicons.exclamation_circle :if={@kind == :error} mini class="h-4 w-4" /> <%= @title %>
      </p>
      <p class="mt-2 text-[0.8125rem] leading-5"><%= msg %></p>
      <button :if={@close} type="button" class="group absolute top-2 right-1 p-2" aria-label={gettext("close")}>
        <Heroicons.x_mark solid class="h-5 w-5 stroke-current opacity-40 group-hover:opacity-70" />
      </button>
    </div>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  def flash_group(assigns) do
    ~H"""
    <.flash kind={:info} title="Success!" flash={@flash} />
    <.flash kind={:error} title="Error!" flash={@flash} />
    <.flash
      id="disconnected"
      kind={:error}
      title="We can't find the internet"
      close={false}
      autoshow={false}
      phx-disconnected={show("#disconnected")}
      phx-connected={hide("#disconnected")}
    >
      Attempting to reconnect <Heroicons.arrow_path class="ml-1 w-3 h-3 inline animate-spin" />
    </.flash>
    """
  end

  @doc """
    documents modal
  """

  attr :id, :string, required: true
  attr :show, :boolean, default: false
  attr :on_cancel, JS, default: %JS{}
  attr :on_confirm, JS, default: %JS{}
  slot :inner_block, required: true
  slot :title
  slot :subtitle
  slot :confirm
  slot :cancel

  def documents_modal(assigns) do
    ~H"""
    <div id={@id} phx-mounted={@show && show_modal(@id)} phx-remove={hide_modal(@id)} class="relative z-50 hidden">
      <div id={"#{@id}-bg"} class="fixed inset-0 bg-black bg-opacity-50 transition-opacity" aria-hidden="true" />
      <div
        class="fixed inset-0 overflow-y-auto"
        aria-labelledby={"#{@id}-title"}
        aria-describedby={"#{@id}-description"}
        role="dialog"
        aria-modal="true"
        tabindex="0"
      >
        <div class="flex min-h-full items-center justify-center p-4 text-center sm:p-0">
          <.focus_wrap
            id={"#{@id}-container"}
            phx-mounted={@show && show_modal(@id)}
            phx-window-keydown={hide_modal(@on_cancel, @id)}
            phx-key="escape"
            phx-click-away={hide_modal(@on_cancel, @id)}
            class="hidden relative transform overflow-hidden rounded-lg bg-white text-left shadow-xl transition-all sm:my-8 sm:max-w-7xl"
          >
            <div class="bg-white px-6 py-8 sm:p-10">
              <div class="absolute top-0 right-0 pt-6 pr-6">
                <button
                  phx-click={hide_modal(@on_cancel, @id)}
                  type="button"
                  class="rounded-md bg-white text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-[#e55d0a] focus:ring-offset-2"
                  aria-label={gettext("close")}
                >
                  <span class="sr-only">Close</span>
                  <svg
                    class="h-8 w-8"
                    fill="none"
                    viewBox="0 0 24 24"
                    stroke-width="1.5"
                    stroke="currentColor"
                    aria-hidden="true"
                  >
                    <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>

              <div id={"#{@id}-content"} class="mt-4">
                <header :if={@title != []}>
                  <h2 id={"#{@id}-title"} class="text-3xl font-bold leading-9 text-gray-900 mb-4">
                    <%= render_slot(@title) %>
                  </h2>

                  <p :if={@subtitle != []} id={"#{@id}-description"} class="text-xl text-gray-500 mb-6">
                    <%= render_slot(@subtitle) %>
                  </p>
                </header>

                <div class="mt-6 text-lg">
                  <%= render_slot(@inner_block) %>
                </div>
              </div>
            </div>

            <div :if={@confirm != [] or @cancel != []} class="bg-gray-50 px-6 py-4 sm:flex sm:flex-row-reverse sm:px-10">
              <button
                :for={confirm <- @confirm}
                id={"#{@id}-confirm"}
                phx-click={@on_confirm}
                phx-disable-with
                type="button"
                class="inline-flex w-full justify-center rounded-md bg-[#222e49] px-6 py-3 text-lg font-semibold text-white shadow-sm hover:bg-[#e55d0a] sm:ml-4 sm:w-auto"
              >
                <%= render_slot(confirm) %>
              </button>

              <button
                :for={cancel <- @cancel}
                phx-click={hide_modal(@on_cancel, @id)}
                type="button"
                class="mt-3 inline-flex w-full justify-center rounded-md bg-white px-6 py-3 text-lg font-semibold text-gray-900 shadow-sm ring-1 ring-inset ring-gray-300 hover:bg-gray-50 sm:mt-0 sm:w-auto"
              >
                <%= render_slot(cancel) %>
              </button>
            </div>
          </.focus_wrap>
        </div>
      </div>
    </div>
    """
  end

  @doc """
  Renders a simple form.

  ## Examples

      <.simple_form for={@form} phx-change="validate" phx-submit="save">
        <.input field={@form[:email]} label="Email"/>
        <.input field={@form[:username]} label="Username" />
        <:actions>
          <.button>Save</.button>
        </:actions>
      </.simple_form>
  """
  attr :for, :any, required: true, doc: "the datastructure for the form"
  attr :as, :any, default: nil, doc: "the server side parameter to collect all input under"

  attr :rest, :global,
    include: ~w(autocomplete name rel action enctype method novalidate target),
    doc: "the arbitrary HTML attributes to apply to the form tag"

  slot :inner_block, required: true
  slot :actions, doc: "the slot for form actions, such as a submit button"

  def simple_form(assigns) do
    ~H"""
    <.form :let={f} for={@for} as={@as} {@rest}>
      <div class="space-y-8 bg-white mt-10">
        <%= render_slot(@inner_block, f) %>
        <div :for={action <- @actions} class="mt-2 flex items-center justify-between gap-6">
          <%= render_slot(action, f) %>
        </div>
      </div>
    </.form>
    """
  end

  @doc """
  Renders a button.

  ## Examples

      <.button>Send!</.button>
      <.button phx-click="go" class="ml-2">Send!</.button>
  """
  attr :type, :string, default: nil
  attr :class, :string, default: nil
  attr :rest, :global, include: ~w(disabled form name value)

  slot :inner_block, required: true

  def button(assigns) do
    ~H"""
    <button
      type={@type}
      class={[
        "phx-submit-loading:opacity-75 rounded-lg bg-[#222e49] hover:bg-[#e55d0a] py-2 px-3",
        "text-sm font-semibold leading-6 text-white active:text-white/80",
        @class
      ]}
      {@rest}
    >
      <%= render_slot(@inner_block) %>
    </button>
    """
  end

  @doc """
  Renders an input with label and error messages.

  A `%Phoenix.HTML.Form{}` and field name may be passed to the input
  to build input names and error messages, or all the attributes and
  errors may be passed explicitly.

  ## Examples

      <.input field={@form[:email]} type="email" />
      <.input name="my-input" errors={["oh no!"]} />
  """
  attr :id, :any, default: nil
  attr :name, :any
  attr :label, :string, default: nil
  attr :value, :any

  attr :type, :string,
    default: "text",
    values: ~w(checkbox color date datetime-local email file hidden month number password
               range radio search select tel text textarea time url week)

  attr :field, Phoenix.HTML.FormField, doc: "a form field struct retrieved from the form, for example: @form[:email]"

  attr :errors, :list, default: []
  attr :checked, :boolean, doc: "the checked flag for checkbox inputs"
  attr :prompt, :string, default: nil, doc: "the prompt for select inputs"
  attr :options, :list, doc: "the options to pass to Phoenix.HTML.Form.options_for_select/2"
  attr :multiple, :boolean, default: false, doc: "the multiple flag for select inputs"
  attr :rest, :global, include: ~w(autocomplete cols disabled form max maxlength min minlength
                                   pattern placeholder readonly required rows size step)
  slot :inner_block

  def input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns
    |> assign(field: nil, id: assigns.id || field.id)
    |> assign(:errors, Enum.map(field.errors, &translate_error(&1)))
    |> assign_new(:name, fn -> if assigns.multiple, do: field.name <> "[]", else: field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> input()
  end

  def input(%{type: "checkbox", value: value} = assigns) do
    assigns = assign_new(assigns, :checked, fn -> Phoenix.HTML.Form.normalize_value("checkbox", value) end)

    ~H"""
    <div phx-feedback-for={@name}>
      <label class="flex items-center gap-4 text-sm leading-6 text-zinc-600">
        <input type="hidden" name={@name} value="false" />
        <input
          type="checkbox"
          id={@id || @name}
          name={@name}
          value="true"
          checked={@checked}
          class="rounded border-zinc-300 text-[#222e49] focus:ring-[#222e49]"
          {@rest}
        /> <%= @label %>
      </label>
       <%!-- <.error :for={msg <- @errors}><%= msg %></.error> --%>
    </div>
    """
  end

  def input(%{type: "select"} = assigns) do
    ~H"""
    <div phx-feedback-for={@name}>
      <.label for={@id}><%= @label %></.label>

      <select
        id={@id}
        name={@name}
        class="mt-1 block w-full py-2 px-3 border border-gray-300 bg-white rounded-md shadow-sm focus:outline-none focus:ring-[#222e49] focus:border-[#222e49] sm:text-sm"
        multiple={@multiple}
        {@rest}
      >
        <option :if={@prompt} value=""><%= @prompt %></option>
         <%= Phoenix.HTML.Form.options_for_select(@options, @value) %>
      </select>
       <%!-- <.error :for={msg <- @errors}><%= msg %></.error> --%>
    </div>
    """
  end

  def input(%{type: "textarea"} = assigns) do
    ~H"""
    <div phx-feedback-for={@name}>
      <.label for={@id}><%= @label %></.label>
       <textarea
        id={@id || @name}
        name={@name}
        class={[
          "mt-2 block min-h-[6rem] w-full rounded-lg border-zinc-300 py-[7px] px-[11px]",
          "text-zinc-900 focus:border-[#222e49] focus:outline-none focus:ring-4 focus:ring-[#222e49]/5 sm:text-sm sm:leading-6",
          "phx-no-feedback:border-zinc-300 phx-no-feedback:focus:border-[#222e49] phx-no-feedback:focus:ring-[#222e49]/5",
          "border-zinc-300 focus:border-[#222e49] focus:ring-[#222e49]/5",
          @errors != [] && "border-rose-400 focus:border-rose-400 focus:ring-rose-400/10"
        ]}
        {@rest}
      ><%= Phoenix.HTML.Form.normalize_value("textarea", @value) %></textarea>
      <%!-- <.error :for={msg <- @errors}><%= msg %></.error> --%>
    </div>
    """
  end

  def input(assigns) do
    ~H"""
    <div phx-feedback-for={@name}>
      <.label for={@id}><%= @label %></.label>

      <input
        type={@type}
        name={@name}
        id={@id || @name}
        value={Phoenix.HTML.Form.normalize_value(@type, @value)}
        class={[
          "mt-2 block w-full rounded-lg border-zinc-300 py-[7px] px-[11px]",
          "text-zinc-900 focus:outline-none focus:ring-4 sm:text-sm sm:leading-6",
          "phx-no-feedback:border-zinc-300 phx-no-feedback:focus:border-[#222e49] phx-no-feedback:focus:ring-[#222e49]/5",
          "border-zinc-300 focus:border-[#222e49] focus:ring-[#222e49]/5",
          @errors != [] && "border-rose-400 focus:border-rose-400 focus:ring-rose-400/10"
        ]}
        {@rest}
      /> <%!-- <.error :for={msg <- @errors}><%= msg %></.error> --%>
    </div>
    """
  end

  @doc """
  Renders a label.
  """
  attr :for, :string, default: nil
  slot :inner_block, required: true

  def label(assigns) do
    ~H"""
    <label for={@for} class="block text-sm font-semibold leading-6 text-zinc-800">
      <%= render_slot(@inner_block) %>
    </label>
    """
  end

  @doc """
  Generates a generic error message.
  """
  slot :inner_block, required: true

  def error(assigns) do
    ~H"""
    <p class="phx-no-feedback:hidden mt-3 flex gap-3 text-sm leading-6 text-rose-600">
      <Heroicons.exclamation_circle mini class="mt-0.5 h-5 w-5 flex-none fill-rose-500" /> <%= render_slot(@inner_block) %>
    </p>
    """
  end

  def error_tag(assigns) do
    assigns = assign(assigns, :errors, Keyword.get_values(assigns.form.errors, assigns.field))

    ~H"""
    <%= if @errors != [] do %>
      <div class="mt-3 text-sm leading-6 text-rose-600">
        <%= for error <- @errors do %>
          <p><%= translate_error(error) %></p>
        <% end %>
      </div>
    <% end %>
    """
  end

  @doc """
  Renders a header with title.
  """
  attr :class, :string, default: nil

  slot :inner_block, required: true
  slot :subtitle
  slot :actions

  def header(assigns) do
    ~H"""
    <header class={[@actions != [] && "flex items-center justify-between gap-6", @class]}>
      <div>
        <h1 class="text-lg font-semibold leading-8 text-zinc-800">
          <%= render_slot(@inner_block) %>
        </h1>

        <p :if={@subtitle != []} class="mt-2 text-sm leading-6 text-zinc-600">
          <%= render_slot(@subtitle) %>
        </p>
      </div>

      <div class="flex-none"><%= render_slot(@actions) %></div>
    </header>
    """
  end

  @doc ~S"""
  Renders a table with generic styling.

  ## Examples

      <.table id="users" rows={@users}>
        <:col :let={user} label="id"><%= user.id %></:col>
        <:col :let={user} label="username"><%= user.username %></:col>
      </.table>
  """
  attr :id, :string, required: true
  # attr :filter_params, :map, default: @query_params
  attr :pagination, :map
  attr :selected_column, :string, default: "inserted_at"
  # attr :list_of_operators, :list, default: @operators
  attr :operator, :string, default: ""
  attr :query_fields_list, :list, default: []
  attr :rows, :list, required: true
  attr :row_id, :any, default: nil, doc: "the function for generating the row id"
  attr :row_click, :any, default: nil, doc: "the function for handling phx-click on each row"
  attr :filter_url, :string, default: "#"
  attr :export_url, :string, default: "#"
  attr :show_filter, :boolean, default: false
  attr :show_export, :boolean, default: false

  attr :row_item, :any,
    default: &Function.identity/1,
    doc: "the function for mapping each row before calling the :col and :action slots"

  slot :col, required: true do
    attr :label, :string
    attr :filter_item, :string
  end

  slot :action, doc: "the slot for showing user actions in the last table column"

  def table(assigns) do
    assigns =
      with %{rows: %Phoenix.LiveView.LiveStream{}} <- assigns do
        assign(assigns, row_id: assigns.row_id || fn {id, _item} -> id end)
      end

    ~H"""
    <div class="px-2 sm:px-0">
      <div class="p-2">
      <div class="overflow-x-auto overflow-y-hidden sm:rounded-lg">
         <table class="min-w-full divide-y divide-gray-200">
            <thead class="text-[12px] text-left leading-4 text-zinc-500">
              <tr class="bg-[#222e49] text-left font-medium text-white uppercase tracking-wider sticky top-0">
                <th :for={col <- @col} class="p-2 pb-2 pr-3 font-normal whitespace-nowrap">
                  <span>
                    <a
                      class="flex flex-col sm:flex-row sm:items-end xl:items-start"
                      href="#"
                      data-phx-link="redirect"
                      data-phx-link-state="push"
                    >
                      <span class="sm:mr-auto xl:flex text-[11px]"><%= col[:label] %></span>
                    </a>
                  </span>
                </th>
                <th :if={@action != []} class="relative p-0 pb-2">
                  <span class="sr-only"><%= gettext("Actions") %></span>
                </th>
              </tr>
            </thead>
            <tbody
              id={@id}
              phx-update={match?(%Phoenix.LiveView.LiveStream{}, @rows) && "stream"}
              class="relative divide-y divide-zinc-100 border-t border-zinc-200 text-[12px] leading-4 text-zinc-700"
            >
              <tr :for={row <- @rows} id={@row_id && @row_id.(row)} class="group hover:bg-zinc-50">
                <td
                  :for={{col, i} <- Enum.with_index(@col)}
                  phx-click={@row_click && @row_click.(row)}
                  class={["relative px-1 py-1 text-[12px] text-gray-900 whitespace-nowrap", @row_click && "hover:cursor-pointer"]}
                >
                  <div class="block py-1 pr-2">
                    <span class="absolute -inset-y-px right-0 -left-4 group-hover:bg-zinc-50 sm:rounded-l-xl" />
                    <span class={["relative", i == 0 && "font-semibold text-zinc-900"]}>
                      <%= render_slot(col, @row_item.(row)) %>
                    </span>
                  </div>
                </td>
                <td :if={@action != []} class="relative w-12 p-0">
                  <div class="relative whitespace-nowrap text-left text-[12px] font-medium">
                    <span class="absolute -inset-y-px -right-4 left-0 group-hover:bg-gray-50 sm:rounded-r-xl" />
                    <span
                      :for={action <- @action}
                      class="relative ml-3 font-semibold leading-4 text-zinc-900 hover:text-zinc-700"
                    >
                      <%= render_slot(action, @row_item.(row)) %>
                    </span>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
    """
  end




  slot :item, required: true, doc: "Dropdown menu items"
  attr :button_text, :string, required: true, doc: "The text displayed on the button"
  attr :row_index, :any, required: true, doc: "Unique value used to scope the dropdown ids"

  def flowbite_dropdown(assigns) do
    ~H"""
    <div id={"dropdown-container-#{assigns.row_index}"} phx-hook="DropdownPortal">
     <div class="relative inline-block">
       <button
        id={"dropdownRadioBgHoverButton-#{assigns.row_index}"}
        data-dropdown-toggle={"dropdownRadioBgHover-#{assigns.row_index}"}
        class="text-white bg-[#222e49] hover:bg-[#e55d0a] focus:ring-4 focus:outline-none focus:ring-[#e55d0a]/30 font-medium rounded-lg text-sm px-3 py-2 text-center inline-flex items-center"
        type="button"
       >
        <%= @button_text %>
       </button>

       <div
        id={"dropdownRadioBgHover-#{assigns.row_index}"}
        class="hidden portal-dropdown w-48 bg-white divide-y divide-gray-100 rounded-lg shadow-lg"
        style="position: fixed; z-index: 9999;"
       >
        <ul class="p-2 space-y-1 text-sm text-black" aria-labelledby={"dropdownRadioBgHoverButton-#{assigns.row_index}"}>
         <%= for item <- @item do %>
           <%= render_slot(item) %>
         <% end %>
        </ul>
       </div>
     </div>
    </div>
    """
   end

  @doc """
  Renders a data list.

  ## Examples

      <.list>
        <:item title="Title"><%= @post.title %></:item>
        <:item title="Views"><%= @post.views %></:item>
      </.list>
  """
  slot :item, required: true do
    attr :title, :string, required: true
  end

  def list(assigns) do
    ~H"""
    <div class="mt-14">
      <dl class="-my-4 divide-y divide-zinc-100">
        <div :for={item <- @item} class="flex gap-4 py-4 sm:gap-8">
          <dt class="w-1/4 flex-none text-[0.8125rem] leading-6 text-zinc-500"><%= item.title %></dt>

          <dd class="text-sm leading-6 text-zinc-700"><%= render_slot(item) %></dd>
        </div>
      </dl>
    </div>
    """
  end

  @doc """
  Renders a processing modal

  ## Examples

  # Basic usage with defaults
  <.processing_modal show={@processor} />

  # Custom messages
  <.processing_modal
  show={@processor}
  title="Generating Report..."
  message="This may take a few moments"
  />

  """

  attr :show, :boolean, default: false, doc: "controls whether the processing modal is displayed"
  attr :title, :string, default: "Processing download...", doc: "the main title displayed in the modal"

  attr :message, :string,
    default: "Please wait while we prepare your file",
    doc: "the secondary message displayed below the title"

  def processing_modal(assigns) do
    ~H"""
    <%= if @show do %>
      <div class="fixed inset-0 z-50 flex items-center justify-center">
        <div class="absolute inset-0 bg-black/50 backdrop-blur-sm"></div>

        <div class="relative bg-white p-8 rounded-xl shadow-xl transform transition-all duration-300 ease-in-out scale-100">
          <div class="flex flex-col items-center justify-center space-y-4">
            <div class="relative">
              <div class="w-12 h-12 border-4 border-[#222e49]/20 border-t-[#222e49] rounded-full animate-spin"></div>

              <div class="absolute inset-0 flex items-center justify-center">
                <div class="w-4 h-4 bg-[#e55d0a] rounded-full animate-pulse"></div>
              </div>
            </div>

            <div class="text-center space-y-2">
              <h3 class="text-lg font-semibold text-gray-900">
                <%= @title %>
              </h3>

              <p class="text-sm text-gray-500">
                <%= @message %>
              </p>
            </div>
          </div>
        </div>
      </div>
    <% end %>
    """
  end



   #Dropdown option

   attr :id, :string, required: true
   attr :class, :string, default: ""
   attr :label, :string, required: true
   slot :inner_block, required: true

   def dropdown(assigns) do
     ~H"""
     <div id={@id} x-data="{ open: false }" class={["relative", @class]}>
       <button
         @click="open = !open"
         type="button"
         class="inline-flex items-center mb-2 text-left rounded-lg bg-[#222e49] hover:bg-[#e55d0a] px-3 py-2 text-md font-medium text-white"
       >
         <span><%= @label %></span>
         <svg
           class="w-4 h-4 ml-2 -mr-1 transition-transform duration-200"
           x-bind:class="open ? 'rotate-180' : ''"
           xmlns="http://www.w3.org/2000/svg"
           viewBox="0 0 20 20"
           fill="currentColor"
         >
           <path fill-rule="evenodd" d="M5.293 7.293a1 1 0 011.414 0L10 10.586l3.293-3.293a1 1 0 111.414 1.414l-4 4a1 1 0 01-1.414 0l-4-4a1 1 0 010-1.414z" clip-rule="evenodd" />
         </svg>
       </button>
       <div
         x-show="open"
         @click.away="open = false"
         x-transition:enter="transition ease-out duration-100"
         x-transition:enter-start="transform opacity-0 scale-95"
         x-transition:enter-end="transform opacity-100 scale-100"
         x-transition:leave="transition ease-in duration-75"
         x-transition:leave-start="transform opacity-100 scale-100"
         x-transition:leave-end="transform opacity-0 scale-95"
         x-bind:class="position === 'top' ? 'bottom-full mb-2' : 'top-full mt-2'"
         class="fixed right-0 w-48 origin-top-right rounded-md bg-white shadow-lg ring-1 ring-black ring-opacity-5 focus:outline-none z-[9999]"
       >
        <div class="py-1 divide-y divide-gray-100">
           <%= render_slot(@inner_block) %>
         </div>
       </div>
     </div>
     """
   end




     @doc """
  Renders a card loader.

  ## Examples

  # Basic usage with defaults
  <.card_loader />

  """
  def card_loader(assigns) do
    ~H"""
    <div class="relative inline-flex flex-col items-center">
        <div class="relative w-8 h-8">
            <div class="absolute inset-0 border-4 border-[#e55d0a]/20 border-t-[#e55d0a] rounded-full animate-spin"></div>

            <div class="absolute inset-0 flex items-center justify-center">
                <div class="w-3 h-3 bg-[#222e49] rounded-full animate-pulse"></div>
            </div>
        </div>

        <p class="text-gray-600 text-sm mt-2">Loading...</p>
    </div>
  """
  end



  @doc """
  Renders a back navigation link.

  ## Examples

      <.back navigate={~p"/posts"}>Back to posts</.back>
  """
  attr :navigate, :any, required: true
  slot :inner_block, required: true

  def back(assigns) do
    ~H"""
    <div class="mt-16">
      <.link navigate={@navigate} class="text-sm font-semibold leading-6 text-zinc-900 hover:text-zinc-700">
        <Heroicons.arrow_left solid class="w-3 h-3 stroke-current inline" /> <%= render_slot(@inner_block) %>
      </.link>
    </div>
    """
  end

  ## JS Commands

  def show(js \\ %JS{}, selector) do
    JS.show(js,
      to: selector,
      transition:
        {"transition-all transform ease-out duration-300", "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95",
         "opacity-100 translate-y-0 sm:scale-100"}
    )
  end

  def hide(js \\ %JS{}, selector) do
    JS.hide(js,
      to: selector,
      transition:
        {"transition-all transform ease-in duration-200", "opacity-100 translate-y-0 sm:scale-100",
         "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95"}
    )
  end

  def show_modal(js \\ %JS{}, id) when is_binary(id) do
    js
    |> JS.show(to: "##{id}")
    |> JS.show(
      to: "##{id}-bg",
      transition: {"transition-all transform ease-out duration-300", "opacity-0", "opacity-100"}
    )
    |> show("##{id}-container")
    |> JS.add_class("overflow-hidden", to: "body")
    |> JS.focus_first(to: "##{id}-content")
  end

  def hide_modal(js \\ %JS{}, id) do
    js
    |> JS.hide(
      to: "##{id}-bg",
      transition: {"transition-all transform ease-in duration-200", "opacity-100", "opacity-0"}
    )
    |> hide("##{id}-container")
    |> JS.hide(to: "##{id}", transition: {"block", "block", "hidden"})
    |> JS.remove_class("overflow-hidden", to: "body")
    |> JS.pop_focus()
  end

  @doc """
  Translates an error message using gettext.
  """
  def translate_error({msg, opts}) do
    # When using gettext, we typically pass the strings we want
    # to translate as a static argument:
    #
    #     # Translate "is invalid" in the "errors" domain
    #     dgettext("errors", "is invalid")
    #
    #     # Translate the number of files with plural rules
    #     dngettext("errors", "1 file", "%{count} files", count)
    #
    # Because the error messages we show in our forms and APIs
    # are defined inside Ecto, we need to translate them dynamically.
    # This requires us to call the Gettext module passing our gettext
    # backend as first argument.
    #
    # Note we use the "errors" domain, which means translations
    # should be written to the errors.po file. The :count option is
    # set by Ecto and indicates we should also apply plural rules.
    if count = opts[:count] do
      Gettext.dngettext(TekremIdeasWeb.Gettext, "errors", msg, msg, count, opts)
    else
      Gettext.dgettext(TekremIdeasWeb.Gettext, "errors", msg, opts)
    end
  end

  @doc """
  Translates the errors for a field from a keyword list of errors.
  """
  def translate_errors(errors, field) when is_list(errors) do
    for {^field, {msg, opts}} <- errors, do: translate_error({msg, opts})
  end
end

defmodule ExtutorWeb.TutorLive do
  use ExtutorWeb, :live_view

  alias Extutor.Prompts
  alias Extutor.Evaluator

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:category, "data_reshaping")
     |> assign(:difficulty, "easy")
     |> assign(:current_attempt, nil)
     |> assign(:evaluation_result, nil)
     |> assign(:editor_content, "")
     |> assign(:is_running, false)}
  end

  @impl true
  def handle_params(%{"id" => id}, _uri, socket) do
    case Prompts.get_attempt(id) do
      nil ->
        {:noreply,
         socket
         |> put_flash(:error, "Prompt not found")
         |> push_navigate(to: ~p"/")}

      attempt ->
        {:noreply, load_attempt_data(socket, attempt)}
    end
  end

  def handle_params(_params, _uri, socket) do
    attempt =
      Prompts.get_or_create_attempt(
        socket.assigns.category,
        socket.assigns.difficulty
      )

    {:noreply,
     socket
     |> load_attempt_data(attempt)
     |> push_patch(to: ~p"/prompts/#{attempt.id}", replace: true)}
  end

  @impl true
  def handle_event("select_category", %{"category" => category}, socket) do
    attempt = Prompts.get_or_create_attempt(category, socket.assigns.difficulty)

    {:noreply,
     socket
     |> assign(:category, category)
     |> assign(:evaluation_result, nil)
     |> push_patch(to: ~p"/prompts/#{attempt.id}")}
  end

  @impl true
  def handle_event("select_difficulty", %{"difficulty" => difficulty}, socket) do
    attempt = Prompts.get_or_create_attempt(socket.assigns.category, difficulty)

    {:noreply,
     socket
     |> assign(:difficulty, difficulty)
     |> assign(:evaluation_result, nil)
     |> push_patch(to: ~p"/prompts/#{attempt.id}")}
  end

  @impl true
  def handle_event("code_changed", %{"code" => code}, socket) do
    if socket.assigns.current_attempt do
      Prompts.update_attempt_response(socket.assigns.current_attempt, code)
    end

    {:noreply, assign(socket, :editor_content, code)}
  end

  @impl true
  def handle_event("run_code", _params, socket) do
    socket = assign(socket, :is_running, true)

    result =
      Evaluator.evaluate(
        socket.assigns.editor_content,
        socket.assigns.current_attempt.prompt_data
      )

    socket =
      socket
      |> assign(:is_running, false)
      |> handle_evaluation_result(result)

    {:noreply, socket}
  end

  @impl true
  def handle_event("new_prompt", _params, socket) do
    attempt =
      Prompts.get_or_create_attempt(
        socket.assigns.category,
        socket.assigns.difficulty,
        true
      )

    {:noreply,
     socket
     |> assign(:evaluation_result, nil)
     |> push_patch(to: ~p"/prompts/#{attempt.id}")}
  end

  defp handle_evaluation_result(socket, {:ok, :correct, actual}) do
    Prompts.mark_completed(socket.assigns.current_attempt)

    socket
    |> assign(:evaluation_result, {:success, "Correct!", actual})
    |> assign(:current_attempt, %{socket.assigns.current_attempt | completed: true})
  end

  defp handle_evaluation_result(socket, {:error, :incorrect, actual, expected}) do
    assign(socket, :evaluation_result, {:incorrect, "Incorrect output", actual, expected})
  end

  defp handle_evaluation_result(socket, {:error, message}) do
    assign(socket, :evaluation_result, {:error, message})
  end

  defp load_attempt_data(socket, attempt) do
    editor_content = attempt.last_response || ""

    socket
    |> assign(:category, attempt.category)
    |> assign(:difficulty, attempt.difficulty)
    |> assign(:current_attempt, attempt)
    |> assign(:editor_content, editor_content)
    |> push_event("set_editor_content", %{content: editor_content})
  end

  @kernel_functions ~w(rem div abs round trunc ceil floor)

  def linkify_functions(text) when is_binary(text) do
    Regex.replace(~r/([A-Z][a-z_\.]+)\.(\w+)\/(\d+)/, text, fn _, module, func, arity ->
      url = "https://hexdocs.pm/elixir/#{module}.html##{func}/#{arity}"

      ~s(<a href="#{url}" target="_blank" class="link link-primary">#{module}.#{func}/#{arity}</a>)
    end)
    |> then(fn text ->
      Regex.replace(~r/\b(#{Enum.join(@kernel_functions, "|")})\/(\d+)/, text, fn _,
                                                                                  func,
                                                                                  arity ->
        url = "https://hexdocs.pm/elixir/Kernel.html##{func}/#{arity}"
        ~s(<a href="#{url}" target="_blank" class="link link-primary">#{func}/#{arity}</a>)
      end)
    end)
    |> Phoenix.HTML.raw()
  end

  def linkify_functions(nil), do: ""
end

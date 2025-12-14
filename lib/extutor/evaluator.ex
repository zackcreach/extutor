defmodule Extutor.Evaluator do
  @moduledoc """
  Evaluates user-submitted Elixir code in a sandboxed environment.
  Uses Dune library for safe code execution with module restrictions.
  """

  @timeout_ms 5_000

  def evaluate(code, prompt_data) do
    evaluator_type = Map.get(prompt_data, "evaluator", "data_reshaping")

    case evaluator_type do
      "data_reshaping" -> evaluate_data_reshaping(code, prompt_data)
      "ecto" -> evaluate_ecto(code, prompt_data)
      "ecto_insert" -> evaluate_ecto_insert(code, prompt_data)
      "ecto_update" -> evaluate_ecto_update(code, prompt_data)
      "ecto_preload" -> evaluate_ecto_preload(code, prompt_data)
      "ecto_upsert" -> evaluate_ecto_upsert(code, prompt_data)
      _ -> {:error, "Unknown evaluator type: #{evaluator_type}"}
    end
  end

  defp evaluate_data_reshaping(code, prompt_data) do
    input_code = prompt_data["input"]
    expected_output = prompt_data["expected_output"]

    full_code = """
    input = #{input_code}
    result = (fn input ->
      #{code}
    end).(input)
    result
    """

    case safe_eval(full_code) do
      {:ok, result} ->
        compare_outputs(result, expected_output)

      {:error, error} ->
        {:error, format_error(error)}
    end
  end

  defp evaluate_ecto(code, prompt_data) do
    alias Extutor.Evaluator.EctoEvaluator
    EctoEvaluator.evaluate(code, prompt_data)
  end

  defp evaluate_ecto_insert(code, prompt_data) do
    alias Extutor.Evaluator.EctoEvaluator
    EctoEvaluator.evaluate_insert(code, prompt_data)
  end

  defp evaluate_ecto_update(code, prompt_data) do
    alias Extutor.Evaluator.EctoEvaluator
    EctoEvaluator.evaluate_update(code, prompt_data)
  end

  defp evaluate_ecto_preload(code, prompt_data) do
    alias Extutor.Evaluator.EctoEvaluator
    EctoEvaluator.evaluate_preload(code, prompt_data)
  end

  defp evaluate_ecto_upsert(code, prompt_data) do
    alias Extutor.Evaluator.EctoEvaluator
    EctoEvaluator.evaluate_upsert(code, prompt_data)
  end

  defp safe_eval(code) do
    case Dune.eval_string(code, timeout: @timeout_ms) do
      %Dune.Success{value: value} ->
        {:ok, value}

      {:ok, %Dune.Success{value: value}} ->
        {:ok, value}

      %Dune.Failure{message: message} ->
        {:error, message}

      {:ok, %Dune.Failure{message: message}} ->
        {:error, message}

      {:error, %Dune.Failure{message: message}} ->
        {:error, message}

      other ->
        {:error, "Unexpected evaluation result: #{inspect(other)}"}
    end
  end

  defp compare_outputs(actual, expected_str) do
    expected_parsed = parse_expected(expected_str)
    actual_normalized = normalize_output(actual)
    expected_normalized = normalize_output(expected_parsed)

    if actual_normalized == expected_normalized do
      {:ok, :correct, actual}
    else
      {:error, :incorrect, actual, expected_parsed}
    end
  end

  defp parse_expected(expected_str) when is_binary(expected_str) do
    case Code.eval_string(expected_str) do
      {value, _bindings} -> value
      _ -> expected_str
    end
  rescue
    _ -> expected_str
  end

  defp parse_expected(other), do: other

  defp normalize_output(value) when is_map(value) do
    value
    |> Enum.sort_by(fn {k, _v} -> to_string(k) end)
    |> Enum.map(fn {k, v} -> {k, normalize_output(v)} end)
  end

  defp normalize_output(value) when is_list(value) do
    Enum.map(value, &normalize_output/1)
  end

  defp normalize_output(value), do: value

  defp format_error(error) when is_binary(error), do: error

  defp format_error(%{message: message}), do: message

  defp format_error(error), do: inspect(error)
end

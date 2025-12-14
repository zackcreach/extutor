defmodule Extutor.Evaluator.EctoEvaluator do
  @moduledoc """
  Evaluates Ecto-specific code against an in-memory SQLite database.
  Sets up schema and seed data per prompt, then runs user code.
  """

  alias Extutor.SandboxRepo, as: Repo

  @timeout_ms 5_000

  def evaluate(code, prompt_data) do
    with :ok <- setup_sandbox(prompt_data),
         {:ok, result} <- execute_code(code, prompt_data),
         :ok <- validate_result(result, prompt_data) do
      {:ok, :correct, result}
    else
      {:error, :incorrect, actual, expected} ->
        {:error, :incorrect, actual, expected}

      {:error, reason} ->
        {:error, reason}
    end
  after
    cleanup_sandbox()
  end

  def evaluate_insert(code, prompt_data) do
    with :ok <- setup_sandbox(prompt_data),
         {:ok, result} <- execute_code(code, prompt_data) do
      validate_insert_result(result, prompt_data)
    else
      {:error, reason} -> {:error, reason}
    end
  after
    cleanup_sandbox()
  end

  def evaluate_update(code, prompt_data) do
    with :ok <- setup_sandbox(prompt_data),
         {:ok, result} <- execute_code(code, prompt_data) do
      validate_update_result(result, prompt_data)
    else
      {:error, reason} -> {:error, reason}
    end
  after
    cleanup_sandbox()
  end

  def evaluate_preload(code, prompt_data) do
    with :ok <- setup_sandbox(prompt_data),
         {:ok, result} <- execute_code(code, prompt_data) do
      validate_preload_result(result, prompt_data)
    else
      {:error, reason} -> {:error, reason}
    end
  after
    cleanup_sandbox()
  end

  def evaluate_upsert(code, prompt_data) do
    with :ok <- setup_sandbox(prompt_data),
         {:ok, result} <- execute_code(code, prompt_data) do
      validate_upsert_result(result, prompt_data)
    else
      {:error, reason} -> {:error, reason}
    end
  after
    cleanup_sandbox()
  end

  defp setup_sandbox(prompt_data) do
    schema_setup = Map.get(prompt_data, "schema_setup", %{})
    tables = Map.get(schema_setup, "tables", [])
    seed_data = Map.get(schema_setup, "seed_data", %{})

    Enum.each(tables, &create_table/1)
    seed_database(seed_data)

    :ok
  rescue
    error -> {:error, "Failed to setup sandbox: #{inspect(error)}"}
  end

  defp create_table(%{"name" => name, "columns" => columns}) do
    column_defs =
      Enum.map_join(columns, ", ", fn col ->
        type = sqlite_type(col["type"])
        constraints = column_constraints(col)
        "#{col["name"]} #{type}#{constraints}"
      end)

    sql = "CREATE TABLE IF NOT EXISTS #{name} (#{column_defs})"
    Repo.query!(sql)
  end

  defp sqlite_type("integer"), do: "INTEGER"
  defp sqlite_type("string"), do: "TEXT"
  defp sqlite_type("text"), do: "TEXT"
  defp sqlite_type("boolean"), do: "INTEGER"
  defp sqlite_type(_), do: "TEXT"

  defp column_constraints(col) do
    cond do
      col["primary_key"] -> " PRIMARY KEY"
      col["references"] -> " REFERENCES #{col["references"]}(id)"
      true -> ""
    end
  end

  defp seed_database(seed_data) do
    Enum.each(seed_data, fn {table_name, records} ->
      Enum.each(records, fn record ->
        insert_record(table_name, record)
      end)
    end)
  end

  defp insert_record(table_name, record) when is_map(record) do
    columns = Map.keys(record) |> Enum.join(", ")
    placeholders = Map.keys(record) |> Enum.map(fn _ -> "?" end) |> Enum.join(", ")
    values = Map.values(record)

    sql = "INSERT INTO #{table_name} (#{columns}) VALUES (#{placeholders})"
    Repo.query!(sql, values)
  end

  defp execute_code(code, prompt_data) do
    available_modules = Map.get(prompt_data, "available_modules", [])

    module_aliases = build_module_aliases(available_modules)

    full_code = """
    #{module_aliases}
    #{code}
    """

    task =
      Task.async(fn ->
        try do
          {result, _bindings} = Code.eval_string(full_code, [], __ENV__)
          {:ok, result}
        rescue
          error -> {:error, Exception.message(error)}
        end
      end)

    case Task.yield(task, @timeout_ms) || Task.shutdown(task) do
      {:ok, result} -> result
      nil -> {:error, "Code execution timed out after #{@timeout_ms}ms"}
    end
  end

  defp build_module_aliases(available_modules) do
    Enum.map_join(available_modules, "\n", fn
      "Repo" -> "alias Extutor.SandboxRepo, as: Repo"
      "User" -> "alias Extutor.Sandbox.User"
      "Post" -> "alias Extutor.Sandbox.Post"
      "Comment" -> "alias Extutor.Sandbox.Comment"
      "Order" -> "alias Extutor.Sandbox.Order"
      "Ecto.Query" -> "import Ecto.Query"
      "Ecto.Changeset" -> "import Ecto.Changeset"
      other -> "# Unknown module: #{other}"
    end)
  end

  defp validate_result(actual, prompt_data) do
    expected_str = prompt_data["expected_output"]

    case parse_expected(expected_str) do
      {:ok, expected} ->
        if normalize(actual) == normalize(expected) do
          :ok
        else
          {:error, :incorrect, normalize(actual), expected}
        end

      {:error, _} ->
        if inspect(actual) == expected_str do
          :ok
        else
          {:error, :incorrect, normalize(actual), expected_str}
        end
    end
  end

  defp validate_insert_result({:ok, record}, prompt_data) do
    expected_fields = Map.get(prompt_data, "expected_fields", %{})

    all_match =
      Enum.all?(expected_fields, fn {key, expected_value} ->
        actual_value = Map.get(record, String.to_existing_atom(key), Map.get(record, key))
        actual_value == expected_value
      end)

    if all_match do
      {:ok, :correct, normalize(record)}
    else
      {:error, :incorrect, normalize(record), expected_fields}
    end
  end

  defp validate_insert_result(other, _prompt_data) do
    {:error, "Expected {:ok, record} tuple, got: #{inspect(other)}"}
  end

  defp validate_update_result({:ok, record}, prompt_data) do
    expected_updates = Map.get(prompt_data, "expected_updates", %{})

    all_match =
      Enum.all?(expected_updates, fn {key, expected_value} ->
        actual_value = Map.get(record, String.to_existing_atom(key), Map.get(record, key))
        actual_value == expected_value
      end)

    if all_match do
      {:ok, :correct, normalize(record)}
    else
      {:error, :incorrect, normalize(record), expected_updates}
    end
  end

  defp validate_update_result(other, _prompt_data) do
    {:error, "Expected {:ok, record} tuple, got: #{inspect(other)}"}
  end

  defp validate_preload_result(result, _prompt_data) when is_list(result) do
    all_have_posts =
      Enum.all?(result, fn user ->
        Map.has_key?(user, :posts) or Map.has_key?(user, "posts")
      end)

    if all_have_posts do
      {:ok, :correct, normalize(result)}
    else
      {:error, "Users should have :posts association preloaded"}
    end
  end

  defp validate_preload_result(other, _prompt_data) do
    {:error, "Expected list of users with preloaded posts, got: #{inspect(other)}"}
  end

  defp validate_upsert_result({:ok, record}, prompt_data) do
    upsert_params = Map.get(prompt_data, "upsert_params", %{})
    expected_age = upsert_params["age"]

    actual_age = Map.get(record, :age, Map.get(record, "age"))

    if actual_age == expected_age do
      {:ok, :correct, normalize(record)}
    else
      {:error, :incorrect, normalize(record), %{"age" => expected_age}}
    end
  end

  defp validate_upsert_result(other, _prompt_data) do
    {:error, "Expected {:ok, record} tuple, got: #{inspect(other)}"}
  end

  defp parse_expected(expected_str) when is_binary(expected_str) do
    case Code.eval_string(expected_str) do
      {value, _} -> {:ok, value}
      _ -> {:error, :parse_failed}
    end
  rescue
    _ -> {:error, :parse_failed}
  end

  defp normalize(value) when is_list(value) do
    Enum.map(value, &normalize/1)
  end

  defp normalize(%{__struct__: _, __meta__: _} = struct) do
    struct
    |> Map.from_struct()
    |> Map.drop([:__meta__])
    |> Enum.reject(fn
      {_k, %Ecto.Association.NotLoaded{}} -> true
      {_k, nil} -> true
      _ -> false
    end)
    |> Map.new()
    |> normalize()
  end

  defp normalize(value) when is_map(value) do
    value
    |> Map.to_list()
    |> Enum.sort_by(fn {k, _} -> to_string(k) end)
    |> Enum.map(fn {k, v} -> {to_string(k), normalize(v)} end)
    |> Map.new()
  end

  defp normalize(value), do: value

  defp cleanup_sandbox do
    try do
      Repo.query!(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
      )
      |> Map.get(:rows, [])
      |> List.flatten()
      |> Enum.each(fn table_name ->
        Repo.query!("DROP TABLE IF EXISTS #{table_name}")
      end)
    rescue
      _ -> :ok
    end
  end
end

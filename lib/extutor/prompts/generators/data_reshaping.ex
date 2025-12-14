defmodule Extutor.Prompts.Generators.DataReshaping do
  @moduledoc """
  Generates dynamic data reshaping prompts for Elixir practice.
  Prompts are generated algorithmically with randomized input data.
  """

  def generate("easy"), do: Enum.random(easy_prompts())
  def generate("medium"), do: Enum.random(medium_prompts())
  def generate("hard"), do: Enum.random(hard_prompts())

  defp easy_prompts do
    [
      keyword_to_string_prompt(),
      double_numbers_prompt(),
      filter_evens_prompt(),
      list_sum_prompt(),
      string_upcase_prompt()
    ]
  end

  defp medium_prompts do
    [
      url_query_params_prompt(),
      group_by_prompt(),
      flatten_map_prompt(),
      word_frequency_prompt(),
      nested_access_prompt()
    ]
  end

  defp hard_prompts do
    [
      multi_step_transform_prompt(),
      deep_merge_prompt(),
      tree_flatten_prompt(),
      pipeline_composition_prompt(),
      reduce_with_accumulator_prompt()
    ]
  end

  defp keyword_to_string_prompt do
    keys = ~w(name age city country email)a

    values = [
      ~w(Alice Bob Charlie Diana Eve),
      ~w(25 30 35 40 45),
      ~w(Portland Seattle Denver Austin Miami),
      ~w(USA Canada UK Germany France),
      ~w(alice@example.com bob@test.com charlie@mail.com diana@web.com eve@site.com)
    ]

    selected_keys = Enum.take_random(keys, 3)

    pairs =
      Enum.map(selected_keys, fn key ->
        key_index = Enum.find_index(keys, &(&1 == key))
        value = Enum.random(Enum.at(values, key_index))
        {key, value}
      end)

    input_str = inspect(pairs)
    expected = Enum.map_join(pairs, ", ", fn {k, v} -> "#{k}=#{v}" end)

    %{
      "description" =>
        "Transform the keyword list into a comma-separated string of key=value pairs.",
      "input" => input_str,
      "expected_output" => inspect(expected),
      "hint" => "Consider using Enum.map_join/3 with a pattern matching function.",
      "evaluator" => "data_reshaping"
    }
  end

  defp double_numbers_prompt do
    numbers = Enum.map(1..Enum.random(4..7), fn _ -> Enum.random(1..20) end)
    expected = Enum.map(numbers, &(&1 * 2))

    %{
      "description" => "Double each number in the list.",
      "input" => inspect(numbers),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.map/2 with an anonymous function or capture operator.",
      "evaluator" => "data_reshaping"
    }
  end

  defp filter_evens_prompt do
    numbers = Enum.map(1..Enum.random(6..10), fn _ -> Enum.random(1..50) end)
    expected = Enum.filter(numbers, &(rem(&1, 2) == 0))

    %{
      "description" => "Filter the list to only include even numbers.",
      "input" => inspect(numbers),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.filter/2 with rem/2 to check for even numbers.",
      "evaluator" => "data_reshaping"
    }
  end

  defp list_sum_prompt do
    numbers = Enum.map(1..Enum.random(5..8), fn _ -> Enum.random(1..25) end)
    expected = Enum.sum(numbers)

    %{
      "description" => "Calculate the sum of all numbers in the list.",
      "input" => inspect(numbers),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.sum/1 or Enum.reduce/3 with an accumulator.",
      "evaluator" => "data_reshaping"
    }
  end

  defp string_upcase_prompt do
    words =
      Enum.take_random(~w(hello world elixir phoenix functional programming), Enum.random(3..5))

    expected = Enum.map(words, &String.upcase/1)

    %{
      "description" => "Convert each string in the list to uppercase.",
      "input" => inspect(words),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.map/2 with String.upcase/1.",
      "evaluator" => "data_reshaping"
    }
  end

  defp url_query_params_prompt do
    params = %{
      "utm_source" => Enum.random(~w(google facebook twitter linkedin)),
      "utm_medium" => Enum.random(~w(cpc organic social email)),
      "utm_campaign" => Enum.random(~w(spring_sale summer_promo fall_launch winter_deals)),
      "page" => to_string(Enum.random(1..10)),
      "limit" => to_string(Enum.random([10, 25, 50, 100]))
    }

    selected_params = Map.take(params, Enum.take_random(Map.keys(params), 3))
    expected = URI.encode_query(selected_params)

    %{
      "description" =>
        "Convert the map into a URL query string (e.g., 'key1=value1&key2=value2').",
      "input" => inspect(selected_params),
      "expected_output" => inspect(expected),
      "hint" => "Use URI.encode_query/1 to properly encode the parameters.",
      "evaluator" => "data_reshaping"
    }
  end

  defp group_by_prompt do
    items = [
      %{type: "fruit", name: "apple"},
      %{type: "fruit", name: "banana"},
      %{type: "vegetable", name: "carrot"},
      %{type: "vegetable", name: "broccoli"},
      %{type: "fruit", name: "orange"},
      %{type: "vegetable", name: "spinach"}
    ]

    selected = Enum.take_random(items, Enum.random(4..6))
    expected = Enum.group_by(selected, & &1.type, & &1.name)

    %{
      "description" => "Group the items by their type, extracting just the names.",
      "input" => inspect(selected),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.group_by/3 with a key function and value function.",
      "evaluator" => "data_reshaping"
    }
  end

  defp flatten_map_prompt do
    nested = %{
      "user" => %{
        "name" => Enum.random(~w(Alice Bob Charlie)),
        "age" => Enum.random(20..40)
      },
      "settings" => %{
        "theme" => Enum.random(~w(dark light auto))
      }
    }

    expected = %{
      "user.name" => nested["user"]["name"],
      "user.age" => nested["user"]["age"],
      "settings.theme" => nested["settings"]["theme"]
    }

    %{
      "description" => "Flatten the nested map into a single-level map with dot-notation keys.",
      "input" => inspect(nested),
      "expected_output" => inspect(expected),
      "hint" => "Recursively traverse the map, building up the key path as you go.",
      "evaluator" => "data_reshaping"
    }
  end

  defp word_frequency_prompt do
    words = Enum.take_random(~w(the a an is are was were be been being), Enum.random(8..12))
    shuffled = Enum.shuffle(words ++ Enum.take_random(words, 4))
    expected = Enum.frequencies(shuffled)

    %{
      "description" => "Count the frequency of each word in the list.",
      "input" => inspect(shuffled),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.frequencies/1 or Enum.reduce/3 with a map accumulator.",
      "evaluator" => "data_reshaping"
    }
  end

  defp nested_access_prompt do
    data = %{
      "users" => [
        %{"id" => 1, "name" => "Alice", "active" => true},
        %{"id" => 2, "name" => "Bob", "active" => false},
        %{"id" => 3, "name" => "Charlie", "active" => true}
      ]
    }

    expected = ["Alice", "Charlie"]

    %{
      "description" => "Extract the names of all active users from the nested data structure.",
      "input" => inspect(data),
      "expected_output" => inspect(expected),
      "hint" => "Access the users list, filter by active status, then map to extract names.",
      "evaluator" => "data_reshaping"
    }
  end

  defp multi_step_transform_prompt do
    records =
      Enum.map(1..Enum.random(5..8), fn id ->
        %{
          "id" => id,
          "amount" => Enum.random(100..999),
          "status" => Enum.random(~w(pending completed cancelled))
        }
      end)

    expected =
      records
      |> Enum.filter(&(&1["status"] == "completed"))
      |> Enum.map(& &1["amount"])
      |> Enum.sum()

    %{
      "description" => "Calculate the total amount for all completed records.",
      "input" => inspect(records),
      "expected_output" => inspect(expected),
      "hint" => "Chain filter, map, and sum operations using the pipe operator.",
      "evaluator" => "data_reshaping"
    }
  end

  defp deep_merge_prompt do
    map1 = %{
      "a" => 1,
      "b" => %{"x" => 10, "y" => 20},
      "c" => 3
    }

    map2 = %{
      "b" => %{"y" => 25, "z" => 30},
      "d" => 4
    }

    expected = %{
      "a" => 1,
      "b" => %{"x" => 10, "y" => 25, "z" => 30},
      "c" => 3,
      "d" => 4
    }

    %{
      "description" =>
        "Deep merge the two maps, where nested maps are also merged (not replaced).",
      "input" => "map1 = #{inspect(map1)}\nmap2 = #{inspect(map2)}",
      "expected_output" => inspect(expected),
      "hint" =>
        "Use Map.merge/3 with a custom resolver function that recursively merges nested maps.",
      "evaluator" => "data_reshaping"
    }
  end

  defp tree_flatten_prompt do
    tree = %{
      "value" => 1,
      "children" => [
        %{"value" => 2, "children" => []},
        %{
          "value" => 3,
          "children" => [
            %{"value" => 4, "children" => []},
            %{"value" => 5, "children" => []}
          ]
        }
      ]
    }

    expected = [1, 2, 3, 4, 5]

    %{
      "description" =>
        "Flatten the tree structure into a list of all values (depth-first order).",
      "input" => inspect(tree),
      "expected_output" => inspect(expected),
      "hint" => "Write a recursive function that extracts the value and processes children.",
      "evaluator" => "data_reshaping"
    }
  end

  defp pipeline_composition_prompt do
    numbers = Enum.map(1..Enum.random(8..12), fn _ -> Enum.random(-10..30) end)

    expected =
      numbers
      |> Enum.filter(&(&1 > 0))
      |> Enum.map(&(&1 * &1))
      |> Enum.take(3)
      |> Enum.sum()

    %{
      "description" =>
        "Filter positive numbers, square them, take the first 3, and sum the result.",
      "input" => inspect(numbers),
      "expected_output" => inspect(expected),
      "hint" => "Build a pipeline with filter, map, take, and sum operations.",
      "evaluator" => "data_reshaping"
    }
  end

  defp reduce_with_accumulator_prompt do
    transactions =
      Enum.map(1..Enum.random(6..10), fn _ ->
        %{
          "type" => Enum.random(~w(credit debit)),
          "amount" => Enum.random(10..200)
        }
      end)

    expected =
      Enum.reduce(transactions, 0, fn tx, acc ->
        case tx["type"] do
          "credit" -> acc + tx["amount"]
          "debit" -> acc - tx["amount"]
        end
      end)

    %{
      "description" => "Calculate the final balance: add credits, subtract debits.",
      "input" => inspect(transactions),
      "expected_output" => inspect(expected),
      "hint" => "Use Enum.reduce/3 with pattern matching on the transaction type.",
      "evaluator" => "data_reshaping"
    }
  end
end

defmodule Extutor.Prompts.Generators do
  alias Extutor.Prompts.Generators.DataReshaping
  alias Extutor.Prompts.Generators.EctoPractice

  def generate("data_reshaping", difficulty), do: DataReshaping.generate(difficulty)
  def generate("ecto_practice", difficulty), do: EctoPractice.generate(difficulty)
end

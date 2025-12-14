defmodule Extutor.Prompts.PromptAttempt do
  use Extutor.Schema, prefix: "attempt"
  import Ecto.Changeset

  schema "prompt_attempts" do
    field :category, :string
    field :difficulty, :string
    field :prompt_data, :map
    field :completed, :boolean, default: false
    field :completed_at, :utc_datetime
    field :last_response, :string

    timestamps(type: :utc_datetime)
  end

  @categories ~w(data_reshaping ecto_practice)
  @difficulties ~w(easy medium hard)

  def changeset(prompt_attempt, attrs) do
    prompt_attempt
    |> cast(attrs, [
      :category,
      :difficulty,
      :prompt_data,
      :completed,
      :completed_at,
      :last_response
    ])
    |> validate_required([:category, :difficulty, :prompt_data])
    |> validate_inclusion(:category, @categories)
    |> validate_inclusion(:difficulty, @difficulties)
  end

  def update_response_changeset(prompt_attempt, response) do
    prompt_attempt
    |> cast(%{last_response: response}, [:last_response])
  end

  def mark_completed_changeset(prompt_attempt) do
    prompt_attempt
    |> cast(%{completed: true, completed_at: DateTime.utc_now()}, [:completed, :completed_at])
  end
end

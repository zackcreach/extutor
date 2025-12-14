defmodule Extutor.Prompts do
  import Ecto.Query
  alias Extutor.Repo
  alias Extutor.Prompts.PromptAttempt
  alias Extutor.Prompts.Generators

  def get_or_create_attempt(category, difficulty, force_new \\ false) do
    case {force_new, get_current_attempt(category, difficulty)} do
      {false, %PromptAttempt{} = attempt} ->
        attempt

      _ ->
        create_new_attempt(category, difficulty)
    end
  end

  defp get_current_attempt(category, difficulty) do
    PromptAttempt
    |> where([pa], pa.category == ^category and pa.difficulty == ^difficulty)
    |> order_by([pa], desc: pa.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  defp create_new_attempt(category, difficulty) do
    prompt_data = Generators.generate(category, difficulty)

    %PromptAttempt{}
    |> PromptAttempt.changeset(%{
      category: category,
      difficulty: difficulty,
      prompt_data: prompt_data
    })
    |> Repo.insert!()
  end

  def update_attempt_response(%PromptAttempt{} = attempt, response) do
    attempt
    |> PromptAttempt.update_response_changeset(response)
    |> Repo.update!()
  end

  def mark_completed(%PromptAttempt{} = attempt) do
    attempt
    |> PromptAttempt.mark_completed_changeset()
    |> Repo.update!()
  end

  def list_attempts_by_category(category) do
    PromptAttempt
    |> where([pa], pa.category == ^category)
    |> order_by([pa], desc: pa.inserted_at)
    |> Repo.all()
  end

  def get_attempt(id) do
    Repo.get(PromptAttempt, id)
  end

  def get_completion_stats do
    PromptAttempt
    |> group_by([pa], [pa.category, pa.difficulty])
    |> select([pa], %{
      category: pa.category,
      difficulty: pa.difficulty,
      total: count(pa.id),
      completed: sum(fragment("CASE WHEN ? THEN 1 ELSE 0 END", pa.completed))
    })
    |> Repo.all()
  end
end

defmodule Extutor.Repo.Migrations.CreatePromptAttempts do
  use Ecto.Migration

  def change do
    create table(:prompt_attempts) do
      add :category, :string, null: false
      add :difficulty, :string, null: false
      add :prompt_data, :map, null: false
      add :completed, :boolean, default: false, null: false
      add :completed_at, :utc_datetime
      add :last_response, :text

      timestamps(type: :utc_datetime)
    end

    create index(:prompt_attempts, [:category, :difficulty])
    create index(:prompt_attempts, [:completed])
  end
end

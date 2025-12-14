defmodule Extutor.SandboxRepo do
  @moduledoc """
  In-memory SQLite repository for Ecto practice exercises.
  Each evaluation creates a fresh database state.
  """

  use Ecto.Repo,
    otp_app: :extutor,
    adapter: Ecto.Adapters.SQLite3
end

defmodule Extutor.Repo do
  use Ecto.Repo,
    otp_app: :extutor,
    adapter: Ecto.Adapters.Postgres
end

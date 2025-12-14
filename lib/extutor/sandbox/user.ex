defmodule Extutor.Sandbox.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :integer, autogenerate: false}
  schema "users" do
    field :name, :string
    field :email, :string
    field :age, :integer
    field :status, :string

    has_many :posts, Extutor.Sandbox.Post
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:id, :name, :email, :age, :status])
    |> validate_required([:name, :email])
  end
end

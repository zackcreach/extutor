defmodule Extutor.Sandbox.Post do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :integer, autogenerate: false}
  schema "posts" do
    field :title, :string

    belongs_to :user, Extutor.Sandbox.User
  end

  def changeset(post, attrs) do
    post
    |> cast(attrs, [:id, :title, :user_id])
    |> validate_required([:title, :user_id])
  end
end

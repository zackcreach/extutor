defmodule Extutor.Sandbox.Comment do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :integer, autogenerate: false}
  schema "comments" do
    field :body, :string
    field :user_id, :integer
    field :post_id, :integer
  end

  def changeset(comment, attrs) do
    comment
    |> cast(attrs, [:id, :body, :user_id, :post_id])
    |> validate_required([:body, :user_id, :post_id])
  end
end

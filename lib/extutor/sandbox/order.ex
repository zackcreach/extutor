defmodule Extutor.Sandbox.Order do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :integer, autogenerate: false}
  schema "orders" do
    field :total, :integer
    field :status, :string
    field :user_id, :integer
  end

  def changeset(order, attrs) do
    order
    |> cast(attrs, [:id, :total, :status, :user_id])
    |> validate_required([:total, :status, :user_id])
  end
end

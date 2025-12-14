defmodule ExtutorWeb.PageController do
  use ExtutorWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end

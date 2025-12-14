defmodule ExtutorWeb.TutorLiveTest do
  use ExtutorWeb.ConnCase

  import Phoenix.LiveViewTest

  defp start_tutor_live(conn) do
    {:error, {:live_redirect, %{to: redirect_path}}} = live(conn, ~p"/")
    {:ok, view, html} = live(conn, redirect_path)
    {view, html}
  end

  test "renders tutor page with category and difficulty toggles", %{conn: conn} do
    {view, html} = start_tutor_live(conn)

    assert html =~ "ExTutor"
    assert has_element?(view, "#category-toggle")
    assert has_element?(view, "#difficulty-toggle")
  end

  test "displays challenge prompt on load", %{conn: conn} do
    {view, _html} = start_tutor_live(conn)

    assert has_element?(view, "h2", "Challenge")
  end

  test "selecting category loads new prompt", %{conn: conn} do
    {view, _html} = start_tutor_live(conn)

    view
    |> element("button[phx-value-category=ecto_practice]")
    |> render_click()

    assert has_element?(view, "button.btn-active", "Ecto Practice")
  end

  test "selecting difficulty loads new prompt", %{conn: conn} do
    {view, _html} = start_tutor_live(conn)

    view
    |> element("button[phx-value-difficulty=medium]")
    |> render_click()

    assert has_element?(view, "button.btn-active", "Medium")
  end

  test "has run code and new challenge buttons", %{conn: conn} do
    {view, _html} = start_tutor_live(conn)

    assert has_element?(view, "#run-code-btn")
    assert has_element?(view, "#new-prompt-btn")
  end

  test "has code editor element", %{conn: conn} do
    {view, _html} = start_tutor_live(conn)

    assert has_element?(view, "#code-editor[phx-hook=CodeEditor]")
  end
end

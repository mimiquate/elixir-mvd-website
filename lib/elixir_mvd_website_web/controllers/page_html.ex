defmodule ElixirMvdWebsiteWeb.PageHTML do
  @moduledoc """
  This module contains pages rendered by PageController.

  See the `page_html` directory for all templates available.
  """
  use ElixirMvdWebsiteWeb, :html

  embed_templates "page_html/*"

  def abbreviate_name(nil), do: nil

  def abbreviate_name(name) do
    case String.split(name, " ", trim: true) do
      [first | [_ | _] = rest] ->
        last_initial = rest |> List.last() |> String.first()
        "#{first} #{last_initial}."

      _ ->
        name
    end
  end
end

defmodule ElixirMvdWebsiteWeb.PageController do
  use ElixirMvdWebsiteWeb, :controller

  @fallback_past [
    %{
      title: "Meetup para Introducción a Phoenix LiveView",
      hosted_by: "Marcelo D.",
      date: "20 de Diciembre, 2025",
      photo: "http://localhost:3845/assets/efd367fa049b1ce30bc7bda9d13c904a87e3b1b0.png",
      url: "#"
    },
    %{
      title: "Meetup para Introducción a Phoenix LiveView",
      hosted_by: "Marcelo D.",
      date: "20 de Noviembre, 2025",
      photo: "http://localhost:3845/assets/c2fea7955cb5a2c9c0eb20c0f612508ac9e520a0.png",
      url: "#"
    },
    %{
      title: "Meetup para Introducción a Phoenix LiveView",
      hosted_by: "Marcelo D.",
      date: "21 de Octubre, 2025",
      photo: "http://localhost:3845/assets/446429b38fc05d0c5507ad78ede25027c678b439.png",
      url: "#"
    },
    %{
      title: "Meetup para Introducción a Phoenix LiveView",
      hosted_by: "Marcelo D.",
      date: "15 de Diciembre, 2025",
      photo: "http://localhost:3845/assets/27568da7b354d4ee864f9349a4e52d3a402f5b17.png",
      url: "#"
    }
  ]

  def home(conn, _params) do
    {upcoming_meetup, past_meetups} =
      case ElixirMvdWebsite.Meetup.fetch_events() do
        {:ok, %{upcoming_meetup: upcoming, past_meetups: past}} ->
          {upcoming, past}

        {:error, _reason} ->
          {nil, @fallback_past}
      end

    render(conn, :home,
      layout: false,
      upcoming_meetup: upcoming_meetup,
      past_meetups: past_meetups
    )
  end
end

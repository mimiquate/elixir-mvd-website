defmodule ElixirMvdWebsite.Meetup do
  use Nebulex.Caching

  @api_url "https://api.meetup.com/gql-ext"
  @group_urlname "Elixir-Montevideo"

  @query """
  {
    groupByUrlname(urlname: "#{@group_urlname}") {
      upcoming: events(status: ACTIVE, first: 1) {
        edges {
          node {
            id
            title
            description
            dateTime
            eventUrl
            featuredEventPhoto { highResUrl }
            venue { name address }
            eventHosts { name }
            speakerDetails { name photo { highResUrl } }
          }
        }
      }
      past: events(status: PAST, first: 3, sort: DESC) {
        edges {
          node {
            id
            title
            dateTime
            eventUrl
            eventHosts { name }
            featuredEventPhoto { highResUrl }
          }
        }
      }
    }
  }
  """

  @decorate cacheable(
              cache: ElixirMvdWebsite.Cache,
              key: "meetup:events",
              ttl: :timer.minutes(30),
              match: &match?({:ok, _}, &1)
            )
  def fetch_events do
    case Req.post(@api_url, json: %{query: @query}) do
      {:ok, %{body: %{"data" => %{"groupByUrlname" => group}}}} ->
        upcoming_meetup = parse_upcoming(group["upcoming"])
        past_meetups = parse_past(group["past"])
        {:ok, %{upcoming_meetup: upcoming_meetup, past_meetups: past_meetups}}

      {:ok, %{body: body}} ->
        {:error, {:bad_response, body}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp parse_upcoming(%{"edges" => [%{"node" => node} | _]}) do
    speaker = node["speakerDetails"]

    %{
      id: node["id"],
      type: "CHARLA",
      title: node["title"],
      description: strip_markdown(node["description"]),
      speaker_name: speaker && speaker["name"],
      speaker_role: nil,
      speaker_photo: speaker && get_in(speaker, ["photo", "highResUrl"]),
      speaker_avatar: nil,
      event_photo:
        get_in(node, ["featuredEventPhoto", "highResUrl"]) || "/images/meetup-placeholder.webp",
      event_name: "Elixir Montevideo Meetup",
      hosted_by: host_name(node["eventHosts"]),
      date: format_date(node["dateTime"]),
      time: format_time(node["dateTime"]),
      venue_name: get_in(node, ["venue", "name"]),
      venue_address: get_in(node, ["venue", "address"]),
      register_url: node["eventUrl"] || "#",
      details_url: node["eventUrl"] || "#"
    }
  end

  defp parse_upcoming(_), do: nil

  defp parse_past(%{"edges" => edges}) do
    Enum.map(edges, fn %{"node" => %{"id" => id} = node} ->
      img_url = get_in(node, ["featuredEventPhoto", "highResUrl"])

      %{
        id: id,
        title: past_event_title(id, node["title"]),
        hosted_by: host_name(node["eventHosts"]),
        date: format_date(node["dateTime"]),
        photo: past_event_img(id, img_url),
        url: node["eventUrl"] || "#"
      }
    end)
  end

  defp parse_past(_), do: []

  defp past_event_title("314768800", _), do: "Software entrop-ia? - Ocelot Intro"

  defp past_event_title("313600901", _),
    do: "Background jobs con Oban en el mundo real - AI features that actually help users"

  defp past_event_title(_, title), do: title

  defp past_event_img("314768800", _), do: "/images/meetup-may-2026.png"
  defp past_event_img("314037910", _), do: "/images/owu-unplugged.png"
  defp past_event_img("313600901", _), do: "/images/meetup-march-2026.png"
  defp past_event_img(_, img), do: img

  defp host_name([%{"name" => name} | _]), do: name
  defp host_name(_), do: nil

  defp strip_markdown(nil), do: nil

  defp strip_markdown(text) do
    text
    |> String.replace(~r/\*\*(.+?)\*\*/, "\\1")
    |> String.replace(~r/\*(.+?)\*/, "\\1")
    |> String.replace(~r/#{"\n"}{2,}/, " ")
    |> String.replace("\n", " ")
    |> String.trim()
  end

  defp format_date(nil), do: nil

  defp format_date(datetime_str) do
    case DateTime.from_iso8601(datetime_str) do
      {:ok, dt, offset_seconds} ->
        local = DateTime.add(dt, offset_seconds, :second)
        "#{local.day} de #{month_name(local.month)}, #{local.year}"

      _ ->
        datetime_str
    end
  end

  defp format_time(nil), do: nil

  defp format_time(datetime_str) do
    case DateTime.from_iso8601(datetime_str) do
      {:ok, dt, offset_seconds} ->
        local = DateTime.add(dt, offset_seconds, :second)
        hour = String.pad_leading(Integer.to_string(local.hour), 2, "0")
        minute = String.pad_leading(Integer.to_string(local.minute), 2, "0")
        "#{hour}:#{minute} hs"

      _ ->
        nil
    end
  end

  defp month_name(1), do: "enero"
  defp month_name(2), do: "febrero"
  defp month_name(3), do: "marzo"
  defp month_name(4), do: "abril"
  defp month_name(5), do: "mayo"
  defp month_name(6), do: "junio"
  defp month_name(7), do: "julio"
  defp month_name(8), do: "agosto"
  defp month_name(9), do: "septiembre"
  defp month_name(10), do: "octubre"
  defp month_name(11), do: "noviembre"
  defp month_name(12), do: "diciembre"
end

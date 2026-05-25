defmodule ElixirMvdWebsite.Repo do
  use Ecto.Repo,
    otp_app: :elixir_mvd_website,
    adapter: Ecto.Adapters.Postgres
end

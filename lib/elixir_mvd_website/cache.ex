defmodule ElixirMvdWebsite.Cache do
  use Nebulex.Cache,
    otp_app: :elixir_mvd_website,
    adapter: Nebulex.Adapters.Local
end

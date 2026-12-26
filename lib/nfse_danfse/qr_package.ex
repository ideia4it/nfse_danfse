defmodule NfseDanfse.QrPackage do
  @moduledoc false

  @template_path Path.expand("../../priv/danfse.typ", __DIR__)
  @external_resource @template_path
  @import_line ~r/^#import "@preview\/.*$/m |> Regex.run(File.read!(@template_path)) |> hd()

  @doc """
  Baixa o pacote do QR Code para o cache do Typst, uma vez por VM.

  O Typst considera o pacote guardado assim que a pasta dele existe, mesmo com o download pela
  metade: sem a trava, notas renderizadas ao mesmo tempo com o cache vazio falham.
  """
  @spec fetch() :: :ok | {:error, String.t()}
  def fetch do
    if :persistent_term.get(__MODULE__, false),
      do: :ok,
      else: :global.trans({__MODULE__, self()}, &download/0, [node()])
  end

  defp download do
    with {:ok, _pdf} <- Typst.render_to_pdf(@import_line),
         do: :persistent_term.put(__MODULE__, true)
  end
end

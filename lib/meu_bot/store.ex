defmodule MeuBot.Store do
  @moduledoc """
  Módulo responsável pela persistência local em JSON.
  """

  @store_file "store.json"

  def add(user_id, text, datetime) do
    File.mkdir_p!("data")

    user_key = to_string(user_id)

    note = %{
      "texto" => text,
      "criado_em" => datetime
    }

    data = load_all()
    current_notes = Map.get(data, user_key, [])
    updated_data = Map.put(data, user_key, [note | current_notes])

    save_all(updated_data)
    :ok
  end

  def list(user_id) do
    user_key = to_string(user_id)

    notes =
      load_all()
      |> Map.get(user_key, [])

    if Enum.empty?(notes) do
      "Você ainda não possui lembretes salvos."
    else
      notes_text =
        notes
        |> Enum.with_index(1)
        |> Enum.map(fn {note, index} ->
          "#{index}. #{note["texto"]} — #{note["criado_em"]}"
        end)
        |> Enum.join("\n")

      "📌 Seus lembretes:\n\n#{notes_text}"
    end
  end

  defp load_all do
    case File.read(@store_file) do
      {:ok, content} ->
        case Jason.decode(content) do
          {:ok, data} when is_map(data) -> data
          _ -> %{}
        end

      {:error, _reason} ->
        %{}
    end
  end

  defp save_all(data) do
    File.write!(@store_file, Jason.encode!(data, pretty: true))
  end
end

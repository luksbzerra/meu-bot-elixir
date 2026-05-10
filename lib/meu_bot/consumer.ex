defmodule MeuBot.Consumer do
  use Nostrum.Consumer

  alias Nostrum.Api.Message

  @store_file "anotacoes.json"

  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    bot? = Map.get(msg.author, :bot, false)
    content = String.trim(msg.content || "")

    if !bot? and String.starts_with?(content, "!") do
      resposta =
        cond do
          content == "!help" ->
            help()

          content == "!piada" ->
            buscar_piada()

          String.starts_with?(content, "!cep ") ->
            cep = String.replace(content, "!cep ", "")
            buscar_cep(cep)

          String.starts_with?(content, "!traduz ") ->
            traduzir(content)

          String.starts_with?(content, "!anotar ") ->
            texto = String.replace(content, "!anotar ", "")
            salvar_anotacao(texto)

          content == "!anotacoes" ->
            listar_anotacoes()

          String.starts_with?(content, "!filme ") ->
            filme = String.replace(content, "!filme ", "")
            buscar_filme(filme)

          true ->
            "❌ Comando não reconhecido. Use `!help`."
        end

      Message.create(msg.channel_id, resposta)
    end
  end

  def handle_event(_event), do: :noop

  defp help do
    """
    📌 Comandos disponíveis:

    `!piada`
    `!cep 60165121`
    `!traduz hello pt`
    `!anotar estudar elixir`
    `!anotacoes`
    `!filme interstellar`
    """
  end

  defp buscar_piada do
  url = "https://official-joke-api.appspot.com/random_joke"

  case HTTPoison.get(url) do
    {:ok, %{body: body}} ->
      data = Jason.decode!(body)

      setup = data["setup"]
      punchline = data["punchline"]

      """
      😂 Piada:

      #{setup}

      #{punchline}
      """

    _ ->
      "❌ Erro ao buscar piada."
  end
end

  defp buscar_cep(cep) do
    cep_limpo = String.replace(cep, ~r/[^0-9]/, "")
    url = "https://viacep.com.br/ws/#{cep_limpo}/json/"

    case HTTPoison.get(url) do
      {:ok, %{body: body}} ->
        data = Jason.decode!(body)

        if data["erro"] do
          "❌ CEP não encontrado."
        else
          """
          📍 Resultado do CEP #{cep_limpo}:

          Logradouro: #{data["logradouro"]}
          Bairro: #{data["bairro"]}
          Cidade: #{data["localidade"]}
          Estado: #{data["uf"]}
          """
        end

      _ ->
        "❌ Erro ao consultar CEP."
    end
  end

  defp traduzir(content) do
    partes = String.split(content)

    case partes do
      ["!traduz", texto, idioma] ->
        texto_url = URI.encode(texto)
        idioma = String.downcase(idioma)

        url =
          "https://api.mymemory.translated.net/get?q=#{texto_url}&langpair=en|#{idioma}"

        case HTTPoison.get(url) do
          {:ok, %{body: body}} ->
            data = Jason.decode!(body)
            traducao = get_in(data, ["responseData", "translatedText"])

            "🌐 Tradução: #{traducao}"

          _ ->
            "❌ Erro ao traduzir."
        end

      _ ->
        "❌ Use assim: `!traduz hello pt`"
    end
  end

  defp salvar_anotacao(texto) do
    anotacoes = carregar_anotacoes()
    nova_lista = anotacoes ++ [texto]

    File.write!(@store_file, Jason.encode!(nova_lista, pretty: true))

    "📝 Anotação salva: #{texto}"
  end

  defp listar_anotacoes do
    anotacoes = carregar_anotacoes()

    case anotacoes do
      [] ->
        "📭 Nenhuma anotação salva."

      lista ->
        itens =
          lista
          |> Enum.with_index(1)
          |> Enum.map(fn {texto, index} -> "#{index}. #{texto}" end)
          |> Enum.join("\n")

        "📒 Suas anotações:\n\n#{itens}"
    end
  end

  defp carregar_anotacoes do
    case File.read(@store_file) do
      {:ok, body} ->
        Jason.decode!(body)

      _ ->
        []
    end
  end

  defp buscar_filme(filme) do
    filme_url = URI.encode(filme)

    # API 1: TVMaze busca dados do filme/série
    tvmaze_url = "https://api.tvmaze.com/search/shows?q=#{filme_url}"

    case HTTPoison.get(tvmaze_url) do
      {:ok, %{body: body}} ->
        resultados = Jason.decode!(body)

        case resultados do
          [%{"show" => show} | _] ->
            titulo = show["name"]
            ano = extrair_ano(show["premiered"])
            resumo = limpar_html(show["summary"] || "Sem resumo disponível.")

            # API 2: Open Library busca obras relacionadas usando o título da API 1
            open_library_url =
              "https://openlibrary.org/search.json?title=#{URI.encode(titulo)}&limit=1"

            livro_info =
              case HTTPoison.get(open_library_url) do
                {:ok, %{body: livro_body}} ->
                  livro_data = Jason.decode!(livro_body)
                  docs = livro_data["docs"] || []

                  case docs do
                    [doc | _] ->
                      autor =
                        doc["author_name"]
                        |> case do
                          [a | _] -> a
                          _ -> "Autor não encontrado"
                        end

                      "📚 Obra relacionada encontrada na OpenLibrary: #{doc["title"]} — #{autor}"

                    _ ->
                      "📚 Nenhuma obra relacionada encontrada na OpenLibrary."
                  end

                _ ->
                  "📚 Não foi possível consultar a OpenLibrary."
              end

            """
            🎬 Resultado encontrado:

            Título: #{titulo}
            Ano: #{ano}
            Nota média: #{show["rating"]["average"] || "sem nota"}

            Resumo:
            #{String.slice(resumo, 0, 500)}

            #{livro_info}
            """

          _ ->
            "❌ Filme/série não encontrado."
        end

      _ ->
        "❌ Erro ao consultar filme/série."
    end
  end

  defp extrair_ano(nil), do: "não informado"

  defp extrair_ano(data) do
    data
    |> String.split("-")
    |> List.first()
  end

  defp limpar_html(texto) do
    texto
    |> String.replace(~r/<[^>]*>/, "")
  end
end
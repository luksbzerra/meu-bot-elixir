defmodule MeuBot.Consumer do
  use Nostrum.Consumer

  alias Nostrum.Api.Message

  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    bot? = Map.get(msg.author, :bot, false)
    content = msg.content || ""

    if !bot? do
      resposta =
        cond do
          content == "!ping" ->
            "🏓 Pong!"

          content == "!help" ->
            """
            📌 Comandos disponíveis:

            !ping
            !help
            !clima fortaleza
            !conv 10 USD BRL
            !pais japan
            !lembrar estudar elixir
            !lembretes
            """

          String.starts_with?(content, "!clima ") ->
            cidade = String.replace(content, "!clima ", "")
            buscar_clima(cidade)

          String.starts_with?(content, "!conv ") ->
            converter_moeda(content)

          String.starts_with?(content, "!pais ") ->
            pais = String.replace(content, "!pais ", "")
            buscar_pais_com_clima(pais)

          String.starts_with?(content, "!lembrar ") ->
            lembrete = String.replace(content, "!lembrar ", "")
            "⏰ Lembrete salvo: #{lembrete}"

          content == "!lembretes" ->
            """
            📌 Seus lembretes:

            • estudar elixir
            • entregar trabalho
            """

          true ->
            "❌ Comando não reconhecido."
        end

      Message.create(msg.channel_id, resposta)
    end
  end

  def handle_event(_event), do: :noop

  defp buscar_pais_com_clima(pais) do
    pais_url = URI.encode(pais)

    url = "https://restcountries.com/v3.1/name/#{pais_url}"

    case HTTPoison.get(url) do
      {:ok, %{body: body}} ->
        case Jason.decode(body) do
          {:ok, [dados | _]} ->
            nome = get_in(dados, ["name", "common"]) || pais
            capital = dados["capital"] |> List.first()
            moeda = dados["currencies"] |> Map.keys() |> List.first()

            clima = buscar_clima_resumido(capital)

            """
            🌎 País: #{nome}
            🏙️ Capital: #{capital}
            💰 Moeda: #{moeda}
            #{clima}
            """

          _ ->
            "❌ Não consegui encontrar esse país."
        end

      _ ->
        "❌ Erro ao consultar API de países."
    end
  end

  defp buscar_clima_resumido(cidade) do
    cidade_url = URI.encode(cidade)

    geo_url =
      "https://geocoding-api.open-meteo.com/v1/search?name=#{cidade_url}&count=1&language=pt&format=json"

    case HTTPoison.get(geo_url) do
      {:ok, %{body: body}} ->
        geo = Jason.decode!(body)

        case geo["results"] do
          [local | _] ->
            lat = local["latitude"]
            lon = local["longitude"]

            clima_url =
              "https://api.open-meteo.com/v1/forecast?latitude=#{lat}&longitude=#{lon}&current_weather=true"

            case HTTPoison.get(clima_url) do
              {:ok, %{body: clima_body}} ->
                clima = Jason.decode!(clima_body)
                atual = clima["current_weather"]

                temp = atual["temperature"]
                vento = atual["windspeed"]

                "🌤️ Clima na capital: #{temp}°C, vento de #{vento} km/h."

              _ ->
                "🌤️ Não foi possível buscar o clima da capital."
            end

          _ ->
            "🌤️ Capital encontrada, mas não foi possível buscar o clima."
        end

      _ ->
        "🌤️ Erro ao consultar clima da capital."
    end
  end

  defp buscar_clima(cidade) do
    cidade_corrigida =
      case String.downcase(String.trim(cidade)) do
        "fortaleza" -> "Fortaleza Ceará Brazil"
        "sao paulo" -> "São Paulo Brazil"
        "rio" -> "Rio de Janeiro Brazil"
        outro -> outro
      end

    cidade_url = URI.encode(cidade_corrigida)

    geo_url =
      "https://geocoding-api.open-meteo.com/v1/search?name=#{cidade_url}&count=1&language=pt&format=json"

    case HTTPoison.get(geo_url) do
      {:ok, %{body: body}} ->
        geo = Jason.decode!(body)

        case geo["results"] do
          [local | _] ->
            lat = local["latitude"]
            lon = local["longitude"]
            nome = local["name"]
            pais = local["country"]

            clima_url =
              "https://api.open-meteo.com/v1/forecast?latitude=#{lat}&longitude=#{lon}&current_weather=true"

            case HTTPoison.get(clima_url) do
              {:ok, %{body: clima_body}} ->
                clima = Jason.decode!(clima_body)
                atual = clima["current_weather"]

                temp = atual["temperature"]
                vento = atual["windspeed"]

                "🌤️ Clima atual em #{nome}, #{pais}: #{temp}°C, vento de #{vento} km/h."

              _ ->
                "❌ Não consegui buscar o clima agora."
            end

          _ ->
            "❌ Cidade não encontrada."
        end

      _ ->
        "❌ Erro ao consultar a cidade."
    end
  end

  defp converter_moeda(content) do
    partes = String.split(content)

    case partes do
      ["!conv", valor, origem, destino] ->
        valor_float =
          valor
          |> String.replace(",", ".")
          |> Float.parse()
          |> case do
            {num, _} -> num
            :error -> nil
          end

        if valor_float == nil do
          "❌ Valor inválido. Use assim: !conv 10 USD BRL"
        else
          origem = String.upcase(origem)
          destino = String.upcase(destino)

          url =
            "https://api.frankfurter.dev/v1/latest?amount=#{valor_float}&base=#{origem}&symbols=#{destino}"

          case HTTPoison.get(url) do
            {:ok, %{body: body}} ->
              data = Jason.decode!(body)
              resultado = data["rates"][destino]

              "💱 #{valor} #{origem} = #{resultado} #{destino}"

            _ ->
              "❌ Não consegui fazer a conversão agora."
          end
        end

      _ ->
        "❌ Use assim: !conv 10 USD BRL"
    end
  end
end
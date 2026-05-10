defmodule MeuBot.Commands do
  alias MeuBot.ApiClient
  alias MeuBot.Store

  def handle(content, user_id) do
    content
    |> String.trim()
    |> String.trim_leading("!")
    |> split_command()
    |> dispatch(user_id)
  end

  defp dispatch(["ping"], _user_id) do
    case ApiClient.github_zen() do
      {:ok, zen} -> "🏓 Pong!\nFrase da API GitHub Zen: #{zen}"
      {:error, reason} -> "Não consegui acessar a API do ping. Erro: #{reason}"
    end
  end

  defp dispatch(["clima", city], _user_id) do
    case ApiClient.weather(city) do
      {:ok, info} ->
        """
        🌤️ Clima em #{city}

        Temperatura: #{info.temp}°C
        Sensação térmica: #{info.feels_like}°C
        Umidade: #{info.humidity}%
        Condição: #{info.description}
        """

      {:error, reason} ->
        "Não consegui consultar o clima. Erro: #{reason}"
    end
  end

  defp dispatch(["cep", cep], _user_id) do
    case ApiClient.cep(cep) do
      {:ok, data} ->
        """
        📍 Consulta de CEP

        CEP: #{data["cep"]}
        Rua: #{data["logradouro"]}
        Bairro: #{data["bairro"]}
        Cidade: #{data["localidade"]} - #{data["uf"]}
        """

      {:error, reason} ->
        "Não consegui consultar o CEP. Erro: #{reason}"
    end
  end

  defp dispatch(["conv", amount, from, to], _user_id) do
    case Float.parse(String.replace(amount, ",", ".")) do
      {value, ""} ->
        case ApiClient.convert(value, String.upcase(from), String.upcase(to)) do
          {:ok, result} -> "💱 #{amount} #{String.upcase(from)} = #{result} #{String.upcase(to)}"
          {:error, reason} -> "Não consegui converter a moeda. Erro: #{reason}"
        end

      _ ->
        "Formato inválido. Use: !conv 100 USD BRL"
    end
  end

  defp dispatch(["traduz", target | text_parts], _user_id) when length(text_parts) > 0 do
    text = Enum.join(text_parts, " ")

    case ApiClient.translate(text, target) do
      {:ok, translated} ->
        """
        🌎 Tradução para #{target}

        Original: #{text}
        Tradução: #{translated}
        """

      {:error, reason} ->
        "Não consegui traduzir. Erro: #{reason}"
    end
  end

  defp dispatch(["lembrar" | text_parts], user_id) do
    text = Enum.join(text_parts, " ") |> String.trim()

    if text == "" do
      Store.list(user_id)
    else
      case ApiClient.now() do
        {:ok, datetime} ->
          Store.add(user_id, text, datetime)
          "📝 Anotado! Vou lembrar disso:\n#{text}\n\nRegistrado em: #{datetime}"

        {:error, _reason} ->
          Store.add(user_id, text, "sem data")
          "📝 Anotado! Vou lembrar disso:\n#{text}"
      end
    end
  end

  defp dispatch(["curiosidade" | city_parts], _user_id) when length(city_parts) > 0 do
    city = Enum.join(city_parts, " ")

    case ApiClient.curiosity(city) do
      {:ok, result} ->
        """
        🧠 Curiosidade sobre #{city}

        Local encontrado: #{result.place}
        Página próxima na Wikipédia: #{result.title}
        Link: #{result.url}
        """

      {:error, reason} ->
        "Não consegui gerar a curiosidade. Erro: #{reason}"
    end
  end

  defp dispatch(["help"], _user_id) do
    """
    🤖 Comandos disponíveis:

    !ping
    !clima <cidade>
    !cep <cep>
    !conv <valor> <moeda_origem> <moeda_destino>
    !traduz <idioma_destino> <texto>
    !lembrar <texto>
    !lembrar
    !curiosidade <cidade>
    """
  end

  defp dispatch(_other, _user_id) do
    "Comando inválido. Digite !help para ver os comandos disponíveis."
  end

  defp split_command(input) do
    Regex.scan(~r/"([^"]*)"|(\S+)/, input)
    |> Enum.map(fn
      [_, quoted, ""] -> quoted
      [_, "", word] -> word
      [_, quoted] -> quoted
      [word] -> word
    end)
  end
end

defmodule MeuBot.ApiClient do
  @moduledoc """
  Módulo responsável por consumir APIs REST externas.
  Cada comando usa uma API diferente, conforme solicitado no trabalho.
  """

  def github_zen do
    get_text("https://api.github.com/zen")
  end

  def weather(city) do
    url = "https://wttr.in/#{URI.encode(city)}?format=j1&lang=pt"

    with {:ok, json} <- get_json(url),
         [current | _] <- json["current_condition"] do
      {:ok,
       %{
         temp: current["temp_C"],
         feels_like: current["FeelsLikeC"],
         humidity: current["humidity"],
         description: get_in(current, ["lang_pt", Access.at(0), "value"]) || get_in(current, ["weatherDesc", Access.at(0), "value"])
       }}
    else
      _ -> {:error, "resposta inesperada da API de clima"}
    end
  end

  def cep(cep) do
    clean_cep = String.replace(cep, ~r/\D/, "")
    url = "https://viacep.com.br/ws/#{clean_cep}/json/"

    case get_json(url) do
      {:ok, %{"erro" => true}} -> {:error, "CEP não encontrado"}
      {:ok, data} -> {:ok, data}
      {:error, reason} -> {:error, reason}
    end
  end

  def convert(amount, from, to) do
    query = URI.encode_query(%{amount: amount, from: from, to: to})
    url = "https://api.frankfurter.app/latest?#{query}"

    with {:ok, data} <- get_json(url),
         rates when is_map(rates) <- data["rates"],
         result when not is_nil(result) <- rates[to] do
      {:ok, result}
    else
      _ -> {:error, "não foi possível converter as moedas"}
    end
  end

  def translate(text, target_lang) do
    query = URI.encode_query(%{
      "q" => text,
      "langpair" => "pt|#{target_lang}"
    })

    url = "https://api.mymemory.translated.net/get?#{query}"

    with {:ok, data} <- get_json(url),
         translated when is_binary(translated) <- get_in(data, ["responseData", "translatedText"]) do
      {:ok, translated}
    else
      _ -> {:error, "resposta inesperada da API de tradução"}
    end
  end

  def now do
    url = "https://worldtimeapi.org/api/timezone/America/Fortaleza"

    with {:ok, data} <- get_json(url),
         datetime when is_binary(datetime) <- data["datetime"] do
      {:ok, datetime}
    else
      _ -> {:error, "não foi possível obter a data/hora"}
    end
  end

  def curiosity(city) do
    with {:ok, place} <- geocode_city(city),
         {:ok, wiki} <- wikipedia_nearby(place.lat, place.lon) do
      {:ok,
       %{
         place: place.display_name,
         title: wiki.title,
         url: "https://pt.wikipedia.org/?curid=#{wiki.pageid}"
       }}
    end
  end

  defp geocode_city(city) do
    query = URI.encode_query(%{q: city, format: "json", limit: 1})
    url = "https://nominatim.openstreetmap.org/search?#{query}"
    headers = [{"User-Agent", "MeuBotElixir/1.0 trabalho acadêmico"}]

    with {:ok, data} <- get_json(url, headers),
         [first | _] <- data do
      {:ok,
       %{
         lat: first["lat"],
         lon: first["lon"],
         display_name: first["display_name"]
       }}
    else
      _ -> {:error, "cidade não encontrada"}
    end
  end

  defp wikipedia_nearby(lat, lon) do
    query =
      URI.encode_query(%{
        action: "query",
        list: "geosearch",
        gscoord: "#{lat}|#{lon}",
        gsradius: 10_000,
        gslimit: 1,
        format: "json"
      })

    url = "https://pt.wikipedia.org/w/api.php?#{query}"

    with {:ok, data} <- get_json(url),
         [page | _] <- get_in(data, ["query", "geosearch"]) do
      {:ok, %{title: page["title"], pageid: page["pageid"]}}
    else
      _ -> {:error, "nenhuma página próxima encontrada na Wikipédia"}
    end
  end

  defp get_json(url, headers \\ []) do
    case HTTPoison.get(url, headers, recv_timeout: 15_000) do
      {:ok, %{status_code: status, body: body}} when status in 200..299 ->
        Jason.decode(body)

      {:ok, %{status_code: status}} ->
        {:error, "API retornou status #{status}"}

      {:error, reason} ->
        {:error, inspect(reason)}
    end
  end

  defp get_text(url) do
    case HTTPoison.get(url, [], recv_timeout: 15_000) do
      {:ok, %{status_code: status, body: body}} when status in 200..299 ->
        {:ok, String.trim(body)}

      {:ok, %{status_code: status}} ->
        {:error, "API retornou status #{status}"}

      {:error, reason} ->
        {:error, inspect(reason)}
    end
  end
end

# MeuBot Discord - Elixir

Bot para Discord desenvolvido em Elixir utilizando o framework Nostrum.

## Funcionalidades

O bot implementa os seguintes comandos:

| Comando                            | Descrição                                      |
| ---------------------------------- | ---------------------------------------------- |
| `!ping`                            | Responde com Pong                              |
| `!help`                            | Lista os comandos disponíveis                  |
| `!clima <cidade>`                  | Consulta clima real utilizando Open-Meteo API  |
| `!conv <valor> <origem> <destino>` | Conversão monetária utilizando Frankfurter API |
| `!pais <pais>`                     | Combina RestCountries API + Open-Meteo API     |
| `!lembrar <texto>`                 | Salva lembretes localmente                     |
| `!lembretes`                       | Lista lembretes salvos                         |
| comandos inválidos                 | Tratamento de erros                            |

---

# Tecnologias Utilizadas

* Elixir
* Nostrum
* HTTPoison
* Jason
* Open-Meteo API
* Frankfurter API
* RestCountries API

---

# Estrutura do Projeto

```bash
lib/
├── meu_bot.ex
├── meu_bot/
│   ├── consumer.ex
│   ├── commands.ex
│   └── store.ex
```

---

# Executando o Projeto

## Instalar dependências

```bash
mix deps.get
```

## Configurar token do bot

### PowerShell

```powershell
$env:DISCORD_BOT_TOKEN="SEU_TOKEN_AQUI"
```

## Executar

```bash
mix run --no-halt
```

---

# Exemplos de Uso

```bash
!ping
```

```bash
!clima fortaleza
```

```bash
!conv 10 USD BRL
```

```bash
!pais japan
```

```bash
!lembrar estudar elixir
```

```bash
!lembretes
```

---

# Conceitos Aplicados

* Programação funcional
* Pattern matching
* Pipe operator
* Imutabilidade
* Persistência em JSON
* Consumo de APIs REST
* Organização modular
* Tratamento de erros

---

# Autor

Lucas Bezerra Alencar Araripe
2310237

# MeuBot Discord - Elixir

Bot para Discord desenvolvido em Elixir utilizando o framework Nostrum.

## Funcionalidades

O bot implementa os seguintes comandos:

| Comando                  | Descrição                                          |
| ------------------------ | -------------------------------------------------- |
| `!piada`                 | Retorna uma piada aleatória utilizando API externa |
| `!cep 60165121`          | Consulta informações de CEP utilizando ViaCEP      |
| `!traduz hello pt`       | Traduz textos utilizando MyMemory Translation API  |
| `!filme interstellar`    | Combina duas APIs (TVMaze + OpenLibrary)           |
| `!anotar estudar elixir` | Salva anotações localmente em JSON                 |
| `!anotacoes`             | Lista anotações persistidas                        |
| `!help`                  | Mostra os comandos disponíveis                     |
| comandos inválidos       | Tratamento de erros                                |

---

# Tecnologias Utilizadas

* Elixir
* Nostrum
* HTTPoison
* Jason
* ViaCEP API
* MyMemory Translation API
* TVMaze API
* OpenLibrary API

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
!piada
```

```bash
!cep 60165121
```

```bash
!traduz hello pt
```

```bash
!filme interstellar
```

```bash
!anotar estudar elixir
```

```bash
!anotacoes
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

# APIs Utilizadas

## ViaCEP

Consulta de endereços a partir de CEP.

## MyMemory Translation API

Tradução de textos.

## TVMaze API

Busca informações de filmes e séries.

## OpenLibrary API

Busca obras relacionadas utilizando resultado da TVMaze API.

---

# Autor

Lucas Bezerra Alencar Araripe
2310237

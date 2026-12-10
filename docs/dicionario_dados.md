# Dicionário de dados – Projeto Final Grupo 7 (Games)

Este documento descreve o fluxo do pipeline e as tabelas do banco final `dados/projeto.db`, que é criado pelo notebook `02_etl_sql.ipynb` a partir dos CSVs tratados no notebook `01_extracao_integracao.ipynb`. A tabela final usada na análise exploratória é a VIEW `vw_plataformas`; as outras tabelas são as que ela e o notebook `03_eda_visualizacao.ipynb` usam.

## Fluxo do pipeline

![Fluxo do pipeline](diagrama_pipeline.png)

1. **Fontes:** as duas páginas da Wikipédia são baixadas pelo `coleta_dados.py` e o `vgsales.csv` é baixado do Kaggle. Os três arquivos ficam em `dados/brutos/`.
2. **Notebook 01:** limpa as fontes, harmoniza as chaves de título e de plataforma, faz as junções (merge `left` e `inner`, `join` por índice e `concat`), valida cada uma e salva 6 CSVs em `dados/tratados/`.
3. **Notebook 02:** carrega os CSVs no SQLite, cria a VIEW `vw_plataformas`, roda as 10 consultas (também em `sql/consultas.sql`) e confere um resultado com Pandas.
4. **Notebook 03:** lê o banco, responde às 5 perguntas, gera os gráficos em `figuras/` e o painel final.
5. **Comunicação:** os gráficos do painel vão para o resumo executivo, os slides e o vídeo do pitch.

## Fontes

| Fonte | Papel | Link | Data da coleta | Formato |
|---|---|---|---|---|
| Wikipédia – List of best-selling video games | principal | https://en.wikipedia.org/wiki/List_of_best-selling_video_games | 03/12/2026 | HTML |
| Wikipédia – List of best-selling game consoles | nova 1 | https://en.wikipedia.org/wiki/List_of_best-selling_game_consoles | 03/12/2026 | HTML |
| Kaggle – Video Game Sales (gregorut), dados do VGChartz | nova 2 (outro publicador) | https://www.kaggle.com/datasets/gregorut/videogamesales | 03/12/2026 | CSV |

## `vw_plataformas` (VIEW final, 27 linhas)

Uma linha por console que tem vendas de jogos no Kaggle. É a tabela final que alimenta a EDA e os gráficos. Junta `dim_plataforma` com `fato_vendas_kaggle` pela coluna `plataforma`.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `plataforma` | TEXT | `dim_plataforma` | Nome padronizado do console (chave de plataforma), ex.: `PlayStation 2`, `Wii` |
| `fabricante` | TEXT | `dim_plataforma` (Wikipédia consoles, coluna *Company*) | Empresa que fabrica o console, ex.: `Nintendo`, `Sony`, `Microsoft` |
| `tipo` | TEXT | `dim_plataforma` (Wikipédia consoles, coluna *Type*) | Tipo do console: `Home`, `Handheld`, `Hybrid`, `Dedicated` ou `VR headset` |
| `ano_lancamento` | INTEGER | `dim_plataforma` | Ano de lançamento do console |
| `unidades_mi` | REAL | `dim_plataforma` | Unidades vendidas do console, em milhões |
| `ainda_a_venda` | INTEGER | `dim_plataforma` | 1 se o console ainda está à venda, 0 se não |
| `jogos_registrados` | INTEGER | calculada (`COUNT(*)` em `fato_vendas_kaggle`) | Quantidade de registros de jogos daquele console no Kaggle |
| `vendas_jogos_mi` | REAL | calculada (`SUM(vendas_global_mi)`) | Vendas globais de jogos do console, em milhões de cópias |
| `vendas_na_mi` | REAL | calculada (`SUM(vendas_na_mi)`) | Vendas de jogos na América do Norte, em milhões de cópias |
| `vendas_eu_mi` | REAL | calculada (`SUM(vendas_eu_mi)`) | Vendas de jogos na Europa, em milhões de cópias |
| `vendas_jp_mi` | REAL | calculada (`SUM(vendas_jp_mi)`) | Vendas de jogos no Japão, em milhões de cópias |
| `vendas_outras_mi` | REAL | calculada (`SUM(vendas_outras_mi)`) | Vendas de jogos no resto do mundo, em milhões de cópias |
| `jogos_por_console` | REAL | calculada (`vendas_jogos_mi / unidades_mi`) | Cópias de jogos vendidas para cada console vendido |
| `primeiro_ano_kaggle` | INTEGER | calculada (`MIN(ano)`) | Ano do jogo mais antigo do console no Kaggle |
| `ultimo_ano_kaggle` | INTEGER | calculada (`MAX(ano)`) | Ano do jogo mais recente do console no Kaggle |

## `fato_vendas_kaggle` (16.598 linhas)

Tabela fato com as vendas do Kaggle. Uma linha por jogo × plataforma. Vem do arquivo `dados/tratados/vendas_kaggle.csv`.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `posicao_kaggle` | INTEGER | Kaggle, coluna *Rank* | Posição do registro no ranking do Kaggle |
| `titulo` | TEXT | Kaggle, coluna *Name* | Nome do jogo, sem espaços sobrando |
| `plataforma_codigo` | TEXT | Kaggle, coluna *Platform* | Código original da plataforma, ex.: `X360`, `PS2`, `GEN` |
| `ano` | INTEGER | Kaggle, coluna *Year* | Ano de lançamento. 272 nulos (271 da fonte e 1 ano 2020 corrigido para nulo) |
| `genero` | TEXT | Kaggle, coluna *Genre* | Gênero do jogo, ex.: `Action`, `Sports`, `Role-Playing` |
| `publicadora` | TEXT | Kaggle, coluna *Publisher* | Editora. Os 58 nulos viraram `Unknown` (261 no total) |
| `vendas_na_mi` | REAL | Kaggle, coluna *NA_Sales* | Vendas na América do Norte, em milhões de cópias |
| `vendas_eu_mi` | REAL | Kaggle, coluna *EU_Sales* | Vendas na Europa, em milhões de cópias |
| `vendas_jp_mi` | REAL | Kaggle, coluna *JP_Sales* | Vendas no Japão, em milhões de cópias |
| `vendas_outras_mi` | REAL | Kaggle, coluna *Other_Sales* | Vendas no resto do mundo, em milhões de cópias |
| `vendas_global_mi` | REAL | Kaggle, coluna *Global_Sales* | Vendas globais, em milhões de cópias |
| `plataforma` | TEXT | calculada no notebook 01 | Nome padronizado da plataforma (ex.: `X360` → `Xbox 360`). Chave de junção com `dim_plataforma` |
| `chave_titulo` | TEXT | calculada no notebook 01 | Título sem acentos, em minúsculas e só com letras e números, com os ajustes de versões agrupadas. Chave de junção com a Wikipédia |

## `dim_plataforma` (59 linhas)

Tabela de dimensão com os consoles mais vendidos. Vem do arquivo `dados/tratados/consoles.csv`.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `plataforma` | TEXT | calculada no notebook 01 | Nome padronizado do console, igual ao usado no Kaggle (ex.: `Family Computer/Nintendo Entertainment System` → `NES`). Chave primária |
| `plataforma_original` | TEXT | Wikipédia consoles, coluna *Platform* | Nome do console como está na Wikipédia, sem notas e sem o símbolo `#` |
| `tipo` | TEXT | Wikipédia consoles, coluna *Type* | Tipo do console: `Home`, `Handheld`, `Hybrid`, `Dedicated` ou `VR headset` |
| `fabricante` | TEXT | Wikipédia consoles, coluna *Company* | Empresa que fabrica o console |
| `ainda_a_venda` | INTEGER | calculada (símbolo `#` na coluna *Platform*) | 1 se o console ainda está à venda, 0 se não |
| `unidades_valor_minimo` | INTEGER | calculada (símbolo `>` na coluna *Units sold*) | 1 se a fonte só informa um valor mínimo de unidades, 0 se não |
| `unidades_mi` | REAL | Wikipédia consoles, coluna *Units sold* | Unidades vendidas, em milhões (texto como "160 million" convertido para número) |
| `ano_lancamento` | INTEGER | Wikipédia consoles, coluna *Released* | Primeiro ano de lançamento |

## `jogos_wikipedia` (50 linhas)

Fonte principal: os 50 jogos mais vendidos da história, com a limpeza do trabalho anterior. Vem do arquivo `dados/tratados/jogos_wikipedia.csv`.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `posicao` | INTEGER | Wikipédia jogos, coluna *Rank* | Posição no ranking, sem notas de rodapé. Posições repetidas são empates |
| `titulo` | TEXT | Wikipédia jogos, coluna *Title* | Nome do jogo, sem notas de rodapé e espaços invisíveis |
| `vendas_wiki_mi` | REAL | Wikipédia jogos, coluna *Sales (millions)* | Vendas informadas, em milhões de cópias |
| `franquia` | TEXT | Wikipédia jogos, coluna *Series* | Franquia do jogo. 7 nulos (jogos sem franquia) |
| `plataforma` | TEXT | Wikipédia jogos, coluna *Platform(s)* | Plataforma do jogo ou `Multi-platform`. Quando há mais de uma, vêm separadas por " / " |
| `ano` | INTEGER | Wikipédia jogos, coluna *Release year* | Ano de lançamento |
| `desenvolvedora` | TEXT | Wikipédia jogos, coluna *Developer(s)* | Estúdio que desenvolveu o jogo |
| `publicadora` | TEXT | Wikipédia jogos, coluna *Publisher(s)* | Editora do jogo |
| `chave_titulo` | TEXT | calculada no notebook 01 | Título padronizado, usado na junção com o Kaggle |

## `comparacao` (50 linhas)

Resultado da junção M1 (jogos da Wikipédia LEFT vendas do Kaggle agrupadas por título). Vem do arquivo `dados/tratados/jogos_comparados.csv`. Tem as 9 colunas de `jogos_wikipedia` e mais estas:

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `titulo_kaggle` | TEXT | Kaggle, coluna *Name* | Nome do jogo no Kaggle (a versão que mais vendeu). Nulo nos 22 jogos sem par |
| `vendas_kaggle_mi` | REAL | calculada (soma de *Global_Sales* por título) | Vendas do jogo no Kaggle somando todas as plataformas, em milhões de cópias. Nulo nos 22 jogos sem par |
| `plataformas_kaggle` | INTEGER | calculada (contagem de plataformas por título) | Em quantas plataformas o jogo aparece no Kaggle. Nulo nos 22 jogos sem par |
| `ano_kaggle` | INTEGER | calculada (menor *Year* por título) | Ano do primeiro lançamento do jogo no Kaggle. Nulo nos 22 jogos sem par |
| `publicadora_kaggle` | TEXT | Kaggle, coluna *Publisher* | Editora da versão que mais vendeu no Kaggle. Nulo nos 22 jogos sem par |
| `resultado_merge` | TEXT | calculada (coluna `_merge` do `indicator=True`) | `both` se o jogo existe nas duas fontes (28) e `left_only` se só existe na Wikipédia (22) |

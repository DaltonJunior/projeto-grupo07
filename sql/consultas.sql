-- Consultas do projeto - Grupo 7 (Games)
-- Banco: dados/projeto.db (SQLite), gerado pelo notebook 02_etl_sql.ipynb
-- Tabelas: dim_plataforma, fato_vendas_kaggle, jogos_wikipedia, comparacao
-- VIEW final: vw_plataformas (consulta 10), usada no notebook 03_eda_visualizacao.ipynb

-- Consulta 1 (qualidade de dados: chaves sem par)
-- Pergunta: quais plataformas do Kaggle não têm console correspondente na tabela de consoles,
-- e quantas vendas ficam sem par por causa disso?
SELECT v.plataforma,
       COUNT(*) AS registros_sem_console,
       ROUND(SUM(v.vendas_global_mi), 2) AS vendas_global_mi
FROM fato_vendas_kaggle AS v
LEFT JOIN dim_plataforma AS d ON d.plataforma = v.plataforma
WHERE d.plataforma IS NULL
GROUP BY v.plataforma
ORDER BY registros_sem_console DESC;

-- Consulta 2 (qualidade de dados: nulos)
-- Pergunta: quantos valores faltando ou desconhecidos existem nas colunas que já sabemos ter problema?
SELECT 'fato_vendas_kaggle' AS tabela, 'ano (nulo)' AS coluna,
       SUM(CASE WHEN ano IS NULL THEN 1 ELSE 0 END) AS qtd, COUNT(*) AS total_linhas
FROM fato_vendas_kaggle
UNION ALL
SELECT 'fato_vendas_kaggle', 'publicadora (Unknown)',
       SUM(CASE WHEN publicadora = 'Unknown' THEN 1 ELSE 0 END), COUNT(*)
FROM fato_vendas_kaggle
UNION ALL
SELECT 'jogos_wikipedia', 'franquia (nulo)',
       SUM(CASE WHEN franquia IS NULL THEN 1 ELSE 0 END), COUNT(*)
FROM jogos_wikipedia
UNION ALL
SELECT 'comparacao', 'vendas_kaggle_mi (nulo = jogo sem par no Kaggle)',
       SUM(CASE WHEN vendas_kaggle_mi IS NULL THEN 1 ELSE 0 END), COUNT(*)
FROM comparacao;

-- Consulta 3 (JOIN de 3 tabelas: comparacao x fato_vendas_kaggle x dim_plataforma)
-- Pergunta: para os jogos da Wikipédia que têm par no Kaggle, em quais plataformas e de quais
-- fabricantes o Kaggle registra vendas? (LEFT JOIN no console para não perder as vendas de PC)
SELECT c.posicao,
       c.titulo AS jogo_wikipedia,
       v.plataforma,
       COALESCE(d.fabricante, 'Sem console (PC)') AS fabricante,
       ROUND(SUM(v.vendas_global_mi), 2) AS vendas_kaggle_mi
FROM comparacao AS c
JOIN fato_vendas_kaggle AS v ON v.chave_titulo = c.chave_titulo
LEFT JOIN dim_plataforma AS d ON d.plataforma = v.plataforma
WHERE c.resultado_merge = 'both'
GROUP BY c.posicao, c.titulo, v.plataforma, d.fabricante
ORDER BY c.posicao, vendas_kaggle_mi DESC;

-- Consulta 4 (GROUP BY com HAVING)
-- Pergunta: quais editoras passam de 100 milhões de unidades vendidas no mundo, segundo o Kaggle?
SELECT publicadora,
       COUNT(*) AS registros,
       ROUND(SUM(vendas_global_mi), 2) AS vendas_global_mi
FROM fato_vendas_kaggle
GROUP BY publicadora
HAVING SUM(vendas_global_mi) > 100
ORDER BY vendas_global_mi DESC;

-- Consulta 5 (CASE WHEN)
-- Pergunta: como as vendas se dividem em faixas? Quantos registros são grandes sucessos e quantos vendem pouco?
SELECT CASE
         WHEN vendas_global_mi >= 20 THEN '1. 20 mi ou mais'
         WHEN vendas_global_mi >= 5  THEN '2. de 5 a menos de 20 mi'
         WHEN vendas_global_mi >= 1  THEN '3. de 1 a menos de 5 mi'
         WHEN vendas_global_mi >= 0.1 THEN '4. de 0,1 a menos de 1 mi'
         ELSE '5. menos de 0,1 mi'
       END AS faixa_vendas,
       COUNT(*) AS registros,
       ROUND(SUM(vendas_global_mi), 2) AS vendas_global_mi
FROM fato_vendas_kaggle
GROUP BY faixa_vendas
ORDER BY faixa_vendas;

-- Consulta 6 (CTE)
-- Pergunta: qual a participação de cada fabricante de console nas vendas de jogos do Kaggle?
WITH vendas_por_fabricante AS (
    SELECT d.fabricante,
           COUNT(*) AS registros,
           SUM(v.vendas_global_mi) AS vendas_mi
    FROM fato_vendas_kaggle AS v
    JOIN dim_plataforma AS d ON d.plataforma = v.plataforma
    GROUP BY d.fabricante
),
total AS (
    SELECT SUM(vendas_mi) AS total_mi FROM vendas_por_fabricante
)
SELECT f.fabricante,
       f.registros,
       ROUND(f.vendas_mi, 2) AS vendas_mi,
       ROUND(100.0 * f.vendas_mi / t.total_mi, 1) AS participacao_pct
FROM vendas_por_fabricante AS f
CROSS JOIN total AS t
ORDER BY f.vendas_mi DESC;

-- Consulta 7 (window function: RANK)
-- Pergunta: quais são as 3 editoras que mais vendem jogos em cada fabricante de console?
WITH editora_fabricante AS (
    SELECT d.fabricante,
           v.publicadora,
           SUM(v.vendas_global_mi) AS vendas_mi
    FROM fato_vendas_kaggle AS v
    JOIN dim_plataforma AS d ON d.plataforma = v.plataforma
    GROUP BY d.fabricante, v.publicadora
),
ranking AS (
    SELECT fabricante,
           publicadora,
           ROUND(vendas_mi, 2) AS vendas_mi,
           RANK() OVER (PARTITION BY fabricante ORDER BY vendas_mi DESC) AS posicao
    FROM editora_fabricante
)
SELECT fabricante, posicao, publicadora, vendas_mi
FROM ranking
WHERE posicao <= 3
  AND fabricante IN ('Nintendo', 'Sony', 'Microsoft', 'Sega')
ORDER BY fabricante, posicao;

-- Consulta 8 (window functions: LAG, soma acumulada e RANK)
-- Pergunta: como as vendas de jogos evoluíram ano a ano, e qual foi o ano de pico?
WITH por_ano AS (
    SELECT ano, SUM(vendas_global_mi) AS vendas_mi
    FROM fato_vendas_kaggle
    WHERE ano IS NOT NULL
    GROUP BY ano
)
SELECT ano,
       ROUND(vendas_mi, 2) AS vendas_mi,
       ROUND(vendas_mi - LAG(vendas_mi) OVER (ORDER BY ano), 2) AS variacao_mi,
       ROUND(SUM(vendas_mi) OVER (ORDER BY ano), 2) AS acumulado_mi,
       RANK() OVER (ORDER BY vendas_mi DESC) AS posicao
FROM por_ano
ORDER BY ano;

-- Consulta 9 (funções de texto: UPPER, TRIM, REPLACE)
-- Pergunta: existem editoras escritas de formas diferentes por causa das filiais regionais?
-- Quanto elas vendem quando juntamos as grafias?
WITH editoras AS (
    SELECT publicadora,
           UPPER(TRIM(REPLACE(REPLACE(REPLACE(publicadora, ' Europe', ''), ' America', ''), ' Japan', ''))) AS editora_padronizada,
           SUM(vendas_global_mi) AS vendas_mi
    FROM fato_vendas_kaggle
    GROUP BY publicadora
)
SELECT editora_padronizada,
       COUNT(*) AS grafias,
       GROUP_CONCAT(publicadora, ' | ') AS grafias_originais,
       ROUND(SUM(vendas_mi), 2) AS vendas_mi
FROM editoras
GROUP BY editora_padronizada
HAVING COUNT(*) > 1
ORDER BY vendas_mi DESC;

-- Consulta 10 (VIEW final que alimenta a EDA e os gráficos do notebook 03)
-- Uma linha por console com vendas no Kaggle: fabricante, unidades vendidas do console,
-- vendas de jogos (total e por região) e jogos vendidos por console.
DROP VIEW IF EXISTS vw_plataformas;
CREATE VIEW vw_plataformas AS
SELECT d.plataforma,
       d.fabricante,
       d.tipo,
       d.ano_lancamento,
       d.unidades_mi,
       d.ainda_a_venda,
       COUNT(*) AS jogos_registrados,
       ROUND(SUM(v.vendas_global_mi), 2) AS vendas_jogos_mi,
       ROUND(SUM(v.vendas_na_mi), 2) AS vendas_na_mi,
       ROUND(SUM(v.vendas_eu_mi), 2) AS vendas_eu_mi,
       ROUND(SUM(v.vendas_jp_mi), 2) AS vendas_jp_mi,
       ROUND(SUM(v.vendas_outras_mi), 2) AS vendas_outras_mi,
       ROUND(SUM(v.vendas_global_mi) / d.unidades_mi, 2) AS jogos_por_console,
       MIN(v.ano) AS primeiro_ano_kaggle,
       MAX(v.ano) AS ultimo_ano_kaggle
FROM dim_plataforma AS d
JOIN fato_vendas_kaggle AS v ON v.plataforma = d.plataforma
GROUP BY d.plataforma, d.fabricante, d.tipo, d.ano_lancamento, d.unidades_mi, d.ainda_a_venda;

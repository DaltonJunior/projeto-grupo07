-- Consultas do projeto (CP2) - Grupo 7 (Games)
-- Banco: dados/projeto.db (SQLite), gerado pelo notebook 02_etl_sql.ipynb
-- Tabelas: dim_plataforma, fato_vendas_kaggle, jogos_wikipedia, comparacao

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

-- 5 consultas:

USE infocell_manutencao;

-- 1. Faturamento por mês
SELECT
    dt.ano,
    dt.mes,
    SUM(f.total_pago) AS faturamento
FROM dw_fato_ordens f
INNER JOIN dw_dim_tempo dt ON f.id_tempo = dt.id_tempo
GROUP BY dt.ano, dt.mes
ORDER BY dt.ano, dt.mes;

-- 2. Quantidade de ordens por status
SELECT
    ds.status_ordem,
    COUNT(*) AS quantidade_ordens
FROM dw_fato_ordens f
INNER JOIN dw_dim_status ds ON f.id_status_dw = ds.id_status_dw
GROUP BY ds.status_ordem
ORDER BY quantidade_ordens DESC;

-- 3. Clientes que mais geraram faturamento
SELECT
    dc.nome,
    SUM(f.total_pago) AS total_pago
FROM dw_fato_ordens f
INNER JOIN dw_dim_cliente dc ON f.id_cliente_dw = dc.id_cliente_dw
GROUP BY dc.nome
ORDER BY total_pago DESC;

-- 4. Tipos de aparelho mais atendidos
SELECT
    da.tipo,
    COUNT(*) AS quantidade_atendimentos
FROM dw_fato_ordens f
INNER JOIN dw_dim_aparelho da ON f.id_aparelho_dw = da.id_aparelho_dw
GROUP BY da.tipo
ORDER BY quantidade_atendimentos DESC;

-- 5. Média de dias para conclusão por técnico
SELECT
    df.nome AS tecnico,
    AVG(f.dias_para_conclusao) AS media_dias_conclusao
FROM dw_fato_ordens f
INNER JOIN dw_dim_funcionario df ON f.id_funcionario_dw = df.id_funcionario_dw
WHERE f.dias_para_conclusao IS NOT NULL
GROUP BY df.nome
ORDER BY media_dias_conclusao;

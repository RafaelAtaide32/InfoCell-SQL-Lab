USE infocell_manutencao;

CREATE VIEW vw_ordens_detalhadas AS
SELECT
    o.id_ordem,
    c.nome AS cliente,
    a.tipo AS tipo_aparelho,
    CONCAT(a.marca, ' ', a.modelo) AS aparelho,
    f_atendente.nome AS atendente,
    COALESCE(f_tecnico.nome, 'Sem técnico definido') AS tecnico,
    o.problema_relatado,
    o.status,
    o.data_abertura,
    o.data_prevista_entrega,
    o.data_conclusao,
    o.valor_total,
    COALESCE(pg.total_pago, 0) AS total_pago,
    (o.valor_total - COALESCE(pg.total_pago, 0)) AS saldo_pendente
FROM ordens_servico o
INNER JOIN clientes c ON o.id_cliente = c.id_cliente
INNER JOIN aparelhos a ON o.id_aparelho = a.id_aparelho
INNER JOIN funcionarios f_atendente ON o.id_atendente = f_atendente.id_funcionario
LEFT JOIN funcionarios f_tecnico ON o.id_tecnico = f_tecnico.id_funcionario
LEFT JOIN (
    SELECT
        id_ordem,
        SUM(valor) AS total_pago
    FROM pagamentos
    WHERE status = 'pago'
    GROUP BY id_ordem
) pg ON o.id_ordem = pg.id_ordem;

CREATE VIEW vw_estoque_baixo AS
SELECT
    id_peca,
    nome,
    quantidade_estoque,
    quantidade_minima,
    preco_venda,
    (quantidade_minima - quantidade_estoque) AS quantidade_para_repor
FROM pecas
WHERE quantidade_estoque <= quantidade_minima;

CREATE VIEW vw_faturamento_mensal AS
SELECT
    YEAR(data_pagamento) AS ano,
    MONTH(data_pagamento) AS mes,
    COUNT(DISTINCT id_ordem) AS quantidade_ordens_pagas,
    SUM(valor) AS faturamento_total
FROM pagamentos
WHERE status = 'pago'
GROUP BY YEAR(data_pagamento), MONTH(data_pagamento);

CREATE VIEW vw_servicos_mais_realizados AS
SELECT
    s.id_servico,
    s.nome AS servico,
    COUNT(oss.id_ordem_servico_servico) AS vezes_realizado,
    SUM(oss.quantidade) AS quantidade_total,
    SUM(oss.subtotal) AS valor_total_servicos
FROM servicos s
INNER JOIN ordem_servico_servicos oss ON s.id_servico = oss.id_servico
GROUP BY s.id_servico, s.nome;

CREATE VIEW vw_clientes_mais_atendidos AS
SELECT
    c.id_cliente,
    c.nome,
    c.telefone,
    COUNT(DISTINCT o.id_ordem) AS quantidade_ordens,
    COALESCE(SUM(CASE WHEN p.status = 'pago' THEN p.valor ELSE 0 END), 0) AS total_pago
FROM clientes c
LEFT JOIN ordens_servico o ON c.id_cliente = o.id_cliente
LEFT JOIN pagamentos p ON o.id_ordem = p.id_ordem
GROUP BY c.id_cliente, c.nome, c.telefone;

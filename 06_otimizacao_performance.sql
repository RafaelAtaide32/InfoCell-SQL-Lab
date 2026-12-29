USE infocell_manutencao;

EXPLAIN
SELECT
    o.id_ordem,
    c.nome AS cliente,
    a.tipo,
    a.marca,
    a.modelo,
    o.status,
    o.data_abertura,
    o.valor_total
FROM ordens_servico o
INNER JOIN clientes c ON o.id_cliente = c.id_cliente
INNER JOIN aparelhos a ON o.id_aparelho = a.id_aparelho
WHERE c.cpf = 'DEMO0000001'
  AND o.status IN ('aberta', 'em_analise', 'em_manutencao', 'concluida')
ORDER BY o.data_abertura DESC;

EXPLAIN
SELECT
    o.id_ordem,
    o.valor_total,
    COALESCE(SUM(p.valor), 0) AS total_pago
FROM ordens_servico o
LEFT JOIN pagamentos p ON o.id_ordem = p.id_ordem
WHERE p.status = 'pago'
GROUP BY o.id_ordem, o.valor_total;

EXPLAIN
SELECT
    id_peca,
    nome,
    quantidade_estoque,
    quantidade_minima
FROM pecas
WHERE quantidade_estoque <= quantidade_minima;

EXPLAIN
SELECT
    s.nome,
    COUNT(oss.id_ordem_servico_servico) AS vezes_realizado
FROM servicos s
INNER JOIN ordem_servico_servicos oss ON s.id_servico = oss.id_servico
GROUP BY s.nome
ORDER BY vezes_realizado DESC;

EXPLAIN
SELECT
    YEAR(data_pagamento) AS ano,
    MONTH(data_pagamento) AS mes,
    SUM(valor) AS faturamento
FROM pagamentos
WHERE status = 'pago'
GROUP BY YEAR(data_pagamento), MONTH(data_pagamento);


CREATE INDEX idx_ordens_cliente_status_data
ON ordens_servico (id_cliente, status, data_abertura);

CREATE INDEX idx_ordens_aparelho
ON ordens_servico (id_aparelho);

CREATE INDEX idx_pagamentos_ordem_status
ON pagamentos (id_ordem, status);

CREATE INDEX idx_pagamentos_status_data
ON pagamentos (status, data_pagamento);

CREATE INDEX idx_pecas_estoque
ON pecas (quantidade_estoque, quantidade_minima);

CREATE INDEX idx_oss_servico_ordem
ON ordem_servico_servicos (id_servico, id_ordem);

CREATE INDEX idx_osp_peca_ordem
ON ordem_servico_pecas (id_peca, id_ordem);

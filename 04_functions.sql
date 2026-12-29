USE infocell_manutencao;

CREATE FUNCTION fn_total_pago_ordem(p_id_ordem INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
RETURN (
    SELECT COALESCE(SUM(valor), 0)
    FROM pagamentos
    WHERE id_ordem = p_id_ordem
      AND status = 'pago'
);

CREATE FUNCTION fn_saldo_ordem(p_id_ordem INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
RETURN (
    SELECT COALESCE(o.valor_total, 0) - COALESCE(SUM(p.valor), 0)
    FROM ordens_servico o
    LEFT JOIN pagamentos p 
        ON o.id_ordem = p.id_ordem
       AND p.status = 'pago'
    WHERE o.id_ordem = p_id_ordem
    GROUP BY o.valor_total
);

CREATE FUNCTION fn_qtd_ordens_cliente(p_id_cliente INT)
RETURNS INT
READS SQL DATA
RETURN (
    SELECT COUNT(*)
    FROM ordens_servico
    WHERE id_cliente = p_id_cliente
);

CREATE FUNCTION fn_total_gasto_cliente(p_id_cliente INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
RETURN (
    SELECT COALESCE(SUM(p.valor), 0)
    FROM ordens_servico o
    INNER JOIN pagamentos p 
        ON o.id_ordem = p.id_ordem
    WHERE o.id_cliente = p_id_cliente
      AND p.status = 'pago'
);

CREATE FUNCTION fn_status_pagamento_ordem(p_id_ordem INT)
RETURNS VARCHAR(30)
READS SQL DATA
RETURN (
    SELECT
        CASE
            WHEN o.valor_total = 0 THEN 'sem valor'
            WHEN COALESCE(SUM(p.valor), 0) = 0 THEN 'pendente'
            WHEN COALESCE(SUM(p.valor), 0) < o.valor_total THEN 'parcial'
            WHEN COALESCE(SUM(p.valor), 0) = o.valor_total THEN 'pago'
            ELSE 'valor excedido'
        END
    FROM ordens_servico o
    LEFT JOIN pagamentos p 
        ON o.id_ordem = p.id_ordem
       AND p.status = 'pago'
    WHERE o.id_ordem = p_id_ordem
    GROUP BY o.id_ordem, o.valor_total
);

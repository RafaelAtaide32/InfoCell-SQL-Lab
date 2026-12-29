-- Expected results: each check returns 1 on a clean, fully loaded lab.
USE infocell_manutencao;
SELECT 'three orders' AS test, COUNT(*)=3 AS passed FROM ordens_servico;
SELECT 'paid order delivered' AS test, status='entregue' AS passed FROM ordens_servico WHERE id_ordem=1;
SELECT 'paid in two equal installments' AS test, fn_total_pago_ordem(1)=200 AS passed;
SELECT 'partial payment balance' AS test, fn_saldo_ordem(2)=100 AS passed;
SELECT 'stock decreased' AS test, quantidade_estoque=4 AS passed FROM pecas WHERE id_peca=1;
SELECT 'warehouse totals preserve equal installments' AS test, total_pago=200 AND quantidade_servicos=2 AND quantidade_pecas=1 AS passed
FROM dw_fato_ordens WHERE id_ordem_origem=1;

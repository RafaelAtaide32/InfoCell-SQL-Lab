-- Synthetic fixtures written specifically for this public lab.
-- DEMO identifiers intentionally are not valid CPF numbers; .invalid emails cannot resolve.
USE infocell_manutencao;
START TRANSACTION;

INSERT INTO clientes (id_cliente, nome, cpf, telefone, email) VALUES
(1,'Cliente Demo 01','DEMO0000001','DEMO-001','cliente01@example.invalid'),
(2,'Cliente Demo 02','DEMO0000002','DEMO-002','cliente02@example.invalid'),
(3,'Cliente Demo 03','DEMO0000003','DEMO-003','cliente03@example.invalid');

INSERT INTO aparelhos (id_aparelho,id_cliente,tipo,marca,modelo,numero_serie,descricao) VALUES
(1,1,'notebook','Demo','Notebook A','DEMO-ASSET-01','Equipamento de laboratório'),
(2,2,'computador','Demo','Desktop B','DEMO-ASSET-02','Equipamento de laboratório'),
(3,3,'celular','Demo','Celular C','DEMO-ASSET-03','Equipamento de laboratório');

INSERT INTO funcionarios (id_funcionario,nome,telefone,email,cargo,status) VALUES
(1,'Atendente Demo',NULL,'atendente@example.invalid','atendente','ativo'),
(2,'Tecnico Demo',NULL,'tecnico@example.invalid','tecnico','ativo'),
(3,'Tecnico Inativo Demo',NULL,'inativo@example.invalid','tecnico','inativo');

INSERT INTO servicos (id_servico,nome,descricao,valor_base) VALUES
(1,'Diagnostico','Inspecao simulada',50.00),
(2,'Manutencao','Reparo simulado',100.00);

INSERT INTO pecas (id_peca,nome,quantidade_estoque,quantidade_minima,preco_venda) VALUES
(1,'Componente Demo A',5,2,50.00),
(2,'Componente Demo B',2,2,100.00);

INSERT INTO ordens_servico
(id_ordem,id_cliente,id_aparelho,id_atendente,id_tecnico,problema_relatado,
diagnostico,solucao_sugerida,valor_orcamento,valor_total,data_abertura,
data_prevista_entrega,data_conclusao,status) VALUES
(1,1,1,1,2,'Falha simulada','Diagnostico de laboratorio','Manutencao simulada',
200.00,200.00,'2026-01-05 09:00:00','2026-01-07','2026-01-06 15:00:00','concluida'),
(2,2,2,1,2,'Desempenho simulado',NULL,NULL,
150.00,150.00,'2026-01-08 09:00:00','2026-01-12',NULL,'em_manutencao'),
(3,3,3,1,NULL,'Falha de carga simulada',NULL,NULL,
50.00,50.00,'2026-01-10 09:00:00',NULL,NULL,'aberta');

INSERT INTO ordem_servico_servicos (id_ordem,id_servico,quantidade,valor_unitario,subtotal) VALUES
(1,1,1,50.00,50.00),(1,2,1,100.00,100.00),
(2,1,1,50.00,50.00),(3,1,1,50.00,50.00);

INSERT INTO ordem_servico_pecas (id_ordem,id_peca,quantidade,valor_unitario,subtotal) VALUES
(1,1,1,50.00,50.00),(2,2,1,100.00,100.00);

-- Equal-valued installments intentionally exercise aggregation without SUM(DISTINCT).
INSERT INTO pagamentos (id_ordem,data_pagamento,valor,forma_pagamento,status) VALUES
(1,'2026-01-05 10:00:00',100.00,'pix','pago'),
(1,'2026-01-06 15:00:00',100.00,'pix','pago'),
(2,'2026-01-08 10:00:00',50.00,'pix','pago');

UPDATE ordens_servico SET status='entregue' WHERE id_ordem=1;

INSERT INTO garantias (id_ordem,data_inicio,data_fim,descricao,status) VALUES
(1,'2026-01-06','2026-04-06','Garantia simulada','ativa');
COMMIT;

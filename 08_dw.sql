USE infocell_manutencao;

CREATE TABLE dw_dim_tempo (
    id_tempo INT AUTO_INCREMENT PRIMARY KEY,
    data_referencia DATE NOT NULL UNIQUE,
    ano INT NOT NULL,
    mes INT NOT NULL,
    dia INT NOT NULL,
    nome_mes VARCHAR(20) NOT NULL
);

CREATE TABLE dw_dim_cliente (
    id_cliente_dw INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente_origem INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE dw_dim_aparelho (
    id_aparelho_dw INT AUTO_INCREMENT PRIMARY KEY,
    id_aparelho_origem INT NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(80) NOT NULL
);

CREATE TABLE dw_dim_funcionario (
    id_funcionario_dw INT AUTO_INCREMENT PRIMARY KEY,
    id_funcionario_origem INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(30) NOT NULL
);

CREATE TABLE dw_dim_status (
    id_status_dw INT AUTO_INCREMENT PRIMARY KEY,
    status_ordem VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE dw_fato_ordens (
    id_fato_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_ordem_origem INT NOT NULL,
    id_tempo INT NOT NULL,
    id_cliente_dw INT NOT NULL,
    id_aparelho_dw INT NOT NULL,
    id_funcionario_dw INT,
    id_status_dw INT NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    total_pago DECIMAL(10,2) NOT NULL,
    quantidade_servicos INT NOT NULL,
    quantidade_pecas INT NOT NULL,
    dias_para_conclusao INT,

    FOREIGN KEY (id_tempo) REFERENCES dw_dim_tempo(id_tempo),
    FOREIGN KEY (id_cliente_dw) REFERENCES dw_dim_cliente(id_cliente_dw),
    FOREIGN KEY (id_aparelho_dw) REFERENCES dw_dim_aparelho(id_aparelho_dw),
    FOREIGN KEY (id_funcionario_dw) REFERENCES dw_dim_funcionario(id_funcionario_dw),
    FOREIGN KEY (id_status_dw) REFERENCES dw_dim_status(id_status_dw)
);

INSERT INTO dw_dim_tempo (data_referencia, ano, mes, dia, nome_mes)
SELECT DISTINCT
    DATE(data_abertura) AS data_referencia,
    YEAR(data_abertura) AS ano,
    MONTH(data_abertura) AS mes,
    DAY(data_abertura) AS dia,
    MONTHNAME(data_abertura) AS nome_mes
FROM ordens_servico;

INSERT INTO dw_dim_cliente (id_cliente_origem, nome, telefone, email)
SELECT
    id_cliente,
    nome,
    telefone,
    email
FROM clientes;

INSERT INTO dw_dim_aparelho (id_aparelho_origem, tipo, marca, modelo)
SELECT
    id_aparelho,
    tipo,
    marca,
    modelo
FROM aparelhos;

INSERT INTO dw_dim_funcionario (id_funcionario_origem, nome, cargo)
SELECT
    id_funcionario,
    nome,
    cargo
FROM funcionarios;

INSERT INTO dw_dim_status (status_ordem)
SELECT DISTINCT status
FROM ordens_servico;

INSERT INTO dw_fato_ordens (
    id_ordem_origem,
    id_tempo,
    id_cliente_dw,
    id_aparelho_dw,
    id_funcionario_dw,
    id_status_dw,
    valor_total,
    total_pago,
    quantidade_servicos,
    quantidade_pecas,
    dias_para_conclusao
)
SELECT
    o.id_ordem,
    dt.id_tempo,
    dc.id_cliente_dw,
    da.id_aparelho_dw,
    df.id_funcionario_dw,
    ds.id_status_dw,
    o.valor_total,
    COALESCE(pg.total_pago, 0) AS total_pago,
    COALESCE(sv.quantidade_servicos, 0) AS quantidade_servicos,
    COALESCE(pc.quantidade_pecas, 0) AS quantidade_pecas,
    CASE
        WHEN o.data_conclusao IS NOT NULL THEN DATEDIFF(o.data_conclusao, o.data_abertura)
        ELSE NULL
    END AS dias_para_conclusao
FROM ordens_servico o
INNER JOIN dw_dim_tempo dt ON dt.data_referencia = DATE(o.data_abertura)
INNER JOIN dw_dim_cliente dc ON dc.id_cliente_origem = o.id_cliente
INNER JOIN dw_dim_aparelho da ON da.id_aparelho_origem = o.id_aparelho
LEFT JOIN dw_dim_funcionario df ON df.id_funcionario_origem = o.id_tecnico
INNER JOIN dw_dim_status ds ON ds.status_ordem = o.status
LEFT JOIN (
    SELECT id_ordem, SUM(valor) AS total_pago
    FROM pagamentos WHERE status = 'pago' GROUP BY id_ordem
) pg ON o.id_ordem = pg.id_ordem
LEFT JOIN (
    SELECT id_ordem, COUNT(*) AS quantidade_servicos
    FROM ordem_servico_servicos GROUP BY id_ordem
) sv ON o.id_ordem = sv.id_ordem
LEFT JOIN (
    SELECT id_ordem, COUNT(*) AS quantidade_pecas
    FROM ordem_servico_pecas GROUP BY id_ordem
) pc ON o.id_ordem = pc.id_ordem;

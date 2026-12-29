-- Fresh disposable lab only. Fails if the database already exists.
CREATE DATABASE infocell_manutencao;

USE infocell_manutencao;

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE aparelhos (
    id_aparelho INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    tipo ENUM('celular', 'notebook', 'computador', 'tablet', 'outro') NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(80) NOT NULL,
    numero_serie VARCHAR(80) UNIQUE,
    descricao TEXT,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_aparelho_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100) NOT NULL UNIQUE,
    cargo ENUM('atendente', 'tecnico', 'administrador') NOT NULL,
    status ENUM('ativo', 'inativo') NOT NULL DEFAULT 'ativo',
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE servicos (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    valor_base DECIMAL(10,2) NOT NULL,

    CONSTRAINT chk_servico_valor
        CHECK (valor_base >= 0)
);

CREATE TABLE pecas (
    id_peca INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    quantidade_estoque INT NOT NULL DEFAULT 0,
    quantidade_minima INT NOT NULL DEFAULT 0,
    preco_venda DECIMAL(10,2) NOT NULL,

    CONSTRAINT chk_peca_estoque
        CHECK (quantidade_estoque >= 0),

    CONSTRAINT chk_peca_minima
        CHECK (quantidade_minima >= 0),

    CONSTRAINT chk_peca_preco
        CHECK (preco_venda >= 0)
);

CREATE TABLE ordens_servico (
    id_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_aparelho INT NOT NULL,
    id_atendente INT NOT NULL,
    id_tecnico INT,
    problema_relatado TEXT NOT NULL,
    diagnostico TEXT,
    solucao_sugerida TEXT,
    valor_orcamento DECIMAL(10,2) DEFAULT 0,
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_prevista_entrega DATE,
    data_conclusao DATETIME,
    status ENUM(
        'aberta',
        'em_analise',
        'aguardando_aprovacao',
        'aprovada',
        'em_manutencao',
        'concluida',
        'cancelada',
        'entregue'
    ) NOT NULL DEFAULT 'aberta',

    CONSTRAINT fk_ordem_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ordem_aparelho
        FOREIGN KEY (id_aparelho)
        REFERENCES aparelhos(id_aparelho)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ordem_atendente
        FOREIGN KEY (id_atendente)
        REFERENCES funcionarios(id_funcionario)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ordem_tecnico
        FOREIGN KEY (id_tecnico)
        REFERENCES funcionarios(id_funcionario)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_ordem_valor_orcamento
        CHECK (valor_orcamento >= 0),

    CONSTRAINT chk_ordem_valor_total
        CHECK (valor_total >= 0)
);

CREATE TABLE ordem_servico_servicos (
    id_ordem_servico_servico INT AUTO_INCREMENT PRIMARY KEY,
    id_ordem INT NOT NULL,
    id_servico INT NOT NULL,
    quantidade INT NOT NULL DEFAULT 1,
    valor_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_os_servico_ordem
        FOREIGN KEY (id_ordem)
        REFERENCES ordens_servico(id_ordem)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_os_servico_servico
        FOREIGN KEY (id_servico)
        REFERENCES servicos(id_servico)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT uq_ordem_servico
        UNIQUE (id_ordem, id_servico),

    CONSTRAINT chk_os_servico_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT chk_os_servico_valor
        CHECK (valor_unitario >= 0),

    CONSTRAINT chk_os_servico_subtotal
        CHECK (subtotal >= 0)
);

CREATE TABLE ordem_servico_pecas (
    id_ordem_servico_peca INT AUTO_INCREMENT PRIMARY KEY,
    id_ordem INT NOT NULL,
    id_peca INT NOT NULL,
    quantidade INT NOT NULL,
    valor_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_os_peca_ordem
        FOREIGN KEY (id_ordem)
        REFERENCES ordens_servico(id_ordem)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_os_peca_peca
        FOREIGN KEY (id_peca)
        REFERENCES pecas(id_peca)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT uq_ordem_peca
        UNIQUE (id_ordem, id_peca),

    CONSTRAINT chk_os_peca_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT chk_os_peca_valor
        CHECK (valor_unitario >= 0),

    CONSTRAINT chk_os_peca_subtotal
        CHECK (subtotal >= 0)
);

CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_ordem INT NOT NULL,
    data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor DECIMAL(10,2) NOT NULL,
    forma_pagamento ENUM('dinheiro', 'pix', 'debito', 'credito') NOT NULL,
    status ENUM('pendente', 'pago', 'cancelado', 'estornado') NOT NULL DEFAULT 'pendente',

    CONSTRAINT fk_pagamento_ordem
        FOREIGN KEY (id_ordem)
        REFERENCES ordens_servico(id_ordem)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_pagamento_valor
        CHECK (valor > 0)
);

CREATE TABLE garantias (
    id_garantia INT AUTO_INCREMENT PRIMARY KEY,
    id_ordem INT NOT NULL UNIQUE,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    descricao TEXT NOT NULL,
    status ENUM('ativa', 'encerrada', 'cancelada') NOT NULL DEFAULT 'ativa',

    CONSTRAINT fk_garantia_ordem
        FOREIGN KEY (id_ordem)
        REFERENCES ordens_servico(id_ordem)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_garantia_datas
        CHECK (data_fim >= data_inicio)
);

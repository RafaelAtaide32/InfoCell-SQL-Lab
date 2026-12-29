USE infocell_manutencao;

DELIMITER $$

CREATE TRIGGER trg_ordem_verifica_funcionarios
BEFORE INSERT ON ordens_servico
FOR EACH ROW
BEGIN
    DECLARE v_status_atendente VARCHAR(20);
    DECLARE v_status_tecnico VARCHAR(20);

    SELECT status
    INTO v_status_atendente
    FROM funcionarios
    WHERE id_funcionario = NEW.id_atendente;

    IF v_status_atendente <> 'ativo' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'O atendente informado não está ativo.';
    END IF;

    IF NEW.id_tecnico IS NOT NULL THEN
        SELECT status
        INTO v_status_tecnico
        FROM funcionarios
        WHERE id_funcionario = NEW.id_tecnico;

        IF v_status_tecnico <> 'ativo' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O técnico informado não está ativo.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_ordem_conclusao_entrega
BEFORE UPDATE ON ordens_servico
FOR EACH ROW
BEGIN
    DECLARE v_total_pago DECIMAL(10,2);

    IF NEW.status = 'concluida'
       AND OLD.status <> 'concluida'
       AND NEW.data_conclusao IS NULL THEN

        SET NEW.data_conclusao = NOW();
    END IF;

    IF NEW.status = 'entregue'
       AND OLD.status <> 'entregue' THEN

        IF OLD.status <> 'concluida' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A ordem só pode ser entregue depois de estar concluída.';
        END IF;

        SELECT COALESCE(SUM(valor), 0)
        INTO v_total_pago
        FROM pagamentos
        WHERE id_ordem = NEW.id_ordem
          AND status = 'pago';

        IF v_total_pago < NEW.valor_total THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A ordem só pode ser entregue quando estiver totalmente paga.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_verifica_estoque_peca
BEFORE INSERT ON ordem_servico_pecas
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;

    SELECT quantidade_estoque
    INTO v_estoque_atual
    FROM pecas
    WHERE id_peca = NEW.id_peca;

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente para utilizar esta peça.';
    END IF;
END$$

CREATE TRIGGER trg_baixa_estoque_peca
AFTER INSERT ON ordem_servico_pecas
FOR EACH ROW
BEGIN
    UPDATE pecas
    SET quantidade_estoque = quantidade_estoque - NEW.quantidade
    WHERE id_peca = NEW.id_peca;
END$$

CREATE TRIGGER trg_limite_pagamento
BEFORE INSERT ON pagamentos
FOR EACH ROW
BEGIN
    DECLARE v_valor_total DECIMAL(10,2);
    DECLARE v_total_pago DECIMAL(10,2);

    IF NEW.status = 'pago' THEN

        SELECT valor_total
        INTO v_valor_total
        FROM ordens_servico
        WHERE id_ordem = NEW.id_ordem;

        SELECT COALESCE(SUM(valor), 0)
        INTO v_total_pago
        FROM pagamentos
        WHERE id_ordem = NEW.id_ordem
          AND status = 'pago';

        IF (v_total_pago + NEW.valor) > v_valor_total THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O valor pago não pode ultrapassar o valor total da ordem.';
        END IF;
    END IF;
END$$

DELIMITER ;

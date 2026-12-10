USE ru_ufrb;

DROP TRIGGER IF EXISTS `trg_movimentacao_bi_validar`;
DROP TRIGGER IF EXISTS `trg_movimentacao_ai_saldo`;
DROP TRIGGER IF EXISTS `trg_movimentacao_bu_imutavel`;
DROP TRIGGER IF EXISTS `trg_movimentacao_bd_imutavel`;
DROP TRIGGER IF EXISTS `trg_agendamento_bi_validar`;
DROP TRIGGER IF EXISTS `trg_acesso_bi_validar`;
DROP TRIGGER IF EXISTS `trg_acesso_ai_atendido`;
DROP TRIGGER IF EXISTS `trg_penalidade_bi_procedente`;
DROP TRIGGER IF EXISTS `trg_penalidade_bu_revogar`;
DROP TRIGGER IF EXISTS `trg_penalidade_bd_imutavel`;

DELIMITER $$

CREATE TRIGGER `trg_movimentacao_bi_validar`
BEFORE INSERT ON MOVIMENTACAO
FOR EACH ROW
BEGIN
    DECLARE v_status_pagamento VARCHAR(255);
    DECLARE v_carteira_pagamento INT;
    DECLARE v_usuario_carteira INT;
    DECLARE v_usuario_agendamento INT;
    DECLARE v_status_agendamento VARCHAR(255);
    DECLARE v_valor_refeicao DECIMAL(12,2);
    DECLARE v_saldo DECIMAL(12,2);

    SELECT saldo, id_usuario
    INTO v_saldo, v_usuario_carteira
    FROM CARTEIRA
    WHERE id_carteira = NEW.id_carteira;

    IF NEW.tipo = 'CREDITO' THEN
        IF NEW.id_pagamento IS NULL OR NEW.id_agendamento IS NOT NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Crédito deve apontar apenas para um pagamento Pix.';
        END IF;

        SELECT status, id_carteira
        INTO v_status_pagamento, v_carteira_pagamento
        FROM PAGAMENTO_PIX
        WHERE id_pagamento = NEW.id_pagamento;

        IF v_status_pagamento <> 'CONFIRMADO' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Só pagamento Pix confirmado pode gerar crédito.';
        END IF;
        IF v_carteira_pagamento <> NEW.id_carteira THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O crédito deve pertencer à carteira do pagamento.';
        END IF;
    ELSEIF NEW.tipo = 'DEBITO' THEN
        IF NEW.id_agendamento IS NULL OR NEW.id_pagamento IS NOT NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Débito deve apontar apenas para um agendamento.';
        END IF;

        SELECT a.id_usuario, a.status, t.valor
        INTO v_usuario_agendamento, v_status_agendamento, v_valor_refeicao
        FROM AGENDAMENTO a
        JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
        JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
        WHERE a.id_agendamento = NEW.id_agendamento;

        IF v_status_agendamento NOT IN ('AGENDADO', 'ATENDIDO') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Débito exige agendamento ativo ou atendido.';
        END IF;
        IF v_usuario_agendamento <> v_usuario_carteira THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O débito deve pertencer à carteira do usuário agendado.';
        END IF;
        IF NEW.valor <> v_valor_refeicao THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O valor do débito deve ser igual ao tipo de refeição.';
        END IF;
        IF v_saldo < NEW.valor THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente para o débito.';
        END IF;
    END IF;
END$$

CREATE TRIGGER `trg_movimentacao_ai_saldo`
AFTER INSERT ON MOVIMENTACAO
FOR EACH ROW
BEGIN
    UPDATE CARTEIRA
    SET saldo = saldo + IF(NEW.tipo = 'CREDITO', NEW.valor, -NEW.valor)
    WHERE id_carteira = NEW.id_carteira;
END$$

CREATE TRIGGER `trg_movimentacao_bu_imutavel`
BEFORE UPDATE ON MOVIMENTACAO
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Movimentação é imutável; registre um lançamento de correção.';
END$$

CREATE TRIGGER `trg_movimentacao_bd_imutavel`
BEFORE DELETE ON MOVIMENTACAO
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Movimentação é imutável e não pode ser excluída.';
END$$

CREATE TRIGGER `trg_agendamento_bi_validar`
BEFORE INSERT ON AGENDAMENTO
FOR EACH ROW
BEGIN
    DECLARE v_status_usuario VARCHAR(255);
    DECLARE v_status_horario VARCHAR(255);
    DECLARE v_id_tipo INT;
    DECLARE v_data DATE;
    DECLARE v_capacidade INT;
    DECLARE v_reservas INT DEFAULT 0;
    DECLARE v_duplicados INT DEFAULT 0;

    SELECT status INTO v_status_usuario
    FROM USUARIO
    WHERE id_usuario = NEW.id_usuario;
    IF v_status_usuario <> 'ATIVO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Somente usuário ativo pode agendar refeição.';
    END IF;

    SELECT status, id_tipo, `data`, capacidade_maxima
    INTO v_status_horario, v_id_tipo, v_data, v_capacidade
    FROM HORARIO_ATENDIMENTO
    WHERE id_horario = NEW.id_horario;
    IF v_status_horario <> 'ABERTO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O horário não está aberto para agendamento.';
    END IF;

    SELECT COUNT(*) INTO v_reservas
    FROM AGENDAMENTO
    WHERE id_horario = NEW.id_horario
      AND status IN ('AGENDADO', 'ATENDIDO');
    IF v_reservas >= v_capacidade THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Não há vagas disponíveis neste horário.';
    END IF;

    SELECT COUNT(*) INTO v_duplicados
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.id_usuario = NEW.id_usuario
      AND h.id_tipo = v_id_tipo
      AND h.data = v_data
      AND a.status IN ('AGENDADO', 'ATENDIDO');
    IF v_duplicados > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuário já tem agendamento ativo para essa refeição e data.';
    END IF;
END$$

CREATE TRIGGER `trg_acesso_bi_validar`
BEFORE INSERT ON REGISTRO_ACESSO
FOR EACH ROW
BEGIN
    DECLARE v_status_agendamento VARCHAR(255);
    DECLARE v_data_horario DATE;
    DECLARE v_tem_entrada INT DEFAULT 0;
    DECLARE v_tem_saida INT DEFAULT 0;

    SELECT a.status, h.data
    INTO v_status_agendamento, v_data_horario
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.id_agendamento = NEW.id_agendamento;

    IF DATE(NEW.data_hora) <> v_data_horario THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Acesso deve ser registrado na data do horário agendado.';
    END IF;

    SELECT COUNT(*) INTO v_tem_entrada
    FROM REGISTRO_ACESSO
    WHERE id_agendamento = NEW.id_agendamento
      AND tipo_evento = 'ENTRADA';
    SELECT COUNT(*) INTO v_tem_saida
    FROM REGISTRO_ACESSO
    WHERE id_agendamento = NEW.id_agendamento
      AND tipo_evento = 'SAIDA';

    IF NEW.tipo_evento = 'ENTRADA' THEN
        IF v_status_agendamento <> 'AGENDADO' OR v_tem_entrada > v_tem_saida THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Entrada exige agendamento ativo sem entrada em aberto.';
        END IF;
    ELSEIF NEW.tipo_evento = 'SAIDA' THEN
        IF v_status_agendamento <> 'ATENDIDO' OR v_tem_entrada <= v_tem_saida THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saída exige entrada anterior sem saída registrada.';
        END IF;
    END IF;
END$$

CREATE TRIGGER `trg_acesso_ai_atendido`
AFTER INSERT ON REGISTRO_ACESSO
FOR EACH ROW
BEGIN
    IF NEW.tipo_evento = 'ENTRADA' THEN
        UPDATE AGENDAMENTO
        SET status = 'ATENDIDO'
        WHERE id_agendamento = NEW.id_agendamento
          AND status = 'AGENDADO';
    END IF;
END$$

CREATE TRIGGER `trg_penalidade_bi_procedente`
BEFORE INSERT ON PENALIDADE
FOR EACH ROW
BEGIN
    DECLARE v_status_ocorrencia VARCHAR(255);

    SELECT status INTO v_status_ocorrencia
    FROM OCORRENCIA
    WHERE id_ocorrencia = NEW.id_ocorrencia;

    IF v_status_ocorrencia <> 'PROCEDENTE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penalidade só pode ser aplicada a ocorrência procedente.';
    END IF;
END$$

CREATE TRIGGER `trg_penalidade_bu_revogar`
BEFORE UPDATE ON PENALIDADE
FOR EACH ROW
BEGIN
    IF OLD.status = 'REVOGADA'
       OR NEW.status <> 'REVOGADA'
       OR NOT (NEW.id_ocorrencia <=> OLD.id_ocorrencia)
       OR NOT (NEW.id_funcionario <=> OLD.id_funcionario)
       OR NOT (NEW.tipo <=> OLD.tipo)
       OR NOT (NEW.data_aplicacao <=> OLD.data_aplicacao)
       OR NOT (NEW.inicio_vigencia <=> OLD.inicio_vigencia)
       OR NOT (NEW.fim_vigencia <=> OLD.fim_vigencia)
       OR NOT (NEW.justificativa <=> OLD.justificativa) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penalidade só pode mudar uma vez para REVOGADA; os demais dados são imutáveis.';
    END IF;
END$$

CREATE TRIGGER `trg_penalidade_bd_imutavel`
BEFORE DELETE ON PENALIDADE
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Penalidade não pode ser excluída; revogue-a quando necessário.';
END$$

DELIMITER ;

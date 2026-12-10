USE ru_ufrb;

DROP PROCEDURE IF EXISTS `sp_registrar_pix`;
DROP PROCEDURE IF EXISTS `sp_conferir_pix`;
DROP PROCEDURE IF EXISTS `sp_agendar_refeicao`;

DELIMITER $$

CREATE PROCEDURE `sp_registrar_pix`(
    IN p_id_carteira INT,
    IN p_id_transacao_pix VARCHAR(255),
    IN p_valor DECIMAL(12,2),
    IN p_comprovante VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_valor IS NULL OR p_valor <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O valor do Pix deve ser maior que zero.';
    END IF;
    IF p_id_transacao_pix IS NULL OR TRIM(p_id_transacao_pix) = ''
       OR p_comprovante IS NULL OR TRIM(p_comprovante) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe a transação Pix e o comprovante.';
    END IF;

    START TRANSACTION;
    INSERT INTO PAGAMENTO_PIX
        (id_carteira, id_transacao_pix, valor, data_pagamento, comprovante, status)
    VALUES
        (p_id_carteira, p_id_transacao_pix, p_valor, CURRENT_TIMESTAMP, p_comprovante,
         'AGUARDANDO_CONFERENCIA');
    COMMIT;

    SELECT LAST_INSERT_ID() AS id_pagamento,
           'AGUARDANDO_CONFERENCIA' AS status,
           'Pix registrado para conferência.' AS mensagem;
END$$

CREATE PROCEDURE `sp_conferir_pix`(
    IN p_id_pagamento INT,
    IN p_id_funcionario INT,
    IN p_decisao VARCHAR(20),
    IN p_justificativa TEXT
)
BEGIN
    DECLARE v_status VARCHAR(255);
    DECLARE v_id_carteira INT;
    DECLARE v_valor DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_decisao NOT IN ('CONFIRMADO', 'REJEITADO') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A decisão deve ser CONFIRMADO ou REJEITADO.';
    END IF;
    IF p_justificativa IS NULL OR TRIM(p_justificativa) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe a justificativa da conferência.';
    END IF;

    START TRANSACTION;
    SELECT status, id_carteira, valor
      INTO v_status, v_id_carteira, v_valor
      FROM PAGAMENTO_PIX
     WHERE id_pagamento = p_id_pagamento
     FOR UPDATE;

    IF v_status <> 'AGUARDANDO_CONFERENCIA' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Somente Pix aguardando conferência pode ser analisado.';
    END IF;

    UPDATE PAGAMENTO_PIX SET status = p_decisao
     WHERE id_pagamento = p_id_pagamento;
    INSERT INTO CONFERENCIA (id_pagamento, id_funcionario, data_analise, decisao, justificativa)
    VALUES (p_id_pagamento, p_id_funcionario, CURRENT_TIMESTAMP, p_decisao, p_justificativa);

    IF p_decisao = 'CONFIRMADO' THEN
        SELECT id_carteira INTO v_id_carteira
          FROM CARTEIRA WHERE id_carteira = v_id_carteira FOR UPDATE;
        INSERT INTO MOVIMENTACAO
            (id_carteira, id_pagamento, data_hora, tipo, valor, descricao)
        VALUES
            (v_id_carteira, p_id_pagamento, CURRENT_TIMESTAMP, 'CREDITO', v_valor,
             CONCAT('Crédito de Pix confirmado: ', p_id_pagamento));
    END IF;
    COMMIT;

    SELECT p_id_pagamento AS id_pagamento, p_decisao AS status,
           'Conferência registrada.' AS mensagem;
END$$

CREATE PROCEDURE `sp_agendar_refeicao`(
    IN p_id_usuario INT,
    IN p_id_horario INT,
    IN p_codigo_qr VARCHAR(255)
)
BEGIN
    DECLARE v_id_carteira INT;
    DECLARE v_valor DECIMAL(12,2);
    DECLARE v_id_agendamento INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_codigo_qr IS NULL OR TRIM(p_codigo_qr) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Informe o código QR do agendamento.';
    END IF;

    START TRANSACTION;
    SELECT c.id_carteira INTO v_id_carteira
      FROM CARTEIRA c
     WHERE c.id_usuario = p_id_usuario
     FOR UPDATE;
    SELECT t.valor INTO v_valor
      FROM HORARIO_ATENDIMENTO h
      JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
     WHERE h.id_horario = p_id_horario
     FOR UPDATE;

    INSERT INTO AGENDAMENTO (id_usuario, id_horario, data_solicitacao, status, codigo_qr)
    VALUES (p_id_usuario, p_id_horario, CURRENT_TIMESTAMP, 'AGENDADO', p_codigo_qr);
    SET v_id_agendamento = LAST_INSERT_ID();

    INSERT INTO MOVIMENTACAO
        (id_carteira, id_agendamento, data_hora, tipo, valor, descricao)
    VALUES
        (v_id_carteira, v_id_agendamento, CURRENT_TIMESTAMP, 'DEBITO', v_valor,
         CONCAT('Débito do agendamento ', v_id_agendamento));
    COMMIT;

    SELECT v_id_agendamento AS id_agendamento, 'AGENDADO' AS status,
           v_valor AS valor_cobrado, 'Refeição agendada.' AS mensagem;
END$$

DELIMITER ;

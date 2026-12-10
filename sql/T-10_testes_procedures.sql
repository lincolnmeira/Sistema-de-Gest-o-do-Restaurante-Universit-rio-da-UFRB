-- Execute somente em banco descartável limpo, após T-01, T-02, T-07, T-08 e T-09.
-- Os casos de auditoria inserem dados inválidos e removem temporariamente duas
-- restrições para exercitar duplicidade; por isso não rode em banco compartilhado.
USE ru_ufrb;

DROP PROCEDURE IF EXISTS `sp_testes_obrigatorios`;

DELIMITER $$

CREATE PROCEDURE `sp_testes_obrigatorios`()
BEGIN
    DECLARE v_id_carteira INT;
    DECLARE v_id_usuario INT;
    DECLARE v_id_agendamento INT;
    DECLARE v_id_pagamento_confirmado INT;
    DECLARE v_id_pagamento_rejeitado INT;
    DECLARE v_id_movimentacao INT;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_erro_capturado TINYINT DEFAULT 0;

    -- Saldos e razão do conjunto de exemplo devem começar conciliados.
    IF calcular_saldo_carteira(6) <> 48.00 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: saldo calculado da carteira de Ana.';
    END IF;

    CALL auditar_carteiras_usuarios();
    SELECT COUNT(*)
    INTO v_total
    FROM AUDITORIA_CARTEIRA;
    IF v_total <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: a massa inicial deveria estar conciliada.';
    END IF;
    SELECT 'PASSOU: auditoria sem divergências iniciais' AS teste;

    -- Casos anômalos: Pix confirmado sem crédito, crédito rejeitado,
    -- débito sem agendamento e duas movimentações para a mesma origem.
    SELECT id_carteira, id_usuario
    INTO v_id_carteira, v_id_usuario
    FROM CARTEIRA
    ORDER BY id_carteira
    LIMIT 1;
    SELECT MIN(id_agendamento)
    INTO v_id_agendamento
    FROM MOVIMENTACAO
    WHERE id_carteira = v_id_carteira
      AND id_agendamento IS NOT NULL;
    SELECT COALESCE(MAX(id_pagamento), 0) + 1
    INTO v_id_pagamento_confirmado
    FROM PAGAMENTO_PIX;
    SET v_id_pagamento_rejeitado = v_id_pagamento_confirmado + 1;

    INSERT INTO PAGAMENTO_PIX
        (id_pagamento, id_carteira, id_transacao_pix, valor, data_pagamento, comprovante, status)
    VALUES
        (v_id_pagamento_confirmado, v_id_carteira,
         CONCAT('T10-CONF-', v_id_pagamento_confirmado), 9.00,
         '2026-10-20 09:00:00', CONCAT('t10_conf_', v_id_pagamento_confirmado, '.pdf'), 'CONFIRMADO'),
        (v_id_pagamento_rejeitado, v_id_carteira,
         CONCAT('T10-REJ-', v_id_pagamento_rejeitado), 5.00,
         '2026-10-20 09:10:00', CONCAT('t10_rej_', v_id_pagamento_rejeitado, '.pdf'), 'REJEITADO');

    SELECT COALESCE(MAX(id_movimentacao), 0) + 1
    INTO v_id_movimentacao
    FROM MOVIMENTACAO;
    INSERT INTO MOVIMENTACAO
        (id_movimentacao, id_carteira, id_pagamento, id_agendamento,
         data_hora, tipo, valor, descricao)
    VALUES
        (v_id_movimentacao, v_id_carteira, v_id_pagamento_rejeitado, NULL,
         '2026-10-20 09:10:00', 'CREDITO', 5.00, 'T10: crédito ligado a Pix rejeitado'),
        (v_id_movimentacao + 1, v_id_carteira, NULL, NULL,
         '2026-10-20 09:20:00', 'DEBITO', 2.00, 'T10: débito sem referência');

    -- A estrutura oficial impede essa duplicidade; as restrições são removidas
    -- apenas neste banco descartável para testar a defesa da procedure.
    ALTER TABLE MOVIMENTACAO DROP FOREIGN KEY fk_movimentacao_id_agendamento;
    ALTER TABLE MOVIMENTACAO DROP INDEX uq_movimentacao_id_agendamento;
    INSERT INTO MOVIMENTACAO
        (id_movimentacao, id_carteira, id_pagamento, id_agendamento,
         data_hora, tipo, valor, descricao)
    VALUES
        (v_id_movimentacao + 2, v_id_carteira, NULL, v_id_agendamento,
         '2026-10-20 09:30:00', 'DEBITO', 8.00, 'T10: origem de agendamento duplicada');

    UPDATE CARTEIRA
    SET saldo = calcular_saldo_carteira(v_id_carteira) + 0.01
    WHERE id_carteira = v_id_carteira;
    CALL auditar_carteiras_usuarios();
    SELECT COUNT(*)
    INTO v_total
    FROM AUDITORIA_CARTEIRA
    WHERE id_carteira = v_id_carteira
      AND diferenca = 0.01;
    IF v_total <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: divergência de saldo não foi registrada.';
    END IF;
    SELECT 'PASSOU: divergência, Pix sem crédito e movimentações suspeitas detectados' AS teste;

    -- Limite mensal de faltas: primeira execução registra e a segunda não duplica.
    IF calcular_total_faltas(52, 8, 2026) <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: cálculo de faltas de referência.';
    END IF;
    CALL processar_faltas_mensais(8, 2026, 0);
    SELECT COUNT(*)
    INTO v_total
    FROM OCORRENCIA
    WHERE regra = 'Limite mensal de faltas'
      AND data_ocorrencia >= '2026-08-01'
      AND data_ocorrencia < '2026-09-01';
    IF v_total <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: ocorrências esperadas para faltas de agosto.';
    END IF;

    CALL processar_faltas_mensais(8, 2026, 0);
    SELECT COUNT(*)
    INTO v_total
    FROM OCORRENCIA
    WHERE regra = 'Limite mensal de faltas'
      AND data_ocorrencia >= '2026-08-01'
      AND data_ocorrencia < '2026-09-01';
    IF v_total <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: a segunda execução duplicou ocorrências.';
    END IF;
    SELECT 'PASSOU: faltas contadas e ocorrências sem duplicidade' AS teste;

    -- Entradas inválidas devem devolver SQLSTATE 45000.
    SET v_erro_capturado = 0;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_erro_capturado = 1;
        CALL processar_faltas_mensais(0, 2026, 1);
    END;
    IF v_erro_capturado = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: mês inválido não foi recusado.';
    END IF;

    SET v_erro_capturado = 0;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_erro_capturado = 1;
        CALL processar_faltas_mensais(8, 2026, -1);
    END;
    IF v_erro_capturado = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Falhou: limite negativo não foi recusado.';
    END IF;
    SELECT 'PASSOU: parâmetros inválidos recusados com SQLSTATE 45000' AS teste;
END$$

DELIMITER ;

CALL sp_testes_obrigatorios();
DROP PROCEDURE `sp_testes_obrigatorios`;

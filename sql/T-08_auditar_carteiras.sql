USE ru_ufrb;

DROP PROCEDURE IF EXISTS `auditar_carteiras_usuarios`;
DROP FUNCTION IF EXISTS `calcular_saldo_carteira`;

DELIMITER $$

CREATE FUNCTION `calcular_saldo_carteira`(p_id_carteira INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_saldo DECIMAL(12,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(
        CASE
            WHEN m.tipo = 'CREDITO'
             AND m.id_pagamento IS NOT NULL
             AND p.status = 'CONFIRMADO'
                THEN m.valor
            WHEN m.tipo = 'DEBITO'
             AND m.id_agendamento IS NOT NULL
             AND a.status IN ('AGENDADO', 'ATENDIDO')
                THEN -m.valor
            ELSE 0.00
        END
    ), 0.00)
    INTO v_saldo
    FROM MOVIMENTACAO m
    LEFT JOIN PAGAMENTO_PIX p ON p.id_pagamento = m.id_pagamento
    LEFT JOIN AGENDAMENTO a ON a.id_agendamento = m.id_agendamento
    WHERE m.id_carteira = p_id_carteira;

    RETURN v_saldo;
END$$

CREATE PROCEDURE `auditar_carteiras_usuarios`()
BEGIN
    DECLARE v_fim_carteiras TINYINT DEFAULT 0;
    DECLARE v_id_carteira INT;
    DECLARE v_id_usuario INT;
    DECLARE v_saldo_armazenado DECIMAL(12,2);
    DECLARE v_saldo_calculado DECIMAL(12,2);
    DECLARE v_diferenca DECIMAL(12,2);
    DECLARE v_carteiras_auditadas INT DEFAULT 0;
    DECLARE v_carteiras_consistentes INT DEFAULT 0;
    DECLARE v_carteiras_inconsistentes INT DEFAULT 0;
    DECLARE v_pagamentos_sem_credito INT DEFAULT 0;
    DECLARE v_movimentacoes_suspeitas INT DEFAULT 0;
    DECLARE v_pagamentos_wallet INT DEFAULT 0;
    DECLARE v_suspeitas_movimentacao INT DEFAULT 0;
    DECLARE v_movimentacoes_duplicadas INT DEFAULT 0;
    DECLARE v_id_movimentacao BIGINT;
    DECLARE v_tipo VARCHAR(255);
    DECLARE v_id_pagamento INT;
    DECLARE v_status_pagamento VARCHAR(255);
    DECLARE v_id_agendamento INT;
    DECLARE v_status_agendamento VARCHAR(255);

    DECLARE cur_carteiras CURSOR FOR
        SELECT id_carteira, id_usuario, saldo
        FROM CARTEIRA
        ORDER BY id_carteira;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_carteiras = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    OPEN cur_carteiras;

    loop_carteiras: LOOP
        FETCH cur_carteiras
        INTO v_id_carteira, v_id_usuario, v_saldo_armazenado;

        IF v_fim_carteiras = 1 THEN
            LEAVE loop_carteiras;
        END IF;

        SET v_carteiras_auditadas = v_carteiras_auditadas + 1;
        SET v_saldo_calculado = calcular_saldo_carteira(v_id_carteira);
        SET v_diferenca = v_saldo_armazenado - v_saldo_calculado;

        IF v_diferenca = 0.00 THEN
            SET v_carteiras_consistentes = v_carteiras_consistentes + 1;
        ELSE
            SET v_carteiras_inconsistentes = v_carteiras_inconsistentes + 1;
            INSERT INTO AUDITORIA_CARTEIRA
                (id_carteira, id_usuario, saldo_armazenado, saldo_calculado, diferenca, descricao)
            VALUES
                (v_id_carteira, v_id_usuario, v_saldo_armazenado, v_saldo_calculado, v_diferenca,
                 CONCAT('Divergência: saldo armazenado menos saldo calculado = ', v_diferenca));
        END IF;

        SELECT COUNT(*)
        INTO v_pagamentos_wallet
        FROM PAGAMENTO_PIX p
        WHERE p.id_carteira = v_id_carteira
          AND p.status = 'CONFIRMADO'
          AND NOT EXISTS (
              SELECT 1
              FROM MOVIMENTACAO m
              WHERE m.id_pagamento = p.id_pagamento
                AND m.tipo = 'CREDITO'
          );
        SET v_pagamentos_sem_credito = v_pagamentos_sem_credito + v_pagamentos_wallet;

        SET v_suspeitas_movimentacao = 0;
        BEGIN
            DECLARE v_fim_movimentacoes TINYINT DEFAULT 0;
            DECLARE cur_movimentacoes CURSOR FOR
                SELECT m.id_movimentacao,
                       m.tipo,
                       m.id_pagamento,
                       p.status,
                       m.id_agendamento,
                       a.status
                FROM MOVIMENTACAO m
                LEFT JOIN PAGAMENTO_PIX p ON p.id_pagamento = m.id_pagamento
                LEFT JOIN AGENDAMENTO a ON a.id_agendamento = m.id_agendamento
                WHERE m.id_carteira = v_id_carteira
                ORDER BY m.id_movimentacao;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_movimentacoes = 1;

            OPEN cur_movimentacoes;
            loop_movimentacoes: LOOP
                FETCH cur_movimentacoes
                INTO v_id_movimentacao, v_tipo, v_id_pagamento, v_status_pagamento,
                     v_id_agendamento, v_status_agendamento;

                IF v_fim_movimentacoes = 1 THEN
                    LEAVE loop_movimentacoes;
                END IF;

                IF v_tipo = 'CREDITO'
                   AND (v_id_pagamento IS NULL OR v_status_pagamento IS NULL
                        OR v_status_pagamento <> 'CONFIRMADO') THEN
                    SET v_suspeitas_movimentacao = v_suspeitas_movimentacao + 1;
                ELSEIF v_tipo = 'DEBITO'
                   AND (v_id_agendamento IS NULL OR v_status_agendamento IS NULL
                        OR v_status_agendamento NOT IN ('AGENDADO', 'ATENDIDO')) THEN
                    SET v_suspeitas_movimentacao = v_suspeitas_movimentacao + 1;
                ELSEIF v_tipo NOT IN ('CREDITO', 'DEBITO') THEN
                    SET v_suspeitas_movimentacao = v_suspeitas_movimentacao + 1;
                END IF;
            END LOOP;
            CLOSE cur_movimentacoes;
        END;

        SELECT COALESCE(SUM(duplicadas.quantidade - 1), 0)
        INTO v_movimentacoes_duplicadas
        FROM (
            SELECT COUNT(*) AS quantidade
            FROM MOVIMENTACAO
            WHERE id_carteira = v_id_carteira
              AND id_pagamento IS NOT NULL
            GROUP BY id_pagamento
            HAVING COUNT(*) > 1
            UNION ALL
            SELECT COUNT(*) AS quantidade
            FROM MOVIMENTACAO
            WHERE id_carteira = v_id_carteira
              AND id_agendamento IS NOT NULL
            GROUP BY id_agendamento
            HAVING COUNT(*) > 1
        ) AS duplicadas;

        SET v_movimentacoes_suspeitas = v_movimentacoes_suspeitas
            + v_suspeitas_movimentacao + v_movimentacoes_duplicadas;
    END LOOP;

    CLOSE cur_carteiras;
    COMMIT;

    SELECT v_carteiras_auditadas AS carteiras_auditadas,
           v_carteiras_consistentes AS carteiras_consistentes,
           v_carteiras_inconsistentes AS carteiras_inconsistentes,
           v_pagamentos_sem_credito AS pagamentos_confirmados_sem_credito,
           v_movimentacoes_suspeitas AS movimentacoes_suspeitas;
END$$

DELIMITER ;

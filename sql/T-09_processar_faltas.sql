USE ru_ufrb;

DROP PROCEDURE IF EXISTS `processar_faltas_mensais`;
DROP FUNCTION IF EXISTS `calcular_total_faltas`;

DELIMITER $$

CREATE FUNCTION `calcular_total_faltas`(
    p_id_usuario INT,
    p_mes INT,
    p_ano INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_data_inicio DATE;
    DECLARE v_data_fim DATE;
    DECLARE v_total_faltas INT DEFAULT 0;

    IF p_mes < 1 OR p_mes > 12 OR p_ano < 1 THEN
        RETURN 0;
    END IF;

    SET v_data_inicio = STR_TO_DATE(
        CONCAT(p_ano, '-', LPAD(p_mes, 2, '0'), '-01'), '%Y-%m-%d'
    );
    SET v_data_fim = DATE_ADD(v_data_inicio, INTERVAL 1 MONTH);

    SELECT COUNT(*)
    INTO v_total_faltas
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.id_usuario = p_id_usuario
      AND h.data >= v_data_inicio
      AND h.data < v_data_fim
      AND a.status IN ('AGENDADO', 'FALTA')
      AND NOT EXISTS (
          SELECT 1
          FROM REGISTRO_ACESSO r
          WHERE r.id_agendamento = a.id_agendamento
            AND r.tipo_evento = 'ENTRADA'
      );

    RETURN v_total_faltas;
END$$

CREATE PROCEDURE `processar_faltas_mensais`(
    IN p_mes INT,
    IN p_ano INT,
    IN p_limite_faltas INT
)
BEGIN
    DECLARE v_data_inicio DATE;
    DECLARE v_data_fim DATE;
    DECLARE v_regra VARCHAR(255) DEFAULT 'Limite mensal de faltas';
    DECLARE v_id_usuario INT;
    DECLARE v_id_agendamento INT;
    DECLARE v_data_refeicao DATE;
    DECLARE v_status_agendamento VARCHAR(255);
    DECLARE v_fim_usuarios TINYINT DEFAULT 0;
    DECLARE v_usuarios_analisados INT DEFAULT 0;
    DECLARE v_faltas_contabilizadas INT DEFAULT 0;
    DECLARE v_ocorrencias_registradas INT DEFAULT 0;
    DECLARE v_usuarios_acima_limite INT DEFAULT 0;
    DECLARE v_faltas_cursor INT DEFAULT 0;
    DECLARE v_faltas_usuario INT DEFAULT 0;
    DECLARE v_ocorrencia_existente INT DEFAULT 0;

    DECLARE cur_usuarios CURSOR FOR
        SELECT DISTINCT a.id_usuario
        FROM AGENDAMENTO a
        JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
        WHERE h.data >= v_data_inicio
          AND h.data < v_data_fim
          AND a.status IN ('AGENDADO', 'ATENDIDO', 'FALTA')
        ORDER BY a.id_usuario;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_usuarios = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_mes < 1 OR p_mes > 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O mês deve estar entre 1 e 12.';
    END IF;
    IF p_ano < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O ano deve ser positivo.';
    END IF;
    IF p_limite_faltas < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O limite de faltas não pode ser negativo.';
    END IF;

    SET v_data_inicio = STR_TO_DATE(
        CONCAT(p_ano, '-', LPAD(p_mes, 2, '0'), '-01'), '%Y-%m-%d'
    );
    SET v_data_fim = DATE_ADD(v_data_inicio, INTERVAL 1 MONTH);

    START TRANSACTION;
    OPEN cur_usuarios;

    loop_usuarios: LOOP
        FETCH cur_usuarios INTO v_id_usuario;
        IF v_fim_usuarios = 1 THEN
            LEAVE loop_usuarios;
        END IF;

        SET v_usuarios_analisados = v_usuarios_analisados + 1;
        SET v_faltas_cursor = 0;

        BEGIN
            DECLARE v_fim_agendamentos TINYINT DEFAULT 0;
            DECLARE cur_agendamentos CURSOR FOR
                SELECT a.id_agendamento, h.data, a.status
                FROM AGENDAMENTO a
                JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
                WHERE a.id_usuario = v_id_usuario
                  AND h.data >= v_data_inicio
                  AND h.data < v_data_fim
                  AND a.status IN ('AGENDADO', 'FALTA')
                  AND NOT EXISTS (
                      SELECT 1
                      FROM REGISTRO_ACESSO r
                      WHERE r.id_agendamento = a.id_agendamento
                        AND r.tipo_evento = 'ENTRADA'
                  )
                ORDER BY h.data, a.id_agendamento;
            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_agendamentos = 1;

            OPEN cur_agendamentos;
            loop_agendamentos: LOOP
                FETCH cur_agendamentos
                INTO v_id_agendamento, v_data_refeicao, v_status_agendamento;
                IF v_fim_agendamentos = 1 THEN
                    LEAVE loop_agendamentos;
                END IF;

                -- D10 é proposta aguardando confirmação da equipe.
                SET v_faltas_cursor = v_faltas_cursor + 1;
            END LOOP;
            CLOSE cur_agendamentos;
        END;

        SET v_faltas_usuario = calcular_total_faltas(v_id_usuario, p_mes, p_ano);
        IF v_faltas_usuario <> v_faltas_cursor THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'A contagem de faltas do cursor divergiu da função.';
        END IF;
        SET v_faltas_contabilizadas = v_faltas_contabilizadas + v_faltas_usuario;

        IF v_faltas_usuario > p_limite_faltas THEN
            SET v_usuarios_acima_limite = v_usuarios_acima_limite + 1;

            SELECT COUNT(*)
            INTO v_ocorrencia_existente
            FROM OCORRENCIA o
            WHERE o.id_usuario = v_id_usuario
              AND o.regra = v_regra
              AND o.data_ocorrencia >= v_data_inicio
              AND o.data_ocorrencia < v_data_fim;

            IF v_ocorrencia_existente = 0 THEN
                INSERT INTO OCORRENCIA
                    (id_usuario, id_registro, id_funcionario, data_ocorrencia,
                     descricao, regra, status)
                VALUES
                    (v_id_usuario, NULL, NULL, v_data_inicio,
                     CONCAT('Usuário teve ', v_faltas_usuario,
                            ' faltas no mês ', LPAD(p_mes, 2, '0'), '/', p_ano,
                            ', acima do limite de ', p_limite_faltas, '.'),
                     v_regra, 'ABERTA');
                SET v_ocorrencias_registradas = v_ocorrencias_registradas + 1;
            END IF;
        END IF;
    END LOOP;

    CLOSE cur_usuarios;
    COMMIT;

    SELECT v_usuarios_analisados AS usuarios_analisados,
           v_faltas_contabilizadas AS faltas_contabilizadas,
           v_ocorrencias_registradas AS ocorrencias_registradas,
           v_usuarios_acima_limite AS usuarios_acima_limite;
END$$

DELIMITER ;

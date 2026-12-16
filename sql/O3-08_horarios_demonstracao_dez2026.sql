-- Horários fictícios para testar agendamentos entre 15 e 20/12/2026.
-- Pode ser executado novamente: não duplica o mesmo tipo, data e faixa de horário.
USE ru_ufrb;

START TRANSACTION;

INSERT INTO HORARIO_ATENDIMENTO
    (id_tipo, `data`, inicio, termino, capacidade_maxima, status)
SELECT t.id_tipo, d.dia, p.inicio, p.termino, p.capacidade, 'ABERTO'
FROM (
    SELECT DATE('2026-12-15') AS dia UNION ALL
    SELECT DATE('2026-12-16') UNION ALL
    SELECT DATE('2026-12-17') UNION ALL
    SELECT DATE('2026-12-18') UNION ALL
    SELECT DATE('2026-12-19') UNION ALL
    SELECT DATE('2026-12-20')
) AS d
CROSS JOIN (
    SELECT 1 AS id_tipo, TIME('11:00:00') AS inicio,
           TIME('13:30:00') AS termino, 300 AS capacidade
    UNION ALL
    SELECT 2, TIME('17:30:00'), TIME('19:30:00'), 220
) AS p
JOIN TIPO_REFEICAO AS t ON t.id_tipo = p.id_tipo
WHERE NOT EXISTS (
    SELECT 1
    FROM HORARIO_ATENDIMENTO AS h
    WHERE h.id_tipo = t.id_tipo
      AND h.`data` = d.dia
      AND h.inicio = p.inicio
      AND h.termino = p.termino
);

COMMIT;

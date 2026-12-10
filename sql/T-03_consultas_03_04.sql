USE ru_ufrb;

-- 3. Horários com reservas acima da média da modalidade (D8 é proposta).
WITH reservas_por_horario AS (
    SELECT h.id_horario,
           h.id_tipo,
           t.nome AS tipo_refeicao,
           h.data,
           h.inicio,
           h.capacidade_maxima AS vagas_ofertadas,
           COUNT(a.id_agendamento) AS reservas_confirmadas
    FROM HORARIO_ATENDIMENTO h
    JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
    LEFT JOIN AGENDAMENTO a
           ON a.id_horario = h.id_horario
          AND a.status IN ('AGENDADO', 'ATENDIDO')
    WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'
    GROUP BY h.id_horario, h.id_tipo, t.nome, h.data, h.inicio, h.capacidade_maxima
),
reservas_com_media AS (
    SELECT r.*,
           AVG(r.reservas_confirmadas) OVER (PARTITION BY r.id_tipo) AS media_modalidade
    FROM reservas_por_horario r
)
SELECT data,
       inicio,
       tipo_refeicao,
       vagas_ofertadas,
       reservas_confirmadas,
       vagas_ofertadas - reservas_confirmadas AS vagas_disponiveis,
       ROUND(100.0 * reservas_confirmadas / NULLIF(vagas_ofertadas, 0), 1) AS taxa_ocupacao_pct
FROM reservas_com_media
WHERE reservas_confirmadas > media_modalidade
ORDER BY tipo_refeicao, data, inicio;

-- 4. Usuários com pelo menos cinco refeições e nenhuma ocorrência no semestre.
WITH refeicoes_realizadas AS (
    SELECT a.id_agendamento,
           a.id_usuario
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.status = 'ATENDIDO'
      AND h.data BETWEEN '2026-08-01' AND '2026-12-31'
),
permanencia_por_refeicao AS (
    SELECT r.id_agendamento,
           TIMESTAMPDIFF(
               MINUTE,
               MIN(CASE WHEN r.tipo_evento = 'ENTRADA' THEN r.data_hora END),
               MAX(CASE WHEN r.tipo_evento = 'SAIDA' THEN r.data_hora END)
           ) AS minutos
    FROM REGISTRO_ACESSO r
    GROUP BY r.id_agendamento
)
SELECT u.nome AS usuario,
       c.nome AS categoria,
       COUNT(DISTINCT f.id_agendamento) AS refeicoes_realizadas,
       ROUND(AVG(p.minutos), 1) AS tempo_medio_permanencia_min
FROM refeicoes_realizadas f
JOIN USUARIO u ON u.id_usuario = f.id_usuario
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
LEFT JOIN permanencia_por_refeicao p ON p.id_agendamento = f.id_agendamento
WHERE NOT EXISTS (
    SELECT 1
    FROM OCORRENCIA o
    WHERE o.id_usuario = u.id_usuario
)
GROUP BY u.id_usuario, u.nome, c.nome
HAVING COUNT(DISTINCT f.id_agendamento) >= 5
ORDER BY refeicoes_realizadas DESC, u.nome;

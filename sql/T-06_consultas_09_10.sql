USE ru_ufrb;

-- 9. Carteiras com créditos confirmados e todos os débitos ligados a refeições realizadas.
SELECT u.nome AS usuario,
       ca.saldo AS saldo_atual,
       SUM(CASE WHEN m.tipo = 'CREDITO' THEN m.valor ELSE 0 END) AS total_creditos,
       SUM(CASE WHEN m.tipo = 'DEBITO' THEN m.valor ELSE 0 END) AS total_debitos,
       COUNT(DISTINCT CASE WHEN m.tipo = 'DEBITO' AND a.status = 'ATENDIDO'
                           THEN a.id_agendamento END) AS refeicoes_realizadas
FROM CARTEIRA ca
JOIN USUARIO u ON u.id_usuario = ca.id_usuario
JOIN MOVIMENTACAO m ON m.id_carteira = ca.id_carteira
LEFT JOIN PAGAMENTO_PIX p ON p.id_pagamento = m.id_pagamento
LEFT JOIN AGENDAMENTO a ON a.id_agendamento = m.id_agendamento
GROUP BY ca.id_carteira, u.id_usuario, u.nome, ca.saldo
HAVING SUM(m.tipo = 'CREDITO') > 0
   AND SUM(m.tipo = 'DEBITO') > 0
   AND SUM(m.tipo = 'CREDITO'
           AND m.id_pagamento IS NOT NULL
           AND p.status = 'CONFIRMADO') = SUM(m.tipo = 'CREDITO')
   AND SUM(m.tipo = 'DEBITO'
           AND m.id_agendamento IS NOT NULL
           AND a.status = 'ATENDIDO') = SUM(m.tipo = 'DEBITO')
   AND NOT EXISTS (
       SELECT 1
       FROM PAGAMENTO_PIX p2
       WHERE p2.id_carteira = ca.id_carteira
         AND p2.status IN ('AGUARDANDO_CONFERENCIA', 'REJEITADO')
   )
ORDER BY u.nome;

-- 10. Usuários que cumprem simultaneamente os cinco critérios do enunciado.
WITH meses_com_horario AS (
    SELECT COUNT(DISTINCT DATE_FORMAT(h.data, '%Y-%m')) AS total_meses
    FROM HORARIO_ATENDIMENTO h
    WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'
),
refeicoes_usuario AS (
    SELECT u.id_usuario,
           u.id_categoria,
           COUNT(DISTINCT CASE
               WHEN a.status IN ('AGENDADO', 'ATENDIDO') AND h.id_horario IS NOT NULL
               THEN a.id_agendamento END) AS total_agendamentos,
           COUNT(DISTINCT CASE
               WHEN a.status = 'ATENDIDO' AND h.id_horario IS NOT NULL
               THEN a.id_agendamento END) AS total_refeicoes,
           COUNT(DISTINCT CASE
               WHEN a.status IN ('AGENDADO', 'ATENDIDO') AND h.id_horario IS NOT NULL
               THEN DATE_FORMAT(h.data, '%Y-%m') END) AS meses_com_agendamento
    FROM USUARIO u
    LEFT JOIN AGENDAMENTO a ON a.id_usuario = u.id_usuario
                           AND a.status IN ('AGENDADO', 'ATENDIDO')
    LEFT JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
                                    AND h.data BETWEEN '2026-08-01' AND '2026-12-31'
    GROUP BY u.id_usuario, u.id_categoria
),
medias_categoria AS (
    SELECT id_categoria, AVG(total_refeicoes) AS media_refeicoes
    FROM refeicoes_usuario
    GROUP BY id_categoria
),
saldo_creditos AS (
    SELECT ca.id_carteira,
           ca.id_usuario,
           ca.saldo,
           SUM(CASE WHEN m.tipo = 'CREDITO' THEN m.valor ELSE 0 END) AS total_creditos
    FROM CARTEIRA ca
    LEFT JOIN MOVIMENTACAO m ON m.id_carteira = ca.id_carteira
    GROUP BY ca.id_carteira, ca.id_usuario, ca.saldo
),
pix_confirmados AS (
    SELECT p.id_carteira,
           COUNT(DISTINCT DATE(p.data_pagamento)) AS datas_pix_confirmado
    FROM PAGAMENTO_PIX p
    WHERE p.status = 'CONFIRMADO'
    GROUP BY p.id_carteira
)
SELECT u.nome AS usuario,
       c.nome AS categoria,
       r.total_agendamentos,
       r.total_refeicoes,
       ROUND(100.0 * r.total_refeicoes / NULLIF(r.total_agendamentos, 0), 1) AS comparecimento_pct,
       sc.saldo AS saldo_atual,
       sc.total_creditos
FROM refeicoes_usuario r
JOIN USUARIO u ON u.id_usuario = r.id_usuario
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
JOIN medias_categoria mc ON mc.id_categoria = u.id_categoria
JOIN saldo_creditos sc ON sc.id_usuario = u.id_usuario
JOIN pix_confirmados pc ON pc.id_carteira = sc.id_carteira
WHERE r.meses_com_agendamento >= 0.60 * (SELECT total_meses FROM meses_com_horario)
  AND r.total_refeicoes > mc.media_refeicoes
  AND NOT EXISTS (
      SELECT 1
      FROM PENALIDADE pe
      JOIN OCORRENCIA o ON o.id_ocorrencia = pe.id_ocorrencia
      WHERE o.id_usuario = u.id_usuario
  )
  AND sc.saldo > (
      SELECT AVG(sc2.saldo)
      FROM CARTEIRA sc2
      JOIN USUARIO u2 ON u2.id_usuario = sc2.id_usuario
      WHERE u2.id_categoria = u.id_categoria
  )
  AND pc.datas_pix_confirmado >= 3
ORDER BY c.nome, u.nome;

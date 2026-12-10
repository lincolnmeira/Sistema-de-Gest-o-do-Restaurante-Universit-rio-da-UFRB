USE ru_ufrb;

-- 1° CONSULTA: Análise de utilização por categoria de usuário 
WITH por_categoria AS (
     SELECT c.id_categoria , c.nome AS categoria, 
			COUNT(DISTINCT CASE WHEN a.status IN ('AGENDADO', 'ATENDIDO') THEN u.id_usuario END) AS usuarios_com_agendamento,
            SUM(a.status = 'ATENDIDO' ) AS refeicoes_realizadas
		
        FROM CATEGORIA_USUARIO c
        JOIN USUARIO u  ON  u.id_categoria = c.id_categoria
        JOIN AGENDAMENTO a ON a.id_usuario = u.id_usuario
        JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
        WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'  -- periodo do semestre
        GROUP BY c.id_categoria, c.nome
)
SELECT categoria, usuarios_com_agendamento, refeicoes_realizadas
FROM por_categoria
WHERE refeicoes_realizadas >  (SELECT  AVG(refeicoes_realizadas) FROM por_categoria)
ORDER BY refeicoes_realizadas DESC;

-- 2ª CONSULTA: Usuários com utilização financeira diversificada
USE ru_ufrb;

WITH pix AS (
    -- datas distintas com Pix confirmado, por carteira
    SELECT p.id_carteira,
           COUNT(DISTINCT DATE(p.data_pagamento)) AS datas_pix
    FROM PAGAMENTO_PIX p
    WHERE p.status = 'CONFIRMADO'
    GROUP BY p.id_carteira
),
debitos AS (
    -- datas distintas de refeições pagas com crédito e total debitado
    SELECT m.id_carteira,
           COUNT(DISTINCT h.data) AS datas_refeicao,
           SUM(m.valor)           AS total_debitos
    FROM MOVIMENTACAO m
    JOIN AGENDAMENTO a         ON a.id_agendamento = m.id_agendamento
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE m.tipo = 'DEBITO'
    GROUP BY m.id_carteira
),
creditos AS (
    -- total de créditos recebidos
    SELECT m.id_carteira,
           SUM(m.valor) AS total_creditos
    FROM MOVIMENTACAO m
    WHERE m.tipo = 'CREDITO'
    GROUP BY m.id_carteira
)
SELECT u.nome                AS usuario,
       c.nome                AS categoria,
       ca.saldo              AS saldo_atual,
       cr.total_creditos     AS total_creditos_recebidos,
       d.total_debitos       AS total_debitos_realizados
FROM CARTEIRA ca
JOIN USUARIO u            ON u.id_usuario = ca.id_usuario
JOIN CATEGORIA_USUARIO c  ON c.id_categoria = u.id_categoria
JOIN pix px               ON px.id_carteira = ca.id_carteira
JOIN debitos d            ON d.id_carteira = ca.id_carteira
JOIN creditos cr          ON cr.id_carteira = ca.id_carteira
WHERE px.datas_pix >= 3
  AND d.datas_refeicao >= 4
ORDER BY u.nome;

-- 3ª CONSULTA: Horários com demanda superior à média da mesma modalidade
USE ru_ufrb;

WITH por_horario AS (
    SELECT h.id_horario, h.id_tipo, t.nome AS tipo_refeicao, h.data, h.inicio, h.capacidade_maxima AS vagas_ofertadas,
           COUNT(a.id_agendamento) AS reservas_confirmadas
    FROM HORARIO_ATENDIMENTO h
    JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
    LEFT JOIN AGENDAMENTO a ON a.id_horario = h.id_horario
                           AND a.status IN ('AGENDADO', 'ATENDIDO')
    GROUP BY h.id_horario, h.id_tipo, t.nome, h.data, h.inicio, h.capacidade_maxima
),
com_media AS (
    SELECT ph.*,
           AVG(reservas_confirmadas) OVER (PARTITION BY id_tipo) AS media_do_tipo
    FROM por_horario ph
)
SELECT data, inicio AS horario_inicio, tipo_refeicao, vagas_ofertadas, reservas_confirmadas,
       vagas_ofertadas - reservas_confirmadas            AS vagas_disponiveis,
       ROUND(reservas_confirmadas / vagas_ofertadas * 100, 1) AS taxa_ocupacao_pct
FROM com_media
WHERE reservas_confirmadas > media_do_tipo
ORDER BY tipo_refeicao, data, inicio;

-- 4ª CONSULTA:  Usuários que nunca apresentaram problemas de utilização
USE ru_ufrb;

WITH refeicoes AS (
    -- refeições efetivamente realizadas no semestre
    SELECT a.id_agendamento,
           a.id_usuario
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.status = 'ATENDIDO'
      AND h.data BETWEEN '2026-08-01' AND '2026-12-31'   -- semestre
),
permanencia AS (
    -- tempo de permanência (em minutos) de cada agendamento: saída - entrada
    SELECT r.id_agendamento,
           TIMESTAMPDIFF(
               MINUTE,
               MIN(CASE WHEN r.tipo_evento = 'ENTRADA' THEN r.data_hora END),
               MAX(CASE WHEN r.tipo_evento = 'SAIDA'   THEN r.data_hora END)
           ) AS minutos
    FROM REGISTRO_ACESSO r
    GROUP BY r.id_agendamento
)
SELECT u.nome                         AS usuario,
       c.nome                         AS categoria,
       COUNT(rf.id_agendamento)       AS refeicoes_realizadas,
       ROUND(AVG(p.minutos), 1)       AS tempo_medio_permanencia_min
FROM refeicoes rf
JOIN USUARIO u            ON u.id_usuario = rf.id_usuario
JOIN CATEGORIA_USUARIO c  ON c.id_categoria = u.id_categoria
LEFT JOIN permanencia p   ON p.id_agendamento = rf.id_agendamento
WHERE NOT EXISTS (
    SELECT 1
    FROM OCORRENCIA o
    WHERE o.id_usuario = u.id_usuario
)
GROUP BY u.id_usuario, u.nome, c.nome
HAVING COUNT(rf.id_agendamento) >= 5
ORDER BY refeicoes_realizadas DESC, u.nome;

-- 5ª CONSULTA: Pagamentos com comportamento financeiro atípico
USE ru_ufrb;

SELECT u.nome AS usuario, c.nome AS categoria, MAX(p.valor) AS maior_pagamento_confirmado,
       ca.saldo                  AS saldo_atual,
       (SELECT ROUND(AVG(ca2.saldo), 2)
        FROM CARTEIRA ca2
        JOIN USUARIO u2 ON u2.id_usuario = ca2.id_usuario
        WHERE u2.id_categoria = u.id_categoria) AS media_saldo_categoria
FROM USUARIO u
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
JOIN CARTEIRA ca         ON ca.id_usuario = u.id_usuario
JOIN PAGAMENTO_PIX p     ON p.id_carteira = ca.id_carteira
                        AND p.status = 'CONFIRMADO'
WHERE
  -- (a) existe pelo menos um pagamento confirmado acima da média de pagamentos da categoria
  EXISTS (
      SELECT 1
      FROM PAGAMENTO_PIX p2
      JOIN CARTEIRA ca3 ON ca3.id_carteira = p2.id_carteira
      WHERE ca3.id_usuario = u.id_usuario
        AND p2.status = 'CONFIRMADO'
        AND p2.valor > (
            SELECT AVG(p3.valor)
            FROM PAGAMENTO_PIX p3
            JOIN CARTEIRA ca4 ON ca4.id_carteira = p3.id_carteira
            JOIN USUARIO u4   ON u4.id_usuario = ca4.id_usuario
            WHERE u4.id_categoria = u.id_categoria
              AND p3.status = 'CONFIRMADO'
        )
  )
  -- (b) saldo atual abaixo da média de saldos da categoria
  AND ca.saldo < (
        SELECT AVG(ca5.saldo)
        FROM CARTEIRA ca5
        JOIN USUARIO u5 ON u5.id_usuario = ca5.id_usuario
        WHERE u5.id_categoria = u.id_categoria
  )
GROUP BY u.id_usuario, u.nome, u.id_categoria, c.nome, ca.saldo
ORDER BY c.nome, u.nome;

-- 6. Funcionários com pelo menos três tipos de operação em dois meses.
WITH operacoes AS (
    SELECT id_funcionario, data_analise AS data_operacao, 'CONFERENCIA' AS tipo_operacao
    FROM CONFERENCIA
    UNION ALL
    SELECT id_funcionario, data_hora, 'ACESSO'
    FROM REGISTRO_ACESSO
    UNION ALL
    SELECT id_funcionario, data_ocorrencia, 'OCORRENCIA'
    FROM OCORRENCIA
    UNION ALL
    SELECT id_funcionario, data_aplicacao, 'PENALIDADE'
    FROM PENALIDADE
),
operacoes_semestre AS (
    SELECT id_funcionario,
           data_operacao,
           tipo_operacao
    FROM operacoes
    WHERE data_operacao >= '2026-08-01'
      AND data_operacao < '2027-01-01'
)
SELECT f.nome AS funcionario,
       p.nome AS perfil,
       SUM(o.tipo_operacao = 'CONFERENCIA') AS conferencias_pagamento,
       SUM(o.tipo_operacao = 'ACESSO') AS registros_acesso,
       SUM(o.tipo_operacao = 'OCORRENCIA') AS analises_ocorrencia,
       SUM(o.tipo_operacao = 'PENALIDADE') AS aplicacoes_penalidade
FROM FUNCIONARIO f
JOIN PERFIL_ACESSO p ON p.id_perfil = f.id_perfil
JOIN operacoes_semestre o ON o.id_funcionario = f.id_funcionario
GROUP BY f.id_funcionario, f.nome, p.nome
HAVING COUNT(DISTINCT o.tipo_operacao) >= 3
   AND COUNT(DISTINCT DATE_FORMAT(o.data_operacao, '%Y-%m')) >= 2
ORDER BY f.nome;


-- 7. Usuários presentes em todos os meses com horários que tiveram vagas.
-- O esquema não associa horários a categorias; os horários são considerados
-- disponíveis para todas as categorias quando sua capacidade não foi atingida.
USE ru_ufrb;

WITH meses_disponiveis AS (
    SELECT DISTINCT DATE_FORMAT(h.data, '%Y-%m') AS mes
    FROM HORARIO_ATENDIMENTO h
    WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'
      AND h.capacidade_maxima > (
          SELECT COUNT(*)
          FROM AGENDAMENTO a
          WHERE a.id_horario = h.id_horario
            AND a.status IN ('AGENDADO', 'ATENDIDO')
      )
),
refeicoes_semestre AS (
    SELECT a.id_agendamento,
           a.id_usuario,
           DATE_FORMAT(h.data, '%Y-%m') AS mes
    FROM AGENDAMENTO a
    JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
    WHERE a.status = 'ATENDIDO'
      AND h.data BETWEEN '2026-08-01' AND '2026-12-31'
),
totais_usuario AS (
    SELECT u.id_usuario,
           u.id_categoria,
           COUNT(DISTINCT r.id_agendamento) AS total_refeicoes,
           COUNT(DISTINCT r.mes) AS meses_com_refeicao
    FROM USUARIO u
    LEFT JOIN refeicoes_semestre r ON r.id_usuario = u.id_usuario
    GROUP BY u.id_usuario, u.id_categoria
)
SELECT u.nome AS usuario,
       c.nome AS categoria,
       t.meses_com_refeicao,
       t.total_refeicoes
FROM totais_usuario t
JOIN USUARIO u ON u.id_usuario = t.id_usuario
JOIN CATEGORIA_USUARIO c ON c.id_categoria = t.id_categoria
WHERE t.meses_com_refeicao = (SELECT COUNT(*) FROM meses_disponiveis)
  AND t.total_refeicoes > (
      SELECT AVG(t2.total_refeicoes)
      FROM totais_usuario t2
      WHERE t2.id_categoria = t.id_categoria
  )
ORDER BY c.nome, u.nome;

-- 8. Horários com refeições realizadas por todas as categorias de usuário.
SELECT h.data,
       t.nome AS tipo_refeicao,
       h.inicio,
       COUNT(DISTINCT a.id_agendamento) AS total_atendido
FROM HORARIO_ATENDIMENTO h
JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
JOIN AGENDAMENTO a ON a.id_horario = h.id_horario
                   AND a.status = 'ATENDIDO'
JOIN USUARIO u ON u.id_usuario = a.id_usuario
WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'
GROUP BY h.id_horario, h.data, t.nome, h.inicio
HAVING COUNT(DISTINCT u.id_categoria) = (SELECT COUNT(*) FROM CATEGORIA_USUARIO)
ORDER BY h.data, h.inicio;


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
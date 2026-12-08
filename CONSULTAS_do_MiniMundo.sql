USE ru_ufrb;

-- 1° CONSULTA: Análise de utilização por categoria de usuário 
WITH por_categoria AS (
     SELECT c.id_categoria , c.nome AS categoria, 
			COUNT(DISTINCT CASE WHEN a.status IN ('CONFIRMADO' , 'ATENDIDO') THEN u.id_usuario END) AS usuarios_com_agendamneto_confirmado,
            SUM(a.status = 'ATENDIDO' ) AS refeicoes_realizadas
		
        FROM categoria_usuario c 
        JOIN usuario u  ON  u.id_categoria = c.id_categoria
        JOIN agendamento a ON a.id_usuario = u.id_usuario
        JOIN horario_atendimento h ON h.id_horario = a.id_horario
        WHERE h.data BETWEEN '2026-08-01' AND '2026-12-31'  -- periodo do semestre
        GROUP BY c.id_categoria, c.nome
)
SELECT categoria, usuarios_com_agendamneto_confirmado, refeicoes_realizadas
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
    SELECT h.id_horario,
           h.id_tipo,
           t.nome                  AS tipo_refeicao,
           h.data,
           h.inicio,
           h.capacidade_maxima     AS vagas_ofertadas,
           COUNT(a.id_agendamento) AS reservas_confirmadas
    FROM HORARIO_ATENDIMENTO h
    JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
    LEFT JOIN AGENDAMENTO a ON a.id_horario = h.id_horario
                           AND a.status IN ('CONFIRMADO', 'ATENDIDO')
    GROUP BY h.id_horario, h.id_tipo, t.nome, h.data, h.inicio, h.capacidade_maxima
),
com_media AS (
    SELECT ph.*,
           AVG(reservas_confirmadas) OVER (PARTITION BY id_tipo) AS media_do_tipo
    FROM por_horario ph
)
SELECT data,
       inicio                                            AS horario_inicio,
       tipo_refeicao,
       vagas_ofertadas,
       reservas_confirmadas,
       vagas_ofertadas - reservas_confirmadas            AS vagas_disponiveis,
       ROUND(reservas_confirmadas / vagas_ofertadas * 100, 1) AS taxa_ocupacao_pct
FROM com_media
WHERE reservas_confirmadas > media_do_tipo
ORDER BY tipo_refeicao, data, inicio;




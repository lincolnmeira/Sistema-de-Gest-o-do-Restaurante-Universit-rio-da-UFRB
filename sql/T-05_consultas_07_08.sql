USE ru_ufrb;

-- 7. Usuários presentes em todos os meses com horários que tiveram vagas.
-- O esquema não associa horários a categorias; os horários são considerados
-- disponíveis para todas as categorias quando sua capacidade não foi atingida.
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

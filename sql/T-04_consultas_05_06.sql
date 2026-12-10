USE ru_ufrb;

-- 5. Pix acima da média da categoria e saldo abaixo da média da categoria.
SELECT u.id_usuario,
       u.nome AS usuario,
       c.nome AS categoria,
       MAX(p.valor) AS maior_pagamento_confirmado,
       ca.saldo AS saldo_atual,
       (
           SELECT AVG(ca2.saldo)
           FROM CARTEIRA ca2
           JOIN USUARIO u2 ON u2.id_usuario = ca2.id_usuario
           WHERE u2.id_categoria = u.id_categoria
       ) AS media_saldo_categoria
FROM USUARIO u
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
JOIN CARTEIRA ca ON ca.id_usuario = u.id_usuario
JOIN PAGAMENTO_PIX p
  ON p.id_carteira = ca.id_carteira
 AND p.status = 'CONFIRMADO'
WHERE ca.saldo < (
    SELECT AVG(ca3.saldo)
    FROM CARTEIRA ca3
    JOIN USUARIO u3 ON u3.id_usuario = ca3.id_usuario
    WHERE u3.id_categoria = u.id_categoria
)
AND EXISTS (
    SELECT 1
    FROM PAGAMENTO_PIX p2
    JOIN CARTEIRA ca4 ON ca4.id_carteira = p2.id_carteira
    JOIN USUARIO u4 ON u4.id_usuario = ca4.id_usuario
    WHERE u4.id_usuario = u.id_usuario
      AND p2.status = 'CONFIRMADO'
      AND p2.valor > (
          SELECT AVG(p3.valor)
          FROM PAGAMENTO_PIX p3
          JOIN CARTEIRA ca5 ON ca5.id_carteira = p3.id_carteira
          JOIN USUARIO u5 ON u5.id_usuario = ca5.id_usuario
          WHERE u5.id_categoria = u.id_categoria
            AND p3.status = 'CONFIRMADO'
      )
)
GROUP BY u.id_usuario, u.nome, c.nome, ca.saldo, u.id_categoria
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

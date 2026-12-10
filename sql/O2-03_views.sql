USE ru_ufrb;

DROP VIEW IF EXISTS `vw_faltas_mensais`;
DROP VIEW IF EXISTS `vw_demanda_categoria`;
DROP VIEW IF EXISTS `vw_permanencia_refeicoes`;
DROP VIEW IF EXISTS `vw_pagamentos_pix_pendentes`;
DROP VIEW IF EXISTS `vw_extrato_carteira`;
DROP VIEW IF EXISTS `vw_carteira_resumo`;
DROP VIEW IF EXISTS `vw_funcionarios_ativos`;
DROP VIEW IF EXISTS `vw_usuarios_ativos`;
DROP VIEW IF EXISTS `vw_vagas_horarios`;

CREATE VIEW `vw_vagas_horarios` AS
SELECT h.id_horario, h.data, h.inicio, h.termino, t.id_tipo,
       t.nome AS tipo_refeicao, t.valor AS valor_refeicao,
       h.capacidade_maxima,
       COUNT(CASE WHEN a.status IN ('AGENDADO', 'ATENDIDO') THEN 1 END) AS reservas_ativas,
       GREATEST(h.capacidade_maxima - COUNT(CASE WHEN a.status IN ('AGENDADO', 'ATENDIDO') THEN 1 END), 0) AS vagas_disponiveis,
       h.status AS status_horario
FROM HORARIO_ATENDIMENTO h
JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
LEFT JOIN AGENDAMENTO a ON a.id_horario = h.id_horario
GROUP BY h.id_horario, h.data, h.inicio, h.termino, t.id_tipo,
         t.nome, t.valor, h.capacidade_maxima, h.status;

CREATE VIEW `vw_extrato_carteira` AS
SELECT m.id_movimentacao, c.id_carteira, c.id_usuario, u.nome AS usuario,
       m.data_hora, m.tipo, m.valor,
       CASE m.tipo WHEN 'CREDITO' THEN m.valor ELSE -m.valor END AS variacao_saldo,
       m.descricao, m.id_pagamento, m.id_agendamento
FROM MOVIMENTACAO m
JOIN CARTEIRA c ON c.id_carteira = m.id_carteira
JOIN USUARIO u ON u.id_usuario = c.id_usuario;

CREATE VIEW `vw_carteira_resumo` AS
SELECT c.id_carteira, c.id_usuario, u.nome AS usuario, c.saldo,
       c.data_criacao
FROM CARTEIRA c
JOIN USUARIO u ON u.id_usuario = c.id_usuario;

CREATE VIEW `vw_usuarios_ativos` AS
SELECT id_usuario, nome FROM USUARIO WHERE status = 'ATIVO';

CREATE VIEW `vw_funcionarios_ativos` AS
SELECT id_funcionario, nome FROM FUNCIONARIO WHERE status = 'ATIVO';

CREATE VIEW `vw_pagamentos_pix_pendentes` AS
SELECT p.id_pagamento, p.id_carteira, c.id_usuario, u.nome AS usuario,
       p.id_transacao_pix, p.valor, p.data_pagamento, p.comprovante, p.status
FROM PAGAMENTO_PIX p
JOIN CARTEIRA c ON c.id_carteira = p.id_carteira
JOIN USUARIO u ON u.id_usuario = c.id_usuario
WHERE p.status IN ('AGUARDANDO_CONFERENCIA', 'PENDENTE');

CREATE VIEW `vw_permanencia_refeicoes` AS
SELECT e.id_registro AS id_entrada, e.id_agendamento, a.id_usuario, u.nome AS usuario,
       c.id_categoria, c.nome AS categoria, h.data, t.nome AS tipo_refeicao,
       e.data_hora AS entrada,
       (SELECT MIN(s.data_hora)
        FROM REGISTRO_ACESSO s
        WHERE s.id_agendamento = e.id_agendamento
          AND s.tipo_evento = 'SAIDA'
          AND s.data_hora >= e.data_hora) AS saida,
       TIMESTAMPDIFF(MINUTE, e.data_hora,
         (SELECT MIN(s.data_hora)
          FROM REGISTRO_ACESSO s
          WHERE s.id_agendamento = e.id_agendamento
            AND s.tipo_evento = 'SAIDA'
            AND s.data_hora >= e.data_hora)) AS permanencia_minutos
FROM REGISTRO_ACESSO e
JOIN AGENDAMENTO a ON a.id_agendamento = e.id_agendamento
JOIN USUARIO u ON u.id_usuario = a.id_usuario
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
WHERE e.tipo_evento = 'ENTRADA';

CREATE VIEW `vw_demanda_categoria` AS
SELECT h.data, h.id_horario, t.id_tipo, t.nome AS tipo_refeicao,
       c.id_categoria, c.nome AS categoria,
       h.capacidade_maxima,
       COUNT(DISTINCT CASE WHEN a.status IN ('AGENDADO', 'ATENDIDO') THEN a.id_agendamento END) AS reservas_ativas,
       COUNT(DISTINCT CASE WHEN a.status = 'ATENDIDO' THEN a.id_agendamento END) AS refeicoes_atendidas
FROM HORARIO_ATENDIMENTO h
JOIN TIPO_REFEICAO t ON t.id_tipo = h.id_tipo
CROSS JOIN CATEGORIA_USUARIO c
LEFT JOIN USUARIO u ON u.id_categoria = c.id_categoria
LEFT JOIN AGENDAMENTO a ON a.id_horario = h.id_horario AND a.id_usuario = u.id_usuario
GROUP BY h.data, h.id_horario, t.id_tipo, t.nome, c.id_categoria,
         c.nome, h.capacidade_maxima;

CREATE VIEW `vw_faltas_mensais` AS
SELECT a.id_usuario, u.nome AS usuario, c.id_categoria, c.nome AS categoria,
       YEAR(h.data) AS ano, MONTH(h.data) AS mes,
       COUNT(DISTINCT a.id_agendamento) AS total_faltas
FROM AGENDAMENTO a
JOIN USUARIO u ON u.id_usuario = a.id_usuario
JOIN CATEGORIA_USUARIO c ON c.id_categoria = u.id_categoria
JOIN HORARIO_ATENDIMENTO h ON h.id_horario = a.id_horario
WHERE a.status IN ('AGENDADO', 'FALTA')
  AND NOT EXISTS (
      SELECT 1 FROM REGISTRO_ACESSO r
      WHERE r.id_agendamento = a.id_agendamento
        AND r.tipo_evento = 'ENTRADA'
  )
GROUP BY a.id_usuario, u.nome, c.id_categoria, c.nome, YEAR(h.data), MONTH(h.data);

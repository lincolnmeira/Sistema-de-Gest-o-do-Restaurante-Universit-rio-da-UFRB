-- Complemento fictício da massa de demonstração.
-- Executar depois de Banco_Restaurante_UFRB.sql e dados_exemplo_RU_UFRB.sql.
USE ru_ufrb;

START TRANSACTION;

INSERT INTO `HORARIO_ATENDIMENTO`
  (`id_horario`, `id_tipo`, `data`, `inicio`, `termino`, `capacidade_maxima`, `status`)
VALUES
  (13, 1, '2026-09-15', '11:00:00', '13:30:00', 120, 'ENCERRADO'),
  (14, 1, '2026-10-15', '11:00:00', '13:30:00', 120, 'ENCERRADO'),
  (15, 1, '2026-11-15', '11:00:00', '13:30:00', 120, 'ENCERRADO'),
  (16, 1, '2026-12-05', '11:00:00', '13:30:00', 120, 'ENCERRADO');

-- Setembro inclui usuários das quatro categorias no mesmo horário.
-- Ana (discente) tem refeições nos cinco meses do semestre.
INSERT INTO `AGENDAMENTO`
  (`id_agendamento`, `id_usuario`, `id_horario`, `data_solicitacao`, `status`, `codigo_qr`)
VALUES
  (113, 51, 13, '2026-09-14 09:00:00', 'ATENDIDO', 'RU-20260915-0113'),
  (114, 53, 13, '2026-09-14 09:10:00', 'ATENDIDO', 'RU-20260915-0114'),
  (115, 54, 13, '2026-09-14 09:20:00', 'ATENDIDO', 'RU-20260915-0115'),
  (116, 55, 13, '2026-09-14 09:30:00', 'ATENDIDO', 'RU-20260915-0116'),
  (117, 51, 14, '2026-10-14 09:00:00', 'ATENDIDO', 'RU-20261015-0117'),
  (118, 51, 15, '2026-11-14 09:00:00', 'ATENDIDO', 'RU-20261115-0118'),
  (119, 51, 16, '2026-12-04 09:00:00', 'ATENDIDO', 'RU-20261205-0119');

-- Um novo Pix confirmado registra conferência por funcionária em outubro.
INSERT INTO `PAGAMENTO_PIX`
  (`id_pagamento`, `id_carteira`, `id_transacao_pix`, `valor`, `data_pagamento`, `comprovante`, `status`)
VALUES
  (11, 6, 'PIX-ANA-20261001-A004', 40.00, '2026-10-01 10:00:00', 'pix_ana_004.pdf', 'CONFIRMADO');

INSERT INTO `CONFERENCIA`
  (`id_conferencia`, `id_pagamento`, `id_funcionario`, `data_analise`, `decisao`, `justificativa`)
VALUES
  (10, 11, 1, '2026-10-01 10:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.');

INSERT INTO `MOVIMENTACAO`
  (`id_movimentacao`, `id_carteira`, `id_pagamento`, `id_agendamento`, `data_hora`, `tipo`, `valor`, `descricao`)
VALUES
  (18, 6, 11, NULL, '2026-10-01 10:05:00', 'CREDITO', 40.00, 'Crédito referente ao Pix confirmado'),
  (19, 7, NULL, 109, '2026-08-10 09:10:00', 'DEBITO', 8.00, 'Reserva da refeição de 10/08/2026'),
  (20, 6, NULL, 113, '2026-09-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/09/2026'),
  (21, 8, NULL, 114, '2026-09-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/09/2026'),
  (22, 9, NULL, 115, '2026-09-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/09/2026'),
  (23, 10, NULL, 116, '2026-09-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/09/2026'),
  (24, 6, NULL, 117, '2026-10-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/10/2026'),
  (25, 6, NULL, 118, '2026-11-15 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 15/11/2026'),
  (26, 6, NULL, 119, '2026-12-05 10:50:00', 'DEBITO', 8.00, 'Débito da refeição de 05/12/2026');

-- Os registros de acesso são atribuídos à funcionária administradora (ID 1).
INSERT INTO `REGISTRO_ACESSO`
  (`id_registro`, `id_agendamento`, `id_funcionario`, `data_hora`, `tipo_evento`, `dispositivo`)
VALUES
  (112, 113, 1, '2026-09-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (113, 113, 1, '2026-09-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (114, 114, 1, '2026-09-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (115, 114, 1, '2026-09-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (116, 115, 1, '2026-09-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (117, 115, 1, '2026-09-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (118, 116, 1, '2026-09-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (119, 116, 1, '2026-09-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (120, 117, 1, '2026-10-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (121, 117, 1, '2026-10-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (122, 118, 1, '2026-11-15 11:05:00', 'ENTRADA', 'Leitor QR'),
  (123, 118, 1, '2026-11-15 11:35:00', 'SAIDA', 'Leitor QR'),
  (124, 119, 1, '2026-12-05 11:05:00', 'ENTRADA', 'Leitor QR'),
  (125, 119, 1, '2026-12-05 11:35:00', 'SAIDA', 'Leitor QR');

INSERT INTO `OCORRENCIA`
  (`id_ocorrencia`, `id_usuario`, `id_registro`, `id_funcionario`, `data_ocorrencia`, `descricao`, `regra`, `status`)
VALUES
  (2, 1, 3, 1, '2026-11-26 13:00:00', 'Ocorrência fictícia para demonstrar análise funcional.', 'Uso individual do código QR', 'PROCEDENTE');

INSERT INTO `PENALIDADE`
  (`id_penalidade`, `id_ocorrencia`, `id_funcionario`, `tipo`, `data_aplicacao`, `inicio_vigencia`, `fim_vigencia`, `justificativa`, `status`)
VALUES
  (2, 2, 1, 'Advertência', '2026-11-26', NULL, NULL, 'Penalidade fictícia revogada para demonstrar auditoria.', 'REVOGADA');

-- Reconcilia todas as carteiras sem modificar o razão imutável MOVIMENTACAO.
UPDATE `CARTEIRA` c
LEFT JOIN (
  SELECT `id_carteira`,
         SUM(CASE WHEN `tipo` = 'CREDITO' THEN `valor` ELSE -`valor` END) AS saldo_calculado
  FROM `MOVIMENTACAO`
  GROUP BY `id_carteira`
) m ON m.`id_carteira` = c.`id_carteira`
SET c.`saldo` = COALESCE(m.`saldo_calculado`, 0.00);

COMMIT;

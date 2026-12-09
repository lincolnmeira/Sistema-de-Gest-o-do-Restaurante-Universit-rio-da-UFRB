-- Dados ficticios para demonstracao do modelo do Restaurante Universitario.
-- Execute depois de Banco_Restaurante_UFRB.sql (MySQL 8+).
-- Os IDs sao informados explicitamente para manter as referencias previsiveis.

USE ru_ufrb;

START TRANSACTION;

INSERT INTO `CATEGORIA_USUARIO` (`id_categoria`, `nome`, `descricao`) VALUES
(1, 'Discente', 'Estudante regularmente matriculado na UFRB'),
(2, 'Docente', 'Servidor docente da UFRB'),
(3, 'Tecnico-administrativo', 'Servidor tecnico-administrativo da UFRB'),
(4, 'Visitante', 'Pessoa visitante autorizada a utilizar o RU');

INSERT INTO `PERFIL_ACESSO` (`id_perfil`, `nome`, `permissoes`) VALUES
(1, 'Administrador', 'Gerenciar usuarios, horarios, pagamentos, acessos e penalidades'),
(2, 'Atendente', 'Registrar acessos e consultar agendamentos'),
(3, 'Financeiro', 'Conferir pagamentos Pix e consultar carteiras');

INSERT INTO `TIPO_REFEICAO` (`id_tipo`, `nome`, `valor`, `descricao`) VALUES
(1, 'Almoco', 8.00, 'Refeicao do periodo do almoco'),
(2, 'Jantar', 6.00, 'Refeicao do periodo noturno');

INSERT INTO `FUNCIONARIO` (`id_funcionario`, `id_perfil`, `nome`, `email_institucional`, `identificacao`, `status`) VALUES
(1, 1, 'Mariana Souza', 'mariana.souza@ufrb.edu.br', 'SIAPE 100001', 'ATIVO'),
(2, 2, 'Joao Santos', 'joao.santos@ufrb.edu.br', 'SIAPE 100002', 'ATIVO'),
(3, 3, 'Aline Costa', 'aline.costa@ufrb.edu.br', 'SIAPE 100003', 'ATIVO');

INSERT INTO `HORARIO_ATENDIMENTO` (`id_horario`, `id_tipo`, `data`, `inicio`, `termino`, `capacidade_maxima`, `status`) VALUES
(1, 1, '2026-11-26', '11:00:00', '13:30:00', 300, 'ABERTO'),
(2, 2, '2026-11-26', '17:30:00', '19:30:00', 220, 'ABERTO'),
(3, 1, '2026-11-25', '11:00:00', '13:30:00', 300, 'ENCERRADO');

INSERT INTO `USUARIO` (`id_usuario`, `id_categoria`, `nome`, `email`, `contato`, `matricula_ou_siape`, `curso_ou_lotacao`, `identificacao_visitante`, `status`) VALUES
(1, 1, 'Lucas Almeida', 'lucas.almeida@aluno.ufrb.edu.br', '(75) 99911-2200', '202610001', 'Engenharia de Computacao', NULL, 'ATIVO'),
(2, 1, 'Beatriz Santos', 'beatriz.santos@aluno.ufrb.edu.br', '(75) 99922-3300', '202610002', 'Nutrição', NULL, 'ATIVO'),
(3, 2, 'Rafael Oliveira', 'rafael.oliveira@ufrb.edu.br', '(75) 99933-4400', 'SIAPE 200001', 'Centro de Ciencias Agrarias', NULL, 'ATIVO'),
(4, 3, 'Camila Ferreira', 'camila.ferreira@ufrb.edu.br', '(75) 99944-5500', 'SIAPE 200002', 'Biblioteca Universitaria', NULL, 'ATIVO'),
(5, 4, 'Pedro Lima', 'pedro.lima@email.com', '(75) 99955-6600', NULL, NULL, 'Visitante - evento academico 2026', 'ATIVO');

INSERT INTO `AGENDAMENTO` (`id_agendamento`, `id_usuario`, `id_horario`, `data_solicitacao`, `status`, `codigo_qr`) VALUES
(1, 1, 3, '2026-11-24 09:15:00', 'ATENDIDO', 'RU-20261125-0001'),
(2, 1, 1, '2026-11-25 08:10:00', 'AGENDADO', 'RU-20261126-0002'),
(3, 3, 1, '2026-11-25 08:25:00', 'AGENDADO', 'RU-20261126-0003'),
(4, 2, 2, '2026-11-25 09:00:00', 'CANCELADO', 'RU-20261126-0004');

INSERT INTO `AUDITORIA` (`id_auditoria`, `id_funcionario`, `operacao`, `entidade_afetada`, `id_registro_afetado`, `data_hora`, `detalhes`) VALUES
(1, 1, 'CADASTRO', 'HORARIO_ATENDIMENTO', 1, '2026-11-24 14:00:00', 'Horario de almoco aberto para 26/11/2026'),
(2, 3, 'CONFERENCIA', 'PAGAMENTO_PIX', 1, '2026-11-24 15:05:00', 'Pagamento confirmado e creditado na carteira');

INSERT INTO `CARTEIRA` (`id_carteira`, `id_usuario`, `saldo`, `data_criacao`) VALUES
(1, 1, 22.00, '2026-10-01 08:00:00'),
(2, 2, 0.00, '2026-10-02 08:00:00'),
(3, 3, 12.00, '2026-10-03 08:00:00'),
(4, 4, 0.00, '2026-10-04 08:00:00'),
(5, 5, 0.00, '2026-10-05 08:00:00');

INSERT INTO `PAGAMENTO_PIX` (`id_pagamento`, `id_carteira`, `id_transacao_pix`, `valor`, `data_pagamento`, `comprovante`, `status`) VALUES
(1, 1, 'E1234567820261124A1B2C3D4E5F6G7H8', 30.00, '2026-11-24 14:30:00', 'comprovante_pix_001.pdf', 'CONFIRMADO'),
(2, 2, 'E8765432120261124H8G7F6E5D4C3B2A1', 20.00, '2026-11-24 16:10:00', 'comprovante_pix_002.pdf', 'AGUARDANDO_CONFERENCIA'),
(3, 3, 'E9988776620261124C1D2E3F4G5H6I7J8', 20.00, '2026-11-24 17:00:00', 'comprovante_pix_003.pdf', 'CONFIRMADO');

INSERT INTO `REGISTRO_ACESSO` (`id_registro`, `id_agendamento`, `id_funcionario`, `data_hora`, `tipo_evento`, `dispositivo`) VALUES
(1, 1, 2, '2026-11-25 11:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(2, 1, 2, '2026-11-25 12:18:00', 'SAIDA', 'Leitor QR - Refeitorio');

INSERT INTO `CONFERENCIA` (`id_conferencia`, `id_pagamento`, `id_funcionario`, `data_analise`, `decisao`, `justificativa`) VALUES
(1, 1, 3, '2026-11-24 15:05:00', 'CONFIRMADO', 'Transacao localizada e valor validado.'),
(2, 3, 3, '2026-11-24 17:10:00', 'CONFIRMADO', 'Transacao localizada e valor validado.');

INSERT INTO `MOVIMENTACAO` (`id_movimentacao`, `id_carteira`, `id_pagamento`, `id_agendamento`, `data_hora`, `tipo`, `valor`, `descricao`) VALUES
(1, 1, 1, NULL, '2026-11-24 15:05:00', 'CREDITO', 30.00, 'Credito referente ao pagamento Pix confirmado'),
(2, 1, NULL, 1, '2026-11-25 11:00:00', 'DEBITO', 8.00, 'Debito da refeicao: almoco de 25/11/2026'),
(3, 1, NULL, 2, '2026-11-25 08:10:00', 'DEBITO', 8.00, 'Reserva da refeicao: almoco de 26/11/2026'),
(4, 3, 3, NULL, '2026-11-24 17:10:00', 'CREDITO', 20.00, 'Credito referente ao pagamento Pix confirmado'),
(5, 3, NULL, 3, '2026-11-25 08:25:00', 'DEBITO', 8.00, 'Reserva da refeicao: almoco de 26/11/2026');

INSERT INTO `OCORRENCIA` (`id_ocorrencia`, `id_usuario`, `id_registro`, `id_funcionario`, `data_ocorrencia`, `descricao`, `regra`, `status`) VALUES
(1, 1, 1, 1, '2026-11-25 13:00:00', 'Registro demonstrativo de orientacao sobre uso individual do codigo QR.', 'Uso individual do codigo QR', 'IMPROCEDENTE');

INSERT INTO `CONTESTACAO` (`id_contestacao`, `id_ocorrencia`, `id_usuario`, `data_envio`, `justificativa`, `status`) VALUES
(1, 1, 1, '2026-11-25 13:20:00', 'Informei que o codigo QR foi apresentado somente para minha propria entrada.', 'ACEITA');

INSERT INTO `PENALIDADE` (`id_penalidade`, `id_ocorrencia`, `id_funcionario`, `tipo`, `data_aplicacao`, `inicio_vigencia`, `fim_vigencia`, `justificativa`, `status`) VALUES
(1, 1, 1, 'Advertencia', '2026-11-25', NULL, NULL, 'Registro historico de exemplo, posteriormente revogado apos analise.', 'REVOGADA');

-- Massa adicional para produzir resultados nas cinco consultas do minimundo.
-- Inclui um usuario discente com cinco refeicoes realizadas, acessos completos,
-- tres Pix confirmados em datas distintas e cinco debitos em dias diferentes.
INSERT INTO `USUARIO` (`id_usuario`, `id_categoria`, `nome`, `email`, `contato`, `matricula_ou_siape`, `curso_ou_lotacao`, `identificacao_visitante`, `status`) VALUES
(6, 1, 'Ana Oliveira', 'ana.oliveira@aluno.ufrb.edu.br', '(75) 99966-7700', '202610006', 'Engenharia de Computacao', NULL, 'ATIVO'),
(7, 1, 'Bruno Santos', 'bruno.santos@aluno.ufrb.edu.br', '(75) 99977-8800', '202610007', 'Agronomia', NULL, 'ATIVO'),
(8, 2, 'Carla Mendes', 'carla.mendes@ufrb.edu.br', '(75) 99988-9900', 'SIAPE 200003', 'Centro de Ciencias Exatas', NULL, 'ATIVO'),
(9, 3, 'Diego Costa', 'diego.costa@ufrb.edu.br', '(75) 99900-1100', 'SIAPE 200004', 'Pro-Reitoria de Administracao', NULL, 'ATIVO'),
(10, 4, 'Elisa Rocha', 'elisa.rocha@email.com', '(75) 99900-2200', NULL, NULL, 'Visitante - seminario 2026', 'ATIVO');

INSERT INTO `CARTEIRA` (`id_carteira`, `id_usuario`, `saldo`, `data_criacao`) VALUES
(6, 6, 40.00, '2026-08-01 08:00:00'),
(7, 7, 100.00, '2026-08-01 08:00:00'),
(8, 8, 25.00, '2026-08-01 08:00:00'),
(9, 9, 18.00, '2026-08-01 08:00:00'),
(10, 10, 12.00, '2026-08-01 08:00:00');

INSERT INTO `HORARIO_ATENDIMENTO` (`id_horario`, `id_tipo`, `data`, `inicio`, `termino`, `capacidade_maxima`, `status`) VALUES
(4, 1, '2026-08-10', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(5, 1, '2026-08-11', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(6, 1, '2026-08-12', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(7, 1, '2026-08-13', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(8, 1, '2026-08-14', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(9, 1, '2026-08-15', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(10, 1, '2026-08-16', '11:00:00', '13:30:00', 100, 'ENCERRADO'),
(11, 2, '2026-08-10', '17:30:00', '19:30:00', 80, 'ENCERRADO'),
(12, 2, '2026-08-11', '17:30:00', '19:30:00', 80, 'ENCERRADO');

INSERT INTO `AGENDAMENTO` (`id_agendamento`, `id_usuario`, `id_horario`, `data_solicitacao`, `status`, `codigo_qr`) VALUES
(5, 6, 4, '2026-08-09 09:00:00', 'ATENDIDO', 'RU-20260810-0005'),
(6, 6, 5, '2026-08-10 09:00:00', 'ATENDIDO', 'RU-20260811-0006'),
(7, 6, 6, '2026-08-11 09:00:00', 'ATENDIDO', 'RU-20260812-0007'),
(8, 6, 7, '2026-08-12 09:00:00', 'ATENDIDO', 'RU-20260813-0008'),
(9, 6, 8, '2026-08-13 09:00:00', 'ATENDIDO', 'RU-20260814-0009'),
(10, 7, 4, '2026-08-09 09:10:00', 'CONFIRMADO', 'RU-20260810-0010'),
(11, 8, 4, '2026-08-09 09:20:00', 'CONFIRMADO', 'RU-20260810-0011'),
(12, 9, 5, '2026-08-10 09:30:00', 'ATENDIDO', 'RU-20260811-0012'),
(13, 10, 11, '2026-08-09 10:00:00', 'CONFIRMADO', 'RU-20260810-0013');

INSERT INTO `PAGAMENTO_PIX` (`id_pagamento`, `id_carteira`, `id_transacao_pix`, `valor`, `data_pagamento`, `comprovante`, `status`) VALUES
(4, 6, 'PIX-ANA-20260801-A001', 60.00, '2026-08-01 10:00:00', 'pix_ana_001.pdf', 'CONFIRMADO'),
(5, 6, 'PIX-ANA-20260805-A002', 10.00, '2026-08-05 10:00:00', 'pix_ana_002.pdf', 'CONFIRMADO'),
(6, 6, 'PIX-ANA-20260809-A003', 10.00, '2026-08-09 10:00:00', 'pix_ana_003.pdf', 'CONFIRMADO'),
(7, 7, 'PIX-BRUNO-20260803-B001', 15.00, '2026-08-03 11:00:00', 'pix_bruno_001.pdf', 'CONFIRMADO'),
(8, 8, 'PIX-CARLA-20260804-C001', 20.00, '2026-08-04 11:00:00', 'pix_carla_001.pdf', 'CONFIRMADO'),
(9, 9, 'PIX-DIEGO-20260806-D001', 15.00, '2026-08-06 11:00:00', 'pix_diego_001.pdf', 'CONFIRMADO'),
(10, 10, 'PIX-ELISA-20260807-E001', 12.00, '2026-08-07 11:00:00', 'pix_elisa_001.pdf', 'CONFIRMADO');

INSERT INTO `CONFERENCIA` (`id_conferencia`, `id_pagamento`, `id_funcionario`, `data_analise`, `decisao`, `justificativa`) VALUES
(3, 4, 3, '2026-08-01 10:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(4, 5, 3, '2026-08-05 10:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(5, 6, 3, '2026-08-09 10:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(6, 7, 3, '2026-08-03 11:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(7, 8, 3, '2026-08-04 11:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(8, 9, 3, '2026-08-06 11:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.'),
(9, 10, 3, '2026-08-07 11:05:00', 'CONFIRMADO', 'Pagamento demonstrativo validado.');

INSERT INTO `MOVIMENTACAO` (`id_movimentacao`, `id_carteira`, `id_pagamento`, `id_agendamento`, `data_hora`, `tipo`, `valor`, `descricao`) VALUES
(6, 6, 4, NULL, '2026-08-01 10:05:00', 'CREDITO', 60.00, 'Credito referente ao Pix confirmado'),
(7, 6, 5, NULL, '2026-08-05 10:05:00', 'CREDITO', 10.00, 'Credito referente ao Pix confirmado'),
(8, 6, 6, NULL, '2026-08-09 10:05:00', 'CREDITO', 10.00, 'Credito referente ao Pix confirmado'),
(9, 6, NULL, 5, '2026-08-10 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 10/08/2026'),
(10, 6, NULL, 6, '2026-08-11 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 11/08/2026'),
(11, 6, NULL, 7, '2026-08-12 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 12/08/2026'),
(12, 6, NULL, 8, '2026-08-13 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 13/08/2026'),
(13, 6, NULL, 9, '2026-08-14 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 14/08/2026'),
(14, 7, 7, NULL, '2026-08-03 11:05:00', 'CREDITO', 15.00, 'Credito referente ao Pix confirmado'),
(15, 8, 8, NULL, '2026-08-04 11:05:00', 'CREDITO', 20.00, 'Credito referente ao Pix confirmado'),
(16, 9, 9, NULL, '2026-08-06 11:05:00', 'CREDITO', 15.00, 'Credito referente ao Pix confirmado'),
(17, 10, 10, NULL, '2026-08-07 11:05:00', 'CREDITO', 12.00, 'Credito referente ao Pix confirmado');

INSERT INTO `REGISTRO_ACESSO` (`id_registro`, `id_agendamento`, `id_funcionario`, `data_hora`, `tipo_evento`, `dispositivo`) VALUES
(3, 5, 2, '2026-08-10 11:05:00', 'ENTRADA', 'Leitor QR'), (4, 5, 2, '2026-08-10 11:35:00', 'SAIDA', 'Leitor QR'),
(5, 6, 2, '2026-08-11 11:05:00', 'ENTRADA', 'Leitor QR'), (6, 6, 2, '2026-08-11 11:40:00', 'SAIDA', 'Leitor QR'),
(7, 7, 2, '2026-08-12 11:05:00', 'ENTRADA', 'Leitor QR'), (8, 7, 2, '2026-08-12 11:45:00', 'SAIDA', 'Leitor QR'),
(9, 8, 2, '2026-08-13 11:05:00', 'ENTRADA', 'Leitor QR'), (10, 8, 2, '2026-08-13 11:30:00', 'SAIDA', 'Leitor QR'),
(11, 9, 2, '2026-08-14 11:05:00', 'ENTRADA', 'Leitor QR'), (12, 9, 2, '2026-08-14 11:50:00', 'SAIDA', 'Leitor QR');

COMMIT;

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
(5, 4, 'Pedro Lima', 'pedro.lima@email.com', '(75) 99955-6600', NULL, NULL, 'Visitante - evento academico 2026', 'ATIVO'),
(6, 1, 'Ana Souza', 'ana.souza6@aluno.ufrb.edu.br', '(75) 99006-0822', '2026100006', 'Administracao', NULL, 'ATIVO'),
(7, 1, 'Bruno Oliveira', 'bruno.oliveira7@aluno.ufrb.edu.br', '(75) 99007-0959', '2026100007', 'Agronomia', NULL, 'ATIVO'),
(8, 1, 'Carolina Santos', 'carolina.santos8@aluno.ufrb.edu.br', '(75) 99008-1096', '2026100008', 'Ciencias Sociais', NULL, 'ATIVO'),
(9, 1, 'Daniel Lima', 'daniel.lima9@aluno.ufrb.edu.br', '(75) 99009-1233', '2026100009', 'Engenharia de Computacao', NULL, 'ATIVO'),
(10, 1, 'Eduarda Costa', 'eduarda.costa10@aluno.ufrb.edu.br', '(75) 99010-1370', '2026100010', 'Gestao Publica', NULL, 'ATIVO'),
(11, 1, 'Felipe Pereira', 'felipe.pereira11@aluno.ufrb.edu.br', '(75) 99011-1507', '2026100011', 'Historia', NULL, 'ATIVO'),
(12, 1, 'Gabriela Almeida', 'gabriela.almeida12@aluno.ufrb.edu.br', '(75) 99012-1644', '2026100012', 'Letras', NULL, 'ATIVO'),
(13, 1, 'Henrique Ferreira', 'henrique.ferreira13@aluno.ufrb.edu.br', '(75) 99013-1781', '2026100013', 'Medicina', NULL, 'ATIVO'),
(14, 1, 'Isabela Rodrigues', 'isabela.rodrigues14@aluno.ufrb.edu.br', '(75) 99014-1918', '2026100014', 'Nutrição', NULL, 'ATIVO'),
(15, 1, 'Joao Carvalho', 'joao.carvalho15@aluno.ufrb.edu.br', '(75) 99015-2055', '2026100015', 'Pedagogia', NULL, 'ATIVO'),
(16, 1, 'Larissa Souza', 'larissa.souza16@aluno.ufrb.edu.br', '(75) 99016-2192', '2026100016', 'Administracao', NULL, 'ATIVO'),
(17, 1, 'Marcos Oliveira', 'marcos.oliveira17@aluno.ufrb.edu.br', '(75) 99017-2329', '2026100017', 'Agronomia', NULL, 'ATIVO'),
(18, 1, 'Natalia Santos', 'natalia.santos18@aluno.ufrb.edu.br', '(75) 99018-2466', '2026100018', 'Ciencias Sociais', NULL, 'ATIVO'),
(19, 1, 'Otavio Lima', 'otavio.lima19@aluno.ufrb.edu.br', '(75) 99019-2603', '2026100019', 'Engenharia de Computacao', NULL, 'ATIVO'),
(20, 1, 'Paula Costa', 'paula.costa20@aluno.ufrb.edu.br', '(75) 99020-2740', '2026100020', 'Gestao Publica', NULL, 'ATIVO'),
(21, 1, 'Rafael Pereira', 'rafael.pereira21@aluno.ufrb.edu.br', '(75) 99021-2877', '2026100021', 'Historia', NULL, 'ATIVO'),
(22, 1, 'Sofia Almeida', 'sofia.almeida22@aluno.ufrb.edu.br', '(75) 99022-3014', '2026100022', 'Letras', NULL, 'ATIVO'),
(23, 1, 'Thiago Ferreira', 'thiago.ferreira23@aluno.ufrb.edu.br', '(75) 99023-3151', '2026100023', 'Medicina', NULL, 'ATIVO'),
(24, 1, 'Valentina Rodrigues', 'valentina.rodrigues24@aluno.ufrb.edu.br', '(75) 99024-3288', '2026100024', 'Nutrição', NULL, 'ATIVO'),
(25, 1, 'William Carvalho', 'william.carvalho25@aluno.ufrb.edu.br', '(75) 99025-3425', '2026100025', 'Pedagogia', NULL, 'ATIVO'),
(26, 1, 'Yasmin Souza', 'yasmin.souza26@aluno.ufrb.edu.br', '(75) 99026-3562', '2026100026', 'Administracao', NULL, 'ATIVO'),
(27, 1, 'Caio Oliveira', 'caio.oliveira27@aluno.ufrb.edu.br', '(75) 99027-3699', '2026100027', 'Agronomia', NULL, 'ATIVO'),
(28, 1, 'Luiza Santos', 'luiza.santos28@aluno.ufrb.edu.br', '(75) 99028-3836', '2026100028', 'Ciencias Sociais', NULL, 'ATIVO'),
(29, 1, 'Mateus Lima', 'mateus.lima29@aluno.ufrb.edu.br', '(75) 99029-3973', '2026100029', 'Engenharia de Computacao', NULL, 'ATIVO'),
(30, 1, 'Bianca Costa', 'bianca.costa30@aluno.ufrb.edu.br', '(75) 99030-4110', '2026100030', 'Gestao Publica', NULL, 'ATIVO'),
(31, 1, 'Diego Pereira', 'diego.pereira31@aluno.ufrb.edu.br', '(75) 99031-4247', '2026100031', 'Historia', NULL, 'ATIVO'),
(32, 1, 'Elisa Almeida', 'elisa.almeida32@aluno.ufrb.edu.br', '(75) 99032-4384', '2026100032', 'Letras', NULL, 'ATIVO'),
(33, 1, 'Fabio Ferreira', 'fabio.ferreira33@aluno.ufrb.edu.br', '(75) 99033-4521', '2026100033', 'Medicina', NULL, 'ATIVO'),
(34, 1, 'Giovana Rodrigues', 'giovana.rodrigues34@aluno.ufrb.edu.br', '(75) 99034-4658', '2026100034', 'Nutrição', NULL, 'ATIVO'),
(35, 1, 'Heitor Carvalho', 'heitor.carvalho35@aluno.ufrb.edu.br', '(75) 99035-4795', '2026100035', 'Pedagogia', NULL, 'ATIVO'),
(36, 1, 'Julia Souza', 'julia.souza36@aluno.ufrb.edu.br', '(75) 99036-4932', '2026100036', 'Administracao', NULL, 'ATIVO'),
(37, 1, 'Kevin Oliveira', 'kevin.oliveira37@aluno.ufrb.edu.br', '(75) 99037-5069', '2026100037', 'Agronomia', NULL, 'ATIVO'),
(38, 1, 'Leticia Santos', 'leticia.santos38@aluno.ufrb.edu.br', '(75) 99038-5206', '2026100038', 'Ciencias Sociais', NULL, 'ATIVO'),
(39, 1, 'Murilo Lima', 'murilo.lima39@aluno.ufrb.edu.br', '(75) 99039-5343', '2026100039', 'Engenharia de Computacao', NULL, 'ATIVO'),
(40, 1, 'Nicolas Costa', 'nicolas.costa40@aluno.ufrb.edu.br', '(75) 99040-5480', '2026100040', 'Gestao Publica', NULL, 'ATIVO'),
(41, 1, 'Priscila Pereira', 'priscila.pereira41@aluno.ufrb.edu.br', '(75) 99041-5617', '2026100041', 'Historia', NULL, 'ATIVO'),
(42, 1, 'Renata Almeida', 'renata.almeida42@aluno.ufrb.edu.br', '(75) 99042-5754', '2026100042', 'Letras', NULL, 'ATIVO'),
(43, 1, 'Samuel Ferreira', 'samuel.ferreira43@aluno.ufrb.edu.br', '(75) 99043-5891', '2026100043', 'Medicina', NULL, 'ATIVO'),
(44, 1, 'Talita Rodrigues', 'talita.rodrigues44@aluno.ufrb.edu.br', '(75) 99044-6028', '2026100044', 'Nutrição', NULL, 'ATIVO'),
(45, 1, 'Vitor Carvalho', 'vitor.carvalho45@aluno.ufrb.edu.br', '(75) 99045-6165', '2026100045', 'Pedagogia', NULL, 'ATIVO'),
(46, 1, 'Amanda Souza', 'amanda.souza46@aluno.ufrb.edu.br', '(75) 99046-6302', '2026100046', 'Administracao', NULL, 'ATIVO'),
(47, 1, 'Beatriz Oliveira', 'beatriz.oliveira47@aluno.ufrb.edu.br', '(75) 99047-6439', '2026100047', 'Agronomia', NULL, 'ATIVO'),
(48, 1, 'Cecilia Santos', 'cecilia.santos48@aluno.ufrb.edu.br', '(75) 99048-6576', '2026100048', 'Ciencias Sociais', NULL, 'ATIVO'),
(49, 1, 'Davi Lima', 'davi.lima49@aluno.ufrb.edu.br', '(75) 99049-6713', '2026100049', 'Engenharia de Computacao', NULL, 'ATIVO'),
(50, 1, 'Estela Costa', 'estela.costa50@aluno.ufrb.edu.br', '(75) 99050-6850', '2026100050', 'Gestao Publica', NULL, 'ATIVO');

INSERT INTO `AGENDAMENTO` (`id_agendamento`, `id_usuario`, `id_horario`, `data_solicitacao`, `status`, `codigo_qr`) VALUES
(1, 1, 3, '2026-11-24 09:15:00', 'ATENDIDO', 'RU-20261125-0001'),
(2, 1, 1, '2026-11-25 08:10:00', 'AGENDADO', 'RU-20261126-0002'),
(3, 3, 1, '2026-11-25 08:25:00', 'AGENDADO', 'RU-20261126-0003'),
(4, 2, 2, '2026-11-25 09:00:00', 'CANCELADO', 'RU-20261126-0004'),
(5, 1, 1, '2026-11-26 10:05:00', 'ATENDIDO', 'RU-20261126-0005'),
(6, 2, 2, '2026-11-26 08:18:00', 'ATENDIDO', 'RU-20261126-0006'),
(7, 3, 1, '2026-11-26 09:31:00', 'ATENDIDO', 'RU-20261126-0007'),
(8, 4, 2, '2026-11-26 10:44:00', 'ATENDIDO', 'RU-20261126-0008'),
(9, 5, 1, '2026-11-26 08:57:00', 'ATENDIDO', 'RU-20261126-0009'),
(10, 6, 2, '2026-11-26 09:10:00', 'ATENDIDO', 'RU-20261126-0010'),
(11, 7, 1, '2026-11-26 10:23:00', 'ATENDIDO', 'RU-20261126-0011'),
(12, 8, 2, '2026-11-26 08:36:00', 'ATENDIDO', 'RU-20261126-0012'),
(13, 9, 1, '2026-11-26 09:49:00', 'ATENDIDO', 'RU-20261126-0013'),
(14, 10, 2, '2026-11-26 10:02:00', 'ATENDIDO', 'RU-20261126-0014'),
(15, 11, 1, '2026-11-26 08:15:00', 'ATENDIDO', 'RU-20261126-0015'),
(16, 12, 2, '2026-11-26 09:28:00', 'ATENDIDO', 'RU-20261126-0016'),
(17, 13, 1, '2026-11-26 10:41:00', 'ATENDIDO', 'RU-20261126-0017'),
(18, 14, 2, '2026-11-26 08:54:00', 'ATENDIDO', 'RU-20261126-0018'),
(19, 15, 1, '2026-11-26 09:07:00', 'ATENDIDO', 'RU-20261126-0019'),
(20, 16, 2, '2026-11-26 10:20:00', 'ATENDIDO', 'RU-20261126-0020'),
(21, 17, 1, '2026-11-26 08:33:00', 'ATENDIDO', 'RU-20261126-0021'),
(22, 18, 2, '2026-11-26 09:46:00', 'ATENDIDO', 'RU-20261126-0022'),
(23, 19, 1, '2026-11-26 10:59:00', 'ATENDIDO', 'RU-20261126-0023'),
(24, 20, 2, '2026-11-26 08:12:00', 'ATENDIDO', 'RU-20261126-0024'),
(25, 21, 1, '2026-11-26 09:25:00', 'ATENDIDO', 'RU-20261126-0025'),
(26, 22, 2, '2026-11-26 10:38:00', 'ATENDIDO', 'RU-20261126-0026'),
(27, 23, 1, '2026-11-26 08:51:00', 'ATENDIDO', 'RU-20261126-0027'),
(28, 24, 2, '2026-11-26 09:04:00', 'ATENDIDO', 'RU-20261126-0028'),
(29, 25, 1, '2026-11-26 10:17:00', 'ATENDIDO', 'RU-20261126-0029'),
(30, 26, 2, '2026-11-26 08:30:00', 'ATENDIDO', 'RU-20261126-0030'),
(31, 27, 1, '2026-11-26 09:43:00', 'ATENDIDO', 'RU-20261126-0031'),
(32, 28, 2, '2026-11-26 10:56:00', 'ATENDIDO', 'RU-20261126-0032'),
(33, 29, 1, '2026-11-26 08:09:00', 'ATENDIDO', 'RU-20261126-0033'),
(34, 30, 2, '2026-11-26 09:22:00', 'ATENDIDO', 'RU-20261126-0034'),
(35, 31, 1, '2026-11-26 10:35:00', 'ATENDIDO', 'RU-20261126-0035'),
(36, 32, 2, '2026-11-26 08:48:00', 'ATENDIDO', 'RU-20261126-0036'),
(37, 33, 1, '2026-11-26 09:01:00', 'ATENDIDO', 'RU-20261126-0037'),
(38, 34, 2, '2026-11-26 10:14:00', 'ATENDIDO', 'RU-20261126-0038'),
(39, 35, 1, '2026-11-26 08:27:00', 'ATENDIDO', 'RU-20261126-0039'),
(40, 36, 2, '2026-11-26 09:40:00', 'ATENDIDO', 'RU-20261126-0040'),
(41, 37, 1, '2026-11-26 10:53:00', 'ATENDIDO', 'RU-20261126-0041'),
(42, 38, 2, '2026-11-26 08:06:00', 'ATENDIDO', 'RU-20261126-0042'),
(43, 39, 1, '2026-11-26 09:19:00', 'ATENDIDO', 'RU-20261126-0043'),
(44, 40, 2, '2026-11-26 10:32:00', 'ATENDIDO', 'RU-20261126-0044'),
(45, 41, 1, '2026-11-26 08:45:00', 'ATENDIDO', 'RU-20261126-0045'),
(46, 42, 2, '2026-11-26 09:58:00', 'ATENDIDO', 'RU-20261126-0046'),
(47, 43, 1, '2026-11-26 10:11:00', 'ATENDIDO', 'RU-20261126-0047'),
(48, 44, 2, '2026-11-26 08:24:00', 'ATENDIDO', 'RU-20261126-0048'),
(49, 45, 1, '2026-11-26 09:37:00', 'ATENDIDO', 'RU-20261126-0049'),
(50, 46, 2, '2026-11-26 10:50:00', 'ATENDIDO', 'RU-20261126-0050'),
(51, 47, 1, '2026-11-26 08:03:00', 'ATENDIDO', 'RU-20261126-0051'),
(52, 48, 2, '2026-11-26 09:16:00', 'ATENDIDO', 'RU-20261126-0052'),
(53, 49, 1, '2026-11-26 10:29:00', 'ATENDIDO', 'RU-20261126-0053'),
(54, 50, 2, '2026-11-26 08:42:00', 'ATENDIDO', 'RU-20261126-0054'),
(55, 1, 1, '2026-11-26 09:55:00', 'ATENDIDO', 'RU-20261126-0055'),
(56, 2, 2, '2026-11-26 10:08:00', 'ATENDIDO', 'RU-20261126-0056'),
(57, 3, 1, '2026-11-26 08:21:00', 'ATENDIDO', 'RU-20261126-0057'),
(58, 4, 2, '2026-11-26 09:34:00', 'ATENDIDO', 'RU-20261126-0058'),
(59, 5, 1, '2026-11-26 10:47:00', 'ATENDIDO', 'RU-20261126-0059'),
(60, 6, 2, '2026-11-26 08:00:00', 'ATENDIDO', 'RU-20261126-0060'),
(61, 7, 1, '2026-11-26 09:13:00', 'ATENDIDO', 'RU-20261126-0061'),
(62, 8, 2, '2026-11-26 10:26:00', 'ATENDIDO', 'RU-20261126-0062'),
(63, 9, 1, '2026-11-26 08:39:00', 'ATENDIDO', 'RU-20261126-0063'),
(64, 10, 2, '2026-11-26 09:52:00', 'ATENDIDO', 'RU-20261126-0064'),
(65, 11, 1, '2026-11-26 10:05:00', 'ATENDIDO', 'RU-20261126-0065'),
(66, 12, 2, '2026-11-26 08:18:00', 'ATENDIDO', 'RU-20261126-0066'),
(67, 13, 1, '2026-11-26 09:31:00', 'ATENDIDO', 'RU-20261126-0067'),
(68, 14, 2, '2026-11-26 10:44:00', 'ATENDIDO', 'RU-20261126-0068'),
(69, 15, 1, '2026-11-26 08:57:00', 'ATENDIDO', 'RU-20261126-0069'),
(70, 16, 2, '2026-11-26 09:10:00', 'ATENDIDO', 'RU-20261126-0070'),
(71, 17, 1, '2026-11-26 10:23:00', 'ATENDIDO', 'RU-20261126-0071'),
(72, 18, 2, '2026-11-26 08:36:00', 'ATENDIDO', 'RU-20261126-0072'),
(73, 19, 1, '2026-11-26 09:49:00', 'ATENDIDO', 'RU-20261126-0073'),
(74, 20, 2, '2026-11-26 10:02:00', 'ATENDIDO', 'RU-20261126-0074'),
(75, 21, 1, '2026-11-26 08:15:00', 'ATENDIDO', 'RU-20261126-0075'),
(76, 22, 2, '2026-11-26 09:28:00', 'ATENDIDO', 'RU-20261126-0076'),
(77, 23, 1, '2026-11-26 10:41:00', 'ATENDIDO', 'RU-20261126-0077'),
(78, 24, 2, '2026-11-26 08:54:00', 'ATENDIDO', 'RU-20261126-0078'),
(79, 25, 1, '2026-11-26 09:07:00', 'ATENDIDO', 'RU-20261126-0079'),
(80, 26, 2, '2026-11-26 10:20:00', 'ATENDIDO', 'RU-20261126-0080'),
(81, 27, 1, '2026-11-26 08:33:00', 'ATENDIDO', 'RU-20261126-0081'),
(82, 28, 2, '2026-11-26 09:46:00', 'ATENDIDO', 'RU-20261126-0082'),
(83, 29, 1, '2026-11-26 10:59:00', 'ATENDIDO', 'RU-20261126-0083'),
(84, 30, 2, '2026-11-26 08:12:00', 'ATENDIDO', 'RU-20261126-0084'),
(85, 31, 1, '2026-11-26 09:25:00', 'ATENDIDO', 'RU-20261126-0085'),
(86, 32, 2, '2026-11-26 10:38:00', 'ATENDIDO', 'RU-20261126-0086'),
(87, 33, 1, '2026-11-26 08:51:00', 'ATENDIDO', 'RU-20261126-0087'),
(88, 34, 2, '2026-11-26 09:04:00', 'ATENDIDO', 'RU-20261126-0088'),
(89, 35, 1, '2026-11-26 10:17:00', 'ATENDIDO', 'RU-20261126-0089'),
(90, 36, 2, '2026-11-26 08:30:00', 'ATENDIDO', 'RU-20261126-0090'),
(91, 37, 1, '2026-11-26 09:43:00', 'ATENDIDO', 'RU-20261126-0091'),
(92, 38, 2, '2026-11-26 10:56:00', 'ATENDIDO', 'RU-20261126-0092'),
(93, 39, 1, '2026-11-26 08:09:00', 'ATENDIDO', 'RU-20261126-0093'),
(94, 40, 2, '2026-11-26 09:22:00', 'ATENDIDO', 'RU-20261126-0094'),
(95, 41, 1, '2026-11-26 10:35:00', 'ATENDIDO', 'RU-20261126-0095'),
(96, 42, 2, '2026-11-26 08:48:00', 'ATENDIDO', 'RU-20261126-0096'),
(97, 43, 1, '2026-11-26 09:01:00', 'ATENDIDO', 'RU-20261126-0097'),
(98, 44, 2, '2026-11-26 10:14:00', 'ATENDIDO', 'RU-20261126-0098'),
(99, 45, 1, '2026-11-26 08:27:00', 'ATENDIDO', 'RU-20261126-0099'),
(100, 46, 2, '2026-11-26 09:40:00', 'ATENDIDO', 'RU-20261126-0100'),
(101, 47, 1, '2026-11-26 10:53:00', 'ATENDIDO', 'RU-20261126-0101'),
(102, 48, 2, '2026-11-26 08:06:00', 'ATENDIDO', 'RU-20261126-0102'),
(103, 49, 1, '2026-11-26 09:19:00', 'ATENDIDO', 'RU-20261126-0103');

INSERT INTO `AUDITORIA` (`id_auditoria`, `id_funcionario`, `operacao`, `entidade_afetada`, `id_registro_afetado`, `data_hora`, `detalhes`) VALUES
(1, 1, 'CADASTRO', 'HORARIO_ATENDIMENTO', 1, '2026-11-24 14:00:00', 'Horario de almoco aberto para 26/11/2026'),
(2, 3, 'CONFERENCIA', 'PAGAMENTO_PIX', 1, '2026-11-24 15:05:00', 'Pagamento confirmado e creditado na carteira');

INSERT INTO `CARTEIRA` (`id_carteira`, `id_usuario`, `saldo`, `data_criacao`) VALUES
(1, 1, 14.00, '2026-10-01 08:00:00'),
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
(2, 1, 2, '2026-11-25 12:18:00', 'SAIDA', 'Leitor QR - Refeitorio'),
(3, 5, 2, '2026-11-26 11:35:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(4, 6, 2, '2026-11-26 17:54:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(5, 7, 2, '2026-11-26 11:49:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(6, 8, 2, '2026-11-26 17:12:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(7, 9, 2, '2026-11-26 11:03:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(8, 10, 2, '2026-11-26 17:30:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(9, 11, 2, '2026-11-26 11:17:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(10, 12, 2, '2026-11-26 17:48:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(11, 13, 2, '2026-11-26 11:31:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(12, 14, 2, '2026-11-26 17:06:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(13, 15, 2, '2026-11-26 11:45:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(14, 16, 2, '2026-11-26 17:24:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(15, 17, 2, '2026-11-26 11:59:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(16, 18, 2, '2026-11-26 17:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(17, 19, 2, '2026-11-26 11:13:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(18, 20, 2, '2026-11-26 17:00:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(19, 21, 2, '2026-11-26 11:27:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(20, 22, 2, '2026-11-26 17:18:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(21, 23, 2, '2026-11-26 11:41:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(22, 24, 2, '2026-11-26 17:36:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(23, 25, 2, '2026-11-26 11:55:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(24, 26, 2, '2026-11-26 17:54:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(25, 27, 2, '2026-11-26 11:09:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(26, 28, 2, '2026-11-26 17:12:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(27, 29, 2, '2026-11-26 11:23:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(28, 30, 2, '2026-11-26 17:30:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(29, 31, 2, '2026-11-26 11:37:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(30, 32, 2, '2026-11-26 17:48:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(31, 33, 2, '2026-11-26 11:51:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(32, 34, 2, '2026-11-26 17:06:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(33, 35, 2, '2026-11-26 11:05:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(34, 36, 2, '2026-11-26 17:24:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(35, 37, 2, '2026-11-26 11:19:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(36, 38, 2, '2026-11-26 17:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(37, 39, 2, '2026-11-26 11:33:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(38, 40, 2, '2026-11-26 17:00:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(39, 41, 2, '2026-11-26 11:47:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(40, 42, 2, '2026-11-26 17:18:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(41, 43, 2, '2026-11-26 11:01:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(42, 44, 2, '2026-11-26 17:36:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(43, 45, 2, '2026-11-26 11:15:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(44, 46, 2, '2026-11-26 17:54:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(45, 47, 2, '2026-11-26 11:29:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(46, 48, 2, '2026-11-26 17:12:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(47, 49, 2, '2026-11-26 11:43:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(48, 50, 2, '2026-11-26 17:30:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(49, 51, 2, '2026-11-26 11:57:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(50, 52, 2, '2026-11-26 17:48:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(51, 53, 2, '2026-11-26 11:11:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(52, 54, 2, '2026-11-26 17:06:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(53, 55, 2, '2026-11-26 11:25:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(54, 56, 2, '2026-11-26 17:24:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(55, 57, 2, '2026-11-26 11:39:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(56, 58, 2, '2026-11-26 17:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(57, 59, 2, '2026-11-26 11:53:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(58, 60, 2, '2026-11-26 17:00:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(59, 61, 2, '2026-11-26 11:07:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(60, 62, 2, '2026-11-26 17:18:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(61, 63, 2, '2026-11-26 11:21:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(62, 64, 2, '2026-11-26 17:36:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(63, 65, 2, '2026-11-26 11:35:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(64, 66, 2, '2026-11-26 17:54:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(65, 67, 2, '2026-11-26 11:49:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(66, 68, 2, '2026-11-26 17:12:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(67, 69, 2, '2026-11-26 11:03:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(68, 70, 2, '2026-11-26 17:30:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(69, 71, 2, '2026-11-26 11:17:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(70, 72, 2, '2026-11-26 17:48:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(71, 73, 2, '2026-11-26 11:31:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(72, 74, 2, '2026-11-26 17:06:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(73, 75, 2, '2026-11-26 11:45:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(74, 76, 2, '2026-11-26 17:24:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(75, 77, 2, '2026-11-26 11:59:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(76, 78, 2, '2026-11-26 17:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(77, 79, 2, '2026-11-26 11:13:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(78, 80, 2, '2026-11-26 17:00:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(79, 81, 2, '2026-11-26 11:27:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(80, 82, 2, '2026-11-26 17:18:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(81, 83, 2, '2026-11-26 11:41:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(82, 84, 2, '2026-11-26 17:36:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(83, 85, 2, '2026-11-26 11:55:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(84, 86, 2, '2026-11-26 17:54:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(85, 87, 2, '2026-11-26 11:09:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(86, 88, 2, '2026-11-26 17:12:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(87, 89, 2, '2026-11-26 11:23:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(88, 90, 2, '2026-11-26 17:30:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(89, 91, 2, '2026-11-26 11:37:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(90, 92, 2, '2026-11-26 17:48:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(91, 93, 2, '2026-11-26 11:51:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(92, 94, 2, '2026-11-26 17:06:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(93, 95, 2, '2026-11-26 11:05:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(94, 96, 2, '2026-11-26 17:24:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(95, 97, 2, '2026-11-26 11:19:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(96, 98, 2, '2026-11-26 17:42:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(97, 99, 2, '2026-11-26 11:33:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(98, 100, 2, '2026-11-26 17:00:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(99, 101, 2, '2026-11-26 11:47:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(100, 102, 2, '2026-11-26 17:18:00', 'ENTRADA', 'Leitor QR - Refeitorio'),
(101, 103, 2, '2026-11-26 11:01:00', 'ENTRADA', 'Leitor QR - Refeitorio');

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
(1, 1, 1, 1, '2026-11-25 13:00:00', 'Registro demonstrativo de orientacao sobre uso individual do codigo QR.', 'Uso individual do codigo QR', 'PROCEDENTE');

INSERT INTO `CONTESTACAO` (`id_contestacao`, `id_ocorrencia`, `id_usuario`, `data_envio`, `justificativa`, `status`) VALUES
(1, 1, 1, '2026-11-25 13:20:00', 'Reconheco a ocorrencia registrada e solicito revisao da penalidade.', 'REJEITADA');

INSERT INTO `PENALIDADE` (`id_penalidade`, `id_ocorrencia`, `id_funcionario`, `tipo`, `data_aplicacao`, `inicio_vigencia`, `fim_vigencia`, `justificativa`, `status`) VALUES
(1, 1, 1, 'Advertencia', '2026-11-25', NULL, NULL, 'Registro historico de exemplo, posteriormente revogado apos analise.', 'REVOGADA');

-- Massa adicional para produzir resultados nas cinco consultas do minimundo.
-- Inclui um usuario discente com cinco refeicoes realizadas, acessos completos,
-- tres Pix confirmados em datas distintas e cinco debitos em dias diferentes.
INSERT INTO `USUARIO` (`id_usuario`, `id_categoria`, `nome`, `email`, `contato`, `matricula_ou_siape`, `curso_ou_lotacao`, `identificacao_visitante`, `status`) VALUES
(51, 1, 'Ana Oliveira', 'ana.oliveira@aluno.ufrb.edu.br', '(75) 99966-7700', '202610051', 'Engenharia de Computacao', NULL, 'ATIVO'),
(52, 1, 'Bruno Santos', 'bruno.santos@aluno.ufrb.edu.br', '(75) 99977-8800', '202610052', 'Agronomia', NULL, 'ATIVO'),
(53, 2, 'Carla Mendes', 'carla.mendes@ufrb.edu.br', '(75) 99988-9900', 'SIAPE 200053', 'Centro de Ciencias Exatas', NULL, 'ATIVO'),
(54, 3, 'Diego Costa', 'diego.costa@ufrb.edu.br', '(75) 99900-1100', 'SIAPE 200054', 'Pro-Reitoria de Administracao', NULL, 'ATIVO'),
(55, 4, 'Elisa Rocha', 'elisa.rocha@email.com', '(75) 99900-2200', NULL, NULL, 'Visitante - seminario 2026', 'ATIVO');

INSERT INTO `CARTEIRA` (`id_carteira`, `id_usuario`, `saldo`, `data_criacao`) VALUES
(6, 51, 40.00, '2026-08-01 08:00:00'),
(7, 52, 100.00, '2026-08-01 08:00:00'),
(8, 53, 25.00, '2026-08-01 08:00:00'),
(9, 54, 18.00, '2026-08-01 08:00:00'),
(10, 55, 12.00, '2026-08-01 08:00:00');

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
(104, 51, 4, '2026-08-09 09:00:00', 'ATENDIDO', 'RU-20260810-0104'),
(105, 51, 5, '2026-08-10 09:00:00', 'ATENDIDO', 'RU-20260811-0105'),
(106, 51, 6, '2026-08-11 09:00:00', 'ATENDIDO', 'RU-20260812-0106'),
(107, 51, 7, '2026-08-12 09:00:00', 'ATENDIDO', 'RU-20260813-0107'),
(108, 51, 8, '2026-08-13 09:00:00', 'ATENDIDO', 'RU-20260814-0108'),
(109, 52, 4, '2026-08-09 09:10:00', 'AGENDADO', 'RU-20260810-0109'),
(110, 53, 4, '2026-08-09 09:20:00', 'AGENDADO', 'RU-20260810-0110'),
(111, 54, 5, '2026-08-10 09:30:00', 'ATENDIDO', 'RU-20260811-0111'),
(112, 55, 11, '2026-08-09 10:00:00', 'AGENDADO', 'RU-20260810-0112');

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
(9, 6, NULL, 104, '2026-08-10 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 10/08/2026'),
(10, 6, NULL, 105, '2026-08-11 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 11/08/2026'),
(11, 6, NULL, 106, '2026-08-12 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 12/08/2026'),
(12, 6, NULL, 107, '2026-08-13 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 13/08/2026'),
(13, 6, NULL, 108, '2026-08-14 10:50:00', 'DEBITO', 8.00, 'Debito do almoco de 14/08/2026'),
(14, 7, 7, NULL, '2026-08-03 11:05:00', 'CREDITO', 15.00, 'Credito referente ao Pix confirmado'),
(15, 8, 8, NULL, '2026-08-04 11:05:00', 'CREDITO', 20.00, 'Credito referente ao Pix confirmado'),
(16, 9, 9, NULL, '2026-08-06 11:05:00', 'CREDITO', 15.00, 'Credito referente ao Pix confirmado'),
(17, 10, 10, NULL, '2026-08-07 11:05:00', 'CREDITO', 12.00, 'Credito referente ao Pix confirmado');

INSERT INTO `REGISTRO_ACESSO` (`id_registro`, `id_agendamento`, `id_funcionario`, `data_hora`, `tipo_evento`, `dispositivo`) VALUES
(102, 104, 2, '2026-08-10 11:05:00', 'ENTRADA', 'Leitor QR'), (103, 104, 2, '2026-08-10 11:35:00', 'SAIDA', 'Leitor QR'),
(104, 105, 2, '2026-08-11 11:05:00', 'ENTRADA', 'Leitor QR'), (105, 105, 2, '2026-08-11 11:40:00', 'SAIDA', 'Leitor QR'),
(106, 106, 2, '2026-08-12 11:05:00', 'ENTRADA', 'Leitor QR'), (107, 106, 2, '2026-08-12 11:45:00', 'SAIDA', 'Leitor QR'),
(108, 107, 2, '2026-08-13 11:05:00', 'ENTRADA', 'Leitor QR'), (109, 107, 2, '2026-08-13 11:30:00', 'SAIDA', 'Leitor QR'),
(110, 108, 2, '2026-08-14 11:05:00', 'ENTRADA', 'Leitor QR'), (111, 108, 2, '2026-08-14 11:50:00', 'SAIDA', 'Leitor QR');

COMMIT;

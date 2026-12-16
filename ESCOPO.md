# ESCOPO — Sistema de demonstração do banco do RU/UFRB

> Prioridade: cumprir o enunciado obrigatório da disciplina. As duas equipes recebem o mesmo minimundo e cada uma realiza todas as dez consultas e as duas procedures.
> Antes de uma tarefa: marque `em andamento` e preencha o responsável. Ao concluir, marque `feito` e registre no Log de `MEMORIA.md`.
> Arquivos SQL novos ficam em `sql/`, um arquivo por tarefa. Não editar nem mover `Banco_Restaurante_UFRB.sql` ou os arquivos SQL existentes.

## Princípios

- MySQL 8 e Python 3/Flask como camada fina opcional.
- Lógica de negócio e validações ficam no banco. O app usa `SELECT` em views/consultas e `CALL` de procedures; não escreve diretamente em tabelas nem replica regras em Python.
- As propostas D8–D10 em `MEMORIA.md` aguardam confirmação da equipe.

## Planejamento

| ID | Tarefa | Depende de | Status | Responsável | Critério de aceite |
|---|---|---|---|---|---|
| T-00 | Replanejar ESCOPO e MEMORIA conforme enunciado | — | feito | Codex | Prioridades, tarefas, propostas e histórico atualizados sem alterar código. |

## Fase 1 — Obrigatória

| ID | Tarefa | Depende de | Status | Responsável | Critério de aceite |
|---|---|---|---|---|---|
| T-01 | Corrigir consultas 1 e 2 e dados (P1–P6) | — | feito | Codex | Esquema, dados e consultas executam sem erros em banco limpo MySQL 8; consulta 2 retorna ao menos uma linha. |
| T-02 | Ampliar a massa de dados (`sql/T-02_dados_exemplo.sql`) | T-01 | feito | Codex | Massa fictícia de ago–dez/2026 tem vários usuários por categoria, 5+ refeições, refeições em todos os meses, Pix em 3+ datas, funcionários com 3 tipos de operação em 2+ meses, ocorrências, penalidades e acessos; todas as carteiras fecham créditos − débitos. |
| T-03 | Consultas 3 e 4 (`sql/T-03_consultas_03_04.sql`) | T-02 | feito | Codex | Consulta 3 compara reservas por horário com a média da modalidade e mostra data, início, tipo, vagas, reservas, vagas disponíveis e ocupação. Consulta 4 lista usuários com 5+ refeições no semestre e nenhuma ocorrência, com permanência média. Ambas retornam resultados coerentes. |
| T-04 | Consultas 5 e 6 (`sql/T-04_consultas_05_06.sql`) | T-02 | feito | Codex | Consulta 5 aplica os filtros de Pix, saldo e médias por categoria, usando JOINs, subconsultas correlacionadas, AVG, MAX e EXISTS. Consulta 6 lista funcionários com 3+ tipos de operação em 2+ meses e quantidades por tipo. |
| T-05 | Consultas 7 e 8 (`sql/T-05_consultas_07_08.sql`) | T-02 | feito | Codex | Consulta 7 identifica refeições em todos os meses com horários disponíveis para a categoria e total acima da média da categoria. Consulta 8 identifica horários com atendimento de ao menos uma pessoa de cada categoria. |
| T-06 | Consultas 9 e 10 (`sql/T-06_consultas_09_10.sql`) | T-02 | feito | Codex | Consulta 9 verifica origens válidas de créditos/débitos e ausência de pagamentos pendentes/rejeitados. Consulta 10 aplica todos os cinco critérios de frequência, refeições, penalidades, saldo e datas de Pix. Ambas mostram os campos pedidos. |
| T-07 | Criar tabela de auditoria de carteiras (`sql/T-07_auditoria_carteiras.sql`) | T-01 | feito | Codex | Nova tabela guarda carteira, usuário, saldo armazenado/calculado, diferença, data/hora e descrição; esquema original permanece intacto. |
| T-08 | Criar `calcular_saldo_carteira` e `auditar_carteiras_usuarios` (`sql/T-08_auditar_carteiras.sql`) | T-02, T-07 | feito | Codex | Procedure percorre carteiras e movimentações com cursores externo/interno, função, acumuladores, IF e tratamento de exceções; registra divergências e detecta os quatro tipos de suspeita pedidos; emite resumo final. |
| T-09 | Criar `calcular_total_faltas` e `processar_faltas_mensais` (`sql/T-09_processar_faltas.sql`) | T-02 | feito | Codex | Procedure usa cursores externo/interno, função, IF e tratamento de exceções; conta faltas pelas regras propostas, evita ocorrência duplicada por período/regra e apresenta os quatro totais pedidos. |
| T-10 | Testes das duas procedures (`sql/T-10_testes_procedures.sql`) | T-08, T-09 | feito | Codex | Casos válidos e inválidos verificam auditoria, suspeitas, faltas, limite, não duplicidade e resumos em banco limpo. |

### Consultas obrigatórias

- **3:** horários com agendamentos confirmados acima da média de horários da mesma modalidade; exibir data, início, tipo, vagas ofertadas, reservas, vagas disponíveis e taxa de ocupação.
- **4:** usuários com 5+ refeições no semestre e nenhuma ocorrência; exibir nome, categoria, refeições e permanência média.
- **5:** usuário com Pix confirmado acima da média da categoria e saldo abaixo da média; exibir nome, categoria, maior pagamento, saldo e média do saldo da categoria.
- **6:** funcionários com 3+ tipos entre conferência, acesso, análise de ocorrência e aplicação de penalidade em 2+ meses; exibir perfil e quantidade por tipo.
- **7:** usuários com refeições em todos os meses do semestre em que havia horários disponíveis para sua categoria e total acima da média da categoria; exibir nome, categoria, meses e total.
- **8:** horários com ao menos uma refeição realizada por usuário de cada categoria; exibir data, tipo, início e total atendido.
- **9:** usuários cujos créditos vêm de Pix confirmado, débitos de refeições realizadas e sem pagamento pendente/rejeitado; exibir saldo, créditos, débitos e refeições.
- **10:** usuários que cumprem simultaneamente: agendaram em 60%+ dos meses com horários; refeições acima da média da categoria; nenhuma penalidade; saldo acima da média; Pix confirmado em 3+ datas. Exibir nome, categoria, agendamentos, refeições, comparecimento, saldo e créditos.

### Procedures obrigatórias

- **`processar_faltas_mensais(mes, ano, limite_faltas)`:** percorre usuários e agendamentos confirmados no período; conta agendamento sem entrada e não cancelado no prazo; acima do limite, registra ocorrência inicial sem duplicar mesmo período/regra. Relata usuários analisados, faltas, ocorrências e usuários acima do limite. Usar `calcular_total_faltas(id_usuario, mes, ano)`, dois cursores, IF e tratamento de exceções.
- **`auditar_carteiras_usuarios()`:** percorre carteiras e movimentações; calcula créditos menos débitos válidos, compara com saldo armazenado e grava divergências na tabela nova. Detecta pagamento confirmado sem crédito, crédito ligado a pagamento rejeitado, débito sem consumo e movimentação duplicada da mesma origem. Relata carteiras auditadas/consistentes/inconsistentes, pagamentos sem crédito e movimentações suspeitas. Usar `calcular_saldo_carteira(id_carteira)`, dois cursores, IF, acumuladores e tratamento de exceções.

## Fase 2 — Opcional após a Fase 1

| ID | Tarefa | Depende de | Status | Responsável | Critério de aceite |
|---|---|---|---|---|---|
| O2-01 | Restrições declarativas em `sql/O2-01_restricoes.sql` | T-02 | feito | Codex | NOT NULL, DEFAULT, CHECK e UNIQUE propostos são aceitos pelo MySQL 8 e recusam exemplos inválidos. |
| O2-02 | Triggers em `sql/O2-02_triggers.sql` | O2-01 | feito | Codex | Regras de saldo, imutabilidade, coerência, agendamento, acesso e penalidade são aplicadas no banco com mensagens em português. |
| O2-03 | Views em `sql/O2-03_views.sql` | T-02 | feito | Codex | Views de vagas, extrato, pagamentos pendentes, permanência, demanda e faltas retornam dados coerentes. |
| O2-04 | Procedures de fluxo Pix/agendamento em `sql/O2-04_procedures.sql` | O2-01, O2-02 | feito | Codex | Registrar Pix, confirmar pagamento e agendar refeição rodam em transação; erros de regra vêm do banco. |

## Fase 3 — Opcional: aplicação Flask fina

| ID | Tarefa | Depende de | Status | Responsável | Critério de aceite |
|---|---|---|---|---|---|
| O3-01 | Esqueleto Flask (antiga T-07): `.env`, conexão, layout, menu e seleção de usuário/funcionário | — | feito | Codex | Base existente preservada para as próximas telas. |
| O3-02 | Tela de carteira e extrato | O2-03, O3-01 | feito | Codex | Exibe saldo e extrato por SELECT em views; seleção limita-se a usuários com carteira e ausência de carteira mostra orientação clara. |
| O3-03 | Telas de registro e conferência Pix | O2-03, O2-04, O3-01 | feito | Codex | Consulta pendências em view e chama procedures; apresenta mensagens do banco. |
| O3-04 | Tela de agendamento | O2-03, O2-04, O3-01 | feito | Codex | Exibe vagas em view e chama procedure de agendamento. |
| O3-05 | Tela de consultas e views | T-03 a T-06, O2-03, O3-01 | feito | Codex | Executa as consultas 1–10 e exibe resultados e explicações curtas. |
| O3-06 | Roteiro de fala e manual do sistema | O3-02 a O3-05 | feito | Codex | PDF com falas para os slides atribuídos e PDF com preparação do MySQL, inicialização/uso do Flask e instruções dos testes. |
| O3-07 | Instruções de instalação e execução no README | O3-01 | feito | Codex | README explica instalação, configuração `.env` e inicialização local. |
| O3-08 | Horários de demonstração para 15–20/12/2026 | O3-04 | feito | Codex | Script idempotente cadastra almoço e jantar abertos por dia; horários aparecem no app até 20/12/2026. |

## Fora do escopo

Login real, leitura de QR Code, upload real de comprovantes, deploy e interface de ocorrências/penalidades.










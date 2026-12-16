# MEMORIA — Estado do projeto (qualquer agente atualiza aqui)

> Regra: tudo que for feito por qualquer agente ou pessoa entra no **Log** (no fim). Leia só "Estado atual" e as últimas 10 entradas do Log.

## Estado atual (resumo)

**Projeto:** modelagem de banco de dados do Sistema de Gestão do Restaurante Universitário da UFRB (disciplina Banco de Dados, prof. Dr. Tiago Palma Pagano).
**Equipe:** Rafael Silva, Lincoln Meira, João Pedro Silva, Mateus Cardoso, Luiz Henrique.
**Enunciado da disciplina:** as duas equipes recebem o mesmo minimundo e cada equipe deve realizar todas as dez consultas e as duas procedures obrigatórias.

**Já existe (pronto):**
- T-01 concluída: P1–P6 corrigidos; esquema, dados e consultas validados em banco temporário MySQL 8.0.36.
- T-02 concluída: massa fictícia ampliada em `sql/T-02_dados_exemplo.sql`; saldos reconciliados com as movimentações.
- Esqueleto Flask da antiga T-07 concluído e mantido como base opcional da Fase 3.
- Minimundo, modelo conceitual (Chen, 16 entidades, 22 relacionamentos), DER / modelo relacional (16 tabelas, 99 campos) e 75 regras de negócio (RN-01 a RN-75, arquivo `docs/Regras_de_Negocio_RU_UFRB.md`).
- SQL de criação `Banco_Restaurante_UFRB.sql` (MySQL 8, banco `ru_ufrb`): só PK, FK e UNIQUE. Sem `NOT NULL` extra, `CHECK`, triggers, views nem procedures.
- Dados de exemplo `dados_exemplo_RU_UFRB.sql` e arquivo de consultas do minimundo com cinco consultas; T-01 corrigiu as consultas 1 e 2. O enunciado agora exige dez consultas no total.
- Artigo (minuta LaTeX): `artigo_RU_UFRB.tex` / `.pdf`.
- Slides: `apresentacao_RU_UFRB_v2.pptx` (23 slides) e `Template_Apresentacao_UFRB.potx/.pptx`. O colega tem um deck Beamer (25 slides, `main.pdf`).

**Em andamento / próximo:** prioridade para as consultas 3–10 e as procedures `auditar_carteiras_usuarios` e `processar_faltas_mensais`. Restrições, triggers, views, procedures `sp_*` e demais telas Flask passam a ser opcionais após a Fase 1 obrigatória. O esqueleto Flask inicial está pronto; ver `ESCOPO.md`.

## Decisões e propostas

| # | Decisão | Impacto |
|---|---|---|
| D1 | Pagamento separado do agendamento; ligação só via `CARTEIRA` e `MOVIMENTACAO` | Sem FK entre `AGENDAMENTO` e `PAGAMENTO_PIX` |
| D2 | Débito no momento do agendamento | Reserva o saldo |
| D3 | Cancelamento devolve por crédito de estorno | Se implementado, `UNIQUE(id_agendamento)` em `MOVIMENTACAO` passa a `UNIQUE(id_agendamento, tipo)` |
| D4 | Penalidade nunca é excluída, só `REVOGADA` | Campos de revisão a definir |
| D5 | App de demonstração em Flask com telas (o professor espera telas) | Ver `ESCOPO.md` |
| D7 | **Toda a lógica de negócio no banco** (CHECK, triggers, views, procedures); o app só faz `SELECT` em views e `CALL` de procedures | Matéria é Banco de Dados; saldo mantido por trigger (proposta) |
| D6 | Valores de refeição são fictícios (almoço R$ 8,00, jantar R$ 6,00) | Trocar se houver preço real |
| D8 | Proposta, aguardando confirmação da equipe: “agendamento confirmado” nas consultas e procedures significa status `AGENDADO` ou `ATENDIDO`, pois `CONFIRMADO` não faz parte do domínio atual | Não tratar como decisão definitiva até a equipe confirmar |
| D9 | Proposta, aguardando confirmação da equipe: manter D2 (débito no agendamento) e considerar válido o débito ligado a agendamento `AGENDADO` ou `ATENDIDO`; débito sem referência é suspeito | Compatibilizar auditoria com o modelo atual sem alterar D2 |
| D10 | Proposta, aguardando confirmação da equipe: como não há data do cancelamento, considerar `CANCELADO` como cancelado no prazo; falta é agendamento `AGENDADO` ou `FALTA` do mês sem `REGISTRO_ACESSO` `ENTRADA` | Regra provisória para `processar_faltas_mensais` |

## Problemas conhecidos (corrigir antes de demonstrar)

| # | Problema | Onde | Correção / status |
|---|---|---|---|
| P1 | Saldo da carteira 1 estava `22.00`, mas créditos − débitos = `14.00` | `dados_exemplo_RU_UFRB.sql` | **Resolvido:** saldo alterado para `14.00` |
| P2 | Consulta 1 filtrava agendamento `'CONFIRMADO'`, status que não existe (só `AGENDADO`, `ATENDIDO`, `CANCELADO`, `FALTA`) | `CONSULTAS_do_MiniMundo.sql` | **Resolvido:** filtro alterado para `AGENDADO` e `ATENDIDO` |
| P3 | Consulta 1 usava nomes de tabela em minúsculas; as tabelas são MAIÚSCULAS | `CONSULTAS_do_MiniMundo.sql` | **Resolvido:** nomes de tabelas padronizados em maiúsculas |
| P4 | Consulta 2 retornava vazio com os dados anteriores | `dados_exemplo_RU_UFRB.sql` | **Resolvido:** massa de exemplo contém 3 Pix em datas distintas e 5 débitos para a mesma carteira |
| P5 | Penalidade 1 estava ligada a ocorrência `IMPROCEDENTE` (conflita com RN-71) | `dados_exemplo_RU_UFRB.sql` | **Resolvido:** ocorrência alterada para `PROCEDENTE`; contestação recusada e penalidade revogada |
| P6 | Typo `agendamneto` no alias da consulta 1 | `CONSULTAS_do_MiniMundo.sql` | **Resolvido:** alias corrigido para `usuarios_com_agendamento` |
| P7 | SQL tem só PK, FK e UQ (a Fase 1 do `ESCOPO.md` resolve); o deck do colega diz que há `CHECK`, triggers e views | slides vs SQL | Alinhar o que é implementado e o que é proposto |
| P8 | Deck do colega: "17 tabelas/entidades" (são 16), "[minimundo]" solto, tabela do slide 14 sobreposta, logo CETEC cobrindo texto, recortes de diagrama cortados | `main.pdf` / `.tex` | Corrigir no `.tex` |

## Mapa de arquivos (estrutura real do repositório)

| Caminho | O que é |
|---|---|
| `Banco_Restaurante_UFRB.sql` (raiz) | Criação do banco e das 16 tabelas |
| `dados_exemplo_RU_UFRB.sql` (raiz) | Dados fictícios |
| `CONSULTAS_do_MiniMundo.sql` (raiz) | 2 consultas analíticas |
| `README.md` (raiz) | README do repositório |
| `DER_draw.io/` | `DER_Restaurante_Universitario_UFRB.drawio`, `Modelo_Relacional_Chen_Restaurante_Universitario_UFRB.drawio` |
| `docs/` | Minimundo (PDF), Modelo Conceitual (PDF), `Modelo_Lógico_RU_UFRB_Esquema.md`, `Regras_de_Negocio_RU_UFRB.md` (75 regras) |
| `sql/02_restricoes.sql` a `sql/06_testes.sql` | Restrições, triggers, views, procedures e testes (a criar) |
| `app/` | Aplicação Flask (a criar) |
| Fora do repositório por enquanto | `artigo_RU_UFRB.tex/.pdf`, `apresentacao_RU_UFRB_v2.pptx`, `Template_Apresentacao_UFRB.*` (sugestão: guardar em `docs/artigo/` e `docs/slides/`) |

| P9 | RN-22 recomenda impedir agendamentos ativos duplicados do mesmo usuário no mesmo horário, mas a massa atual já contém duplicatas ativas (ex.: usuário 1 no horário 1) | `dados_exemplo_RU_UFRB.sql` | UNIQUE foi omitida em O2-01 para manter a carga; decidir correção da massa ou validação por trigger antes de impor a regra |

## Log (só acrescentar no fim; mais recente por último)

- 2026-12-08 | Claude | — | — | Modelo conceitual, DER, SQL, dados, consultas e regras de negócio recebidos da equipe | arquivos: ver Mapa | —
- 2026-12-09 | Claude | — | — | Artigo LaTeX e PDF gerados (14 pág.) a partir do minimundo, modelos e SQL | arquivos: artigo_RU_UFRB.tex/.pdf | compilado com pdflatex
- 2026-12-09 | Claude | — | — | Apresentação PPTX (23 slides) no estilo do template Beamer UFRB e template reutilizável (.potx/.pptx) | arquivos: apresentacao_RU_UFRB_v2.pptx, Template_Apresentacao_UFRB.* | validado, sem conferência visual
- 2026-12-09 | Claude | — | — | Auditoria do SQL e das consultas em SQLite: encontrados P1 a P6; lista de correções do deck do colega (P8) | — | consulta 1 retorna `Discente,1,1`; consulta 2 retorna vazio
- 2026-12-09 | Claude | — | — | Criados `SKILL_agentes.md`, `MEMORIA.md` e `ESCOPO.md` | arquivos: os 3 | —
- 2026-12-09 | Claude | — | — | Escopo reescrito: lógica toda no banco (Fase 1: restrições, triggers, views, procedures, testes) e app Flask como camada fina (Fase 2); `SKILL_agentes.md` e `MEMORIA.md` ajustados (D7) | arquivos: ESCOPO.md, SKILL_agentes.md, MEMORIA.md | —
- 2026-12-09 | Claude | — | — | Mapa de arquivos e estrutura do `ESCOPO.md` ajustados à estrutura real de pastas do repositório (SQL originais ficam na raiz; novos em `sql/` e `app/`) | arquivos: MEMORIA.md, ESCOPO.md | —

- 2026-12-09 | Codex | aplicacao | T-01 | Corrigidos saldo, consultas e coerência do exemplo de penalidade; P1 a P6 resolvidos | arquivos: dados_exemplo_RU_UFRB.sql, CONSULTAS_do_MiniMundo.sql, ESCOPO.md, MEMORIA.md | verificação estática; MySQL local recusou root sem senha, execução em banco limpo não realizada

- 2026-12-09 | Codex | aplicacao | T-01 | IDs duplicados da massa adicional corrigidos; esquema, dados e cinco consultas executados em banco temporário limpo MySQL 8.0.36 | arquivos: dados_exemplo_RU_UFRB.sql, MEMORIA.md | testado: carga sem erros; todas as consultas executaram e a consulta financeira retornou Ana Oliveira

- 2026-12-09 | Codex | aplicacao | T-07 | Criado esqueleto Flask com conexão .env, layout, menu e seleção de usuário/funcionário na sessão | arquivos: app/app.py, app/db.py, app/templates/base.html, app/templates/inicio.html, app/requirements.txt, app/.env.example, .gitignore, ESCOPO.md, MEMORIA.md | testado: Flask test client com banco temporário MySQL 8.0.36; GET e POST passaram
- 2026-12-09 | Codex | aplicacao | T-00 | Replanejado o escopo conforme o enunciado obrigatório das duas equipes; D8–D10 registradas como propostas pendentes de confirmação | arquivos: ESCOPO.md, MEMORIA.md | revisado; sem alterações de código
- 2026-12-09 | Codex | aplicacao | T-02 | Massa de exemplo ampliada para agosto–dezembro, com categorias, refeições, Pix, acessos e operações em meses distintos; saldos reconciliados | arquivos: sql/T-02_dados_exemplo.sql, ESCOPO.md, MEMORIA.md | testado: carga MySQL 8.0.36 limpa; 0 divergências de saldo, 4 categorias com 2+ usuários, refeições em 5 meses e consultas existentes executaram
- 2026-12-09 | Codex | aplicacao | T-03 | Implementadas consultas 3 e 4: reservas acima da média por modalidade e frequência/permanência sem ocorrências | arquivos: sql/T-03_consultas_03_04.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36 limpo; consulta 3 retornou 2 horários e consulta 4 retornou Ana com 9 refeições e 32,8 min médios

- 2026-12-09 | Codex | aplicacao | T-04 | Implementadas consultas 5 e 6 com médias correlacionadas, EXISTS e operações por funcionário | arquivos: sql/T-04_consultas_05_06.sql, ESCOPO.md, MEMORIA.md | testado: banco limpo MySQL 8.0.36; consulta 5 encontrou Lucas e consulta 6 Mariana com 4 tipos em 4 meses

- 2026-12-09 | Codex | aplicacao | T-05 | Implementadas consultas 7 e 8 com cobertura de meses disponíveis e presença de todas as categorias | arquivos: sql/T-05_consultas_07_08.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36 limpo; Ana retornou 5 meses/9 refeições e horário de setembro retornou 4 categorias

- 2026-12-09 | Codex | aplicacao | T-06 | Implementadas consultas 9 e 10 para validar origens do extrato e os cinco critérios de frequência/financeiro | arquivos: sql/T-06_consultas_09_10.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36 limpo; Ana retornou em ambas com 9 refeições, 100% presença, saldo 48 e créditos 120

- 2026-12-09 | Codex | aplicacao | T-07 | Criada tabela AUDITORIA_CARTEIRA para registrar saldos divergentes sem alterar o esquema oficial | arquivos: sql/T-07_auditoria_carteiras.sql, ESCOPO.md, MEMORIA.md | testado: DDL executado em banco MySQL 8.0.36 temporário; 8 colunas e duas FKs

- 2026-12-09 | Codex | aplicacao | T-08 | Criadas a função de saldo líquido válido e a procedure de auditoria com dois cursores, resumo e registro de divergências | arquivos: sql/T-08_auditar_carteiras.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36; cenário normal 10/10 consistentes; injeção de três suspeitas produziu 1 divergência, 1 pagamento sem crédito e 3 suspeitas

- 2026-12-09 | Codex | aplicacao | T-09 | Criadas função e procedure mensal de faltas, com cursores, contagem, ocorrência ABERTA e prevenção de duplicidade por usuário/período/regra | arquivos: sql/T-09_processar_faltas.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36; três faltas em agosto, três ocorrências na primeira execução e zero novas na segunda

- 2026-12-09 | Codex | aplicacao | T-10 | Criado roteiro SQL de testes válidos, inválidos, divergências, suspeitas e duplicidade para as duas procedures | arquivos: sql/T-10_testes_procedures.sql, ESCOPO.md, MEMORIA.md | testado: execução ponta a ponta em banco limpo MySQL 8.0.36; todos os casos exibiram PASSOU

- 2026-12-09 | Codex | aplicacao | O2-01 | Aplicados NOT NULL, defaults, CHECKs e UNIQUE compatíveis com a massa; contestação alinhada ao domínio REJEITADA | arquivos: sql/O2-01_restricoes.sql, dados_exemplo_RU_UFRB.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36; esquema/dados/restrições carregados e cinco operações inválidas recusadas; UNIQUE de agendamento pendente por duplicatas existentes
- 2026-12-09 | Codex | aplicacao | O2-02 | Criados triggers de validação de movimentações, agendamentos, acessos e penalidades, incluindo saldo automático e imutabilidade | arquivos: sql/O2-02_triggers.sql, ESCOPO.md, MEMORIA.md | testado: carregamento em banco temporário limpo MySQL 8.0.36; crédito, débito, entrada/saída, atualização do saldo e revogação executados com sucesso

- 2026-12-09 | Codex | aplicacao | O2-03 | Criadas views para vagas, extrato, Pix pendentes, permanência, demanda por categoria e faltas mensais | arquivos: sql/O2-03_views.sql, ESCOPO.md, MEMORIA.md | testado: seis views criadas e consultadas em banco MySQL 8.0.36 temporário com dados ampliados

- 2026-12-09 | Codex | aplicacao | O2-04 | Criadas procedures transacionais para registrar Pix, conferir Pix e agendar refeição; saldo lançado pelos triggers | arquivos: sql/O2-04_procedures.sql, ESCOPO.md, MEMORIA.md | testado: MySQL 8.0.36; Pix registrado e confirmado, crédito lançado e agendamento debitado; saldo de R$ 26,00 coerente

- 2026-12-09 | Codex | aplicacao | O3-02 | Adicionada tela de saldo e extrato, consultando views de carteira | arquivos: sql/O2-03_views.sql, app/app.py, app/templates/base.html, app/templates/carteira.html, ESCOPO.md, MEMORIA.md | testado: Flask test client em banco temporário MySQL 8.0.36, incluindo consulta de saldo e movimentos

- 2026-12-09 | Codex | aplicacao | O3-03 | Adicionadas telas para registrar Pix e conferir pagamentos pendentes via procedures | arquivos: sql/O2-03_views.sql, app/app.py, app/templates/base.html, app/templates/pix.html, ESCOPO.md, MEMORIA.md | testado: Flask test client em banco temporário MySQL 8.0.36; registro e confirmação produziram respostas de sucesso

- 2026-12-09 | Codex | aplicacao | O3-04 | Adicionada tela que lista horários disponíveis em view e chama a procedure transacional de agendamento | arquivos: app/app.py, app/templates/base.html, app/templates/agendamento.html, ESCOPO.md, MEMORIA.md | testado: Flask test client criou reserva e débito em banco temporário MySQL 8.0.36

- 2026-12-09 | Codex | aplicacao | O3-05 | Criada tela genérica para executar as consultas 1–10; parser remove comentários SQL antes da separação de instruções | arquivos: app/app.py, app/templates/base.html, app/templates/consultas.html, ESCOPO.md, MEMORIA.md | testado: Flask test client executou as dez consultas no MySQL 8.0.36 temporário

- 2026-12-09 | Codex | aplicacao | O3-06 | Escrito roteiro de até cinco minutos; captura de tela bloqueada por falha do renderizador em Chrome e Edge no ambiente | arquivos: docs/Roteiro_Demonstracao.md, ESCOPO.md, MEMORIA.md | testado: roteiro revisado; Chrome e Edge headless falharam com encerramento do processo gráfico, sem PNG gerado


- 2026-12-09 | Codex | aplicacao | O3-07 | Documentadas instalação, carga ordenada do banco, configuração segura do .env e inicialização local | arquivos: README.md, ESCOPO.md, MEMORIA.md | testado: fluxo completo em banco temporário MySQL 8.0.36 e Flask; dez consultas e operações Pix/agendamento aprovadas

- 2026-12-15 | Codex | aplicacao | O3-06 | Criados PDFs de fala para os slides 23–26 e manual de execução e testes do app Flask/MySQL | arquivos: docs/Roteiro_Fala_Slides_23_26.md, docs/Roteiro_Fala_Slides_23_26.pdf, docs/Manual_Execucao_e_Testes.md, docs/Manual_Execucao_e_Testes.pdf, ESCOPO.md, MEMORIA.md | testado: PDFs verificados estruturalmente (cabeçalho, páginas, xref e EOF); testes SQL documentados para banco descartável

- 2026-12-15 | Codex | aplicacao | O3-08 | Cadastrados horários fictícios de almoço e jantar entre 15 e 20/12/2026 para a demonstração | arquivos: sql/O3-08_horarios_demonstracao_dez2026.sql, ESCOPO.md, MEMORIA.md | testado: script executado duas vezes; total permaneceu em 12 horários abertos e os 12 aparecem na view usada pelo app

- 2026-12-15 | Codex | aplicacao | O3-02 | Corrigida seleção de usuários sem carteira e removido 404 genérico nas telas de carteira e Pix | arquivos: app/app.py, app/templates/inicio.html, ESCOPO.md, MEMORIA.md | testado: Flask test client conferiu seleção, carteira existente e mensagem orientativa para usuário sem carteira

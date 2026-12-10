# Roteiro de demonstração (até 5 minutos)

## Preparação

Carregue, nesta ordem, o esquema oficial, `dados_exemplo_RU_UFRB.sql`, `sql/T-02_dados_exemplo.sql`, `sql/O2-01_restricoes.sql`, `sql/O2-02_triggers.sql`, `sql/O2-03_views.sql`, `sql/O2-04_procedures.sql`, `sql/T-07_auditoria_carteiras.sql`, `sql/T-08_auditar_carteiras.sql` e `sql/T-09_processar_faltas.sql`. Inicie a aplicação conforme o README e selecione um usuário e um funcionário.

## Apresentação

| Tempo | Ação |
|---|---|
| 0:00–0:30 | Apresente o seletor de usuário/funcionário e explique que o Flask lê views e chama procedures. |
| 0:30–1:10 | Abra **Carteira e extrato** e mostre o saldo e os créditos/débitos. |
| 1:10–2:00 | Em **Pix**, registre um pagamento fictício; confira-o como funcionário e mostre o crédito refletido no extrato. |
| 2:00–2:40 | Em **Agendamento**, escolha um horário disponível. Mostre o débito automático e a recusa do banco para saldo insuficiente ou reserva duplicada. |
| 2:40–3:20 | Em **Consultas e views**, execute as consultas 1, 6 e 10, destacando resultados de categoria, operação de funcionários e frequência. |
| 3:20–4:30 | No cliente MySQL, execute `CALL auditar_carteiras_usuarios();` e `CALL processar_faltas_mensais(8, 2026, 0);`. Mostre os resumos e os registros de auditoria/ocorrência. |
| 4:30–5:00 | Recapitule que regras, saldo e validações ficam no MySQL e encerre. |

Os dados e identificadores Pix usados na demonstração são fictícios. O comprovante é apenas um nome de arquivo; a aplicação não faz upload.

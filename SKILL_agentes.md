# SKILL — Como o agente deve trabalhar neste projeto

Projeto: sistema de demonstração do banco do Restaurante Universitário da UFRB (MySQL com a lógica toda no banco + Flask como camada fina).
Vale para qualquer agente de IA (Claude, ChatGPT, Codex, Copilot, Cursor etc.) e para qualquer integrante da equipe.

## 1. Antes de qualquer coisa (ordem fixa)

1. Leia `MEMORIA.md`, **só** a seção "Estado atual" e as **últimas 10 entradas** do "Log". Não leia o resto.
2. Leia `ESCOPO.md`, **só** a tarefa que você vai fazer (procure pelo ID, ex.: `T-05`).
3. Marque a tarefa como `em andamento` com seu nome/agente em `ESCOPO.md` **antes** de começar (evita dois agentes na mesma tarefa).
4. Só então abra os arquivos de código necessários.

## 2. Economia de tokens

- **Não releia** arquivos que já estão resumidos em `MEMORIA.md`.
- Em arquivos grandes (SQL, `.tex`, PDFs), use busca (`grep`, `rg`, buscar pelo nome da tabela ou da procedure) e leia só o trecho. Não cole o arquivo inteiro.
- **Não reimprima arquivos inteiros** na resposta. Mostre só o trecho alterado ou o diff.
- Respostas curtas: o que mudou, onde, como testar. Sem introdução, sem repetir o pedido, sem resumo no fim.
- Não explique o que o usuário já sabe. Explique só decisões não óbvias, em 1 ou 2 linhas.
- Uma tarefa por vez. Se a tarefa for grande, quebre em subtarefas no `ESCOPO.md` em vez de tentar tudo de uma vez.
- Pergunte **uma** coisa por vez, e só se não der para decidir com o que está nos arquivos.
- Não gere documentos, READMEs ou testes que ninguém pediu.

## 3. Regras do projeto (não quebrar)

- **Banco:** `ru_ufrb`, MySQL 8, 16 tabelas. O esquema oficial está em `Banco_Restaurante_UFRB.sql`. Não mude tabelas ou colunas sem registrar uma **decisão** em `MEMORIA.md` e avisar a equipe.
- **Pagamento ≠ agendamento:** não existe FK entre `AGENDAMENTO` e `PAGAMENTO_PIX`. A ligação financeira passa só por `CARTEIRA` e `MOVIMENTACAO`.
- **Débito no agendamento** (decisão da equipe). Cancelamento devolve por uma movimentação de crédito (estorno).
- `MOVIMENTACAO` é imutável: nunca `UPDATE` nem `DELETE` nela. Correção é estorno.
- **Toda a lógica de negócio fica no banco** (CHECK, triggers, views, procedures), porque a matéria é Banco de Dados. O app Flask é só uma camada fina: faz `SELECT` em views e `CALL` de procedures. Nunca `INSERT`/`UPDATE`/`DELETE` direto em tabelas e nenhuma regra de negócio em Python. Operações com várias etapas vão em procedures, dentro de **transação**.
- Erros de regra usam `SIGNAL SQLSTATE '45000'` com mensagem em português; o app mostra essa mensagem sem reescrever.
- Scripts SQL em arquivos separados e numerados (`sql/02_restricoes.sql` a `sql/06_testes.sql`); não editar `Banco_Restaurante_UFRB.sql`.
- Nomes de tabela em **MAIÚSCULAS** nas consultas (`CARTEIRA`, não `carteira`), para funcionar no MySQL em Linux.
- Senhas e usuário do banco ficam em `.env` (nunca no código nem no Git).
- Dados de exemplo são fictícios. Não invente dados reais da UFRB (preço, nomes, matrículas).

## 4. Git (cada pessoa/agente em sua branch)

- Trabalhe na **sua branch** (`feat/<tarefa>-<nome>`), nunca direto na `main`.
- Cada tipo de objeto em seu arquivo (`sql/03_triggers.sql`, `sql/04_views.sql`, `sql/05_procedures.sql`); não edite `Banco_Restaurante_UFRB.sql`, para evitar conflito.
- Commits pequenos, com mensagem `T-XX: o que foi feito`.
- Antes de começar, traga a `main` para a sua branch (`git merge main`).
- Não mexa em arquivo de outra tarefa. Se precisar, registre no log e avise.

## 5. Ao terminar (obrigatório)

1. Teste o que fez (rode a tela, a procedure ou a consulta) e diga **como** testou.
2. Atualize `ESCOPO.md`: marque a tarefa `feito` (ou `bloqueado`, com o motivo).
3. Acrescente **uma entrada** no fim do "Log" de `MEMORIA.md` usando o modelo abaixo.
4. Se descobriu erro ou decisão nova, registre em "Problemas conhecidos" ou "Decisões" de `MEMORIA.md`.

Modelo de entrada do log:

```
- AAAA-MM-DD | agente/pessoa | branch | T-XX | o que foi feito (1 linha) | arquivos: a.py, b.sql | testado: como
```

## 6. Se algo não bater

- Se `MEMORIA.md`, `ESCOPO.md` e o código discordarem, **o código e o SQL valem mais**. Corrija os `.md` e registre.
- Se faltar informação (usuário do MySQL, porta, preço real), não invente: pergunte ou deixe `TODO` visível.
- Se um problema conhecido afetar sua tarefa (ver `MEMORIA.md`), avise antes de continuar.

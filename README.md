# Sistema de Gestão do Restaurante Universitário da UFRB

Projeto da disciplina de Banco de Dados da Universidade Federal do Recôncavo da Bahia (UFRB).

O objetivo é modelar e implementar o banco de dados de um sistema de gestão do
Restaurante Universitário (RU), cobrindo cadastro de usuários, agendamento de
refeições, carteira de créditos com pagamentos via Pix, controle de acesso e
permanência, ocorrências e penalidades, e administração da demanda.

## Conteúdo do repositório

| Arquivo | Descrição |
|---|---|
| `Minimundo.pdf` | Descrição do problema |
| `Modelo_Conceitual.pdf` | Diagrama entidade-relacionamento, com entidades em retângulos e relacionamentos representados por dois triângulos |
| `Modelo_Lógico.md` | Esquema relacional com chaves primárias e estrangeiras |
| `Regras_de_Negocio.md` | Restrições e regras de negócio do sistema |
| `Banco_Restaurante_UFRB.sql` | Script de criação do banco físico (MySQL 8+) |

## Instalação e execução

### Requisitos

- MySQL 8.0 ou superior.
- Python 3.10 ou superior.

### Preparar o banco

No cliente MySQL, execute os arquivos nesta ordem. O primeiro cria o banco e as tabelas; os demais carregam os dados e a lógica adicional:

```sql
SOURCE C:/caminho/para/o/projeto/Banco_Restaurante_UFRB.sql;
SOURCE C:/caminho/para/o/projeto/dados_exemplo_RU_UFRB.sql;
SOURCE C:/caminho/para/o/projeto/sql/T-02_dados_exemplo.sql;
SOURCE C:/caminho/para/o/projeto/sql/O2-01_restricoes.sql;
SOURCE C:/caminho/para/o/projeto/sql/O2-02_triggers.sql;
SOURCE C:/caminho/para/o/projeto/sql/O2-03_views.sql;
SOURCE C:/caminho/para/o/projeto/sql/T-07_auditoria_carteiras.sql;
SOURCE C:/caminho/para/o/projeto/sql/T-08_auditar_carteiras.sql;
SOURCE C:/caminho/para/o/projeto/sql/T-09_processar_faltas.sql;
SOURCE C:/caminho/para/o/projeto/sql/O2-04_procedures.sql;
```

Troque `C:/caminho/para/o/projeto` pelo caminho local do repositório. Os arquivos de consulta T-03 a T-06 são usados pela tela de consultas.

### Configurar e iniciar o Flask

Na raiz do projeto, crie `.env` a partir do exemplo e preencha a senha do MySQL:

```powershell
Copy-Item app/.env.example .env
```

Edite `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` e `DB_PASSWORD` em `.env`. O exemplo usa `root` e senha vazia; preencha `DB_PASSWORD` com a senha configurada no seu MySQL. Não envie `.env` ao Git.

No PowerShell, na raiz do projeto:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r app/requirements.txt
python -m app.app
```

Abra `http://127.0.0.1:5000`, selecione um usuário e um funcionário e navegue pelas telas. A aplicação lê dados em views e chama procedures para registrar/conferir Pix e agendar refeições. O comprovante Pix é demonstrativo: informe um nome fictício, pois não há upload de arquivo.

O roteiro da apresentação está em [`docs/Roteiro_Demonstracao.md`](docs/Roteiro_Demonstracao.md). As capturas podem ser armazenadas em `docs/prints/`.

## Principais decisões de projeto

- Pagamentos são tratados como créditos na carteira do usuário, separados dos
  agendamentos. Um pagamento pode financiar várias refeições.
- Cada movimentação financeira tem origem em um pagamento (crédito) ou em um
  agendamento (débito).

## Equipe

- Rafael Silva
- Lincoln Meira
- João Pedro Silva
- Mateus Cardoso
- Luiz Henrique


**Disciplina:** Banco de Dados | **Professor(a):** _(Lincoln, Mateus, João, Rafael e Luiz)_ | **Semestre:** _(ex.: 2026.2)_




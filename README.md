# Sistema de Gestão do Restaurante Universitário da UFRB

Projeto acadêmico de banco de dados para apoiar a gestão do Restaurante Universitário da UFRB. O repositório contém a modelagem, o banco MySQL, dados fictícios, dez consultas analíticas, procedures e uma aplicação Flask demonstrativa.

## Por onde começar

- **Quer entender o problema?** Leia o [minimundo](<docs/Minimundo_ Sistema de Gestão do Restaurante Universitário da UFRB_comconsultas.pdf>).
- **Quer ver todas as consultas?** Abra [`CONSULTAS_do_MiniMundo.sql`](CONSULTAS_do_MiniMundo.sql). Esse arquivo reúne as **dez consultas** em sequência. Se preferir, as consultas 3 a 10 também estão separadas em pares nos arquivos `sql/T-03` a `sql/T-06`.
- **Quer criar e carregar o banco?** Siga a seção [Preparar o banco](#preparar-o-banco) nesta ordem. Não execute os arquivos de dados mais de uma vez no mesmo banco.
- **Quer rodar a aplicação?** Siga [Iniciar a aplicação Flask](#iniciar-a-aplicação-flask) depois de carregar o banco e instalar os scripts SQL.

## Organização dos arquivos

```text
.
├── README.md                         # Guia de entrada do projeto
├── Banco_Restaurante_UFRB.sql        # Cria o banco ru_ufrb e suas 16 tabelas
├── dados_exemplo_RU_UFRB.sql         # Carga inicial de dados fictícios
├── CONSULTAS_do_MiniMundo.sql        # Consultas 1 a 10, em um único arquivo
├── sql/                              # Complementos, regras e consultas por pares
│   ├── T-02_dados_exemplo.sql        # Amplia a carga inicial
│   ├── T-03 ... T-06                # Consultas 3 a 10, separadas por pares
│   ├── T-07 ... T-10                # Auditoria, procedures e roteiro de testes SQL
│   └── O2-01 ... O2-04              # Restrições, triggers, views e procedures
├── app/                              # Aplicação demonstrativa Flask
│   ├── app.py                        # Rotas e telas
│   ├── db.py                         # Conexão MySQL via variáveis de ambiente
│   └── templates/                    # Páginas HTML da aplicação
├── docs/                             # Enunciado, modelos, regras e apresentação
│   ├── *Minimundo*.pdf               # Descrição do problema e consultas do enunciado
│   ├── *Conceitual*.pdf              # Modelo conceitual
│   ├── Modelo_Lógico_RU_UFRB_Esquema.md
│   ├── Regras_de_Negocio_RU_UFRB.md  # Regras de negócio documentadas
│   ├── Roteiro_Demonstracao.md       # Passos para apresentar o sistema
│   └── prints/                       # Pasta reservada para capturas da demonstração
└── DER_draw.io/                      # Diagramas editáveis do DER e modelo relacional
```

Os três arquivos SQL principais ficam na raiz para facilitar o primeiro uso. Os demais scripts SQL ficam agrupados em `sql/`; a documentação e os diagramas estão em suas próprias pastas.

## Preparar o banco

### Requisitos

- MySQL 8.0 ou superior.
- Para a aplicação web: Python 3.10 ou superior.

### Criar e carregar os dados

Em um **banco vazio**, execute os arquivos nesta ordem, usando MySQL Workbench ou o cliente de linha de comando:

1. `Banco_Restaurante_UFRB.sql` — cria `ru_ufrb` e as tabelas.
2. `dados_exemplo_RU_UFRB.sql` — insere os registros fictícios iniciais.
3. `sql/T-02_dados_exemplo.sql` — complementa os dados para demonstrar as consultas e funcionalidades.
4. `sql/O2-01_restricoes.sql` — acrescenta restrições de integridade.
5. `sql/O2-02_triggers.sql` — instala validações e atualização automática de saldo.
6. `sql/O2-03_views.sql` — cria views de consulta.
7. `sql/T-07_auditoria_carteiras.sql` — cria a tabela de auditoria de carteiras.
8. `sql/T-08_auditar_carteiras.sql` e `sql/T-09_processar_faltas.sql` — instalam as procedures obrigatórias.
9. `sql/O2-04_procedures.sql` — instala os fluxos demonstrativos de Pix e agendamento.

No Workbench, abra cada arquivo e execute o script completo com o banco selecionado. Para rodar as dez consultas manualmente, abra `CONSULTAS_do_MiniMundo.sql` e execute uma consulta por vez ou o arquivo inteiro.

> **Atenção:** os arquivos de carga usam IDs fixos e são feitos para uma instalação limpa. Se `ru_ufrb` já tem esses dados, não execute as cargas novamente: pode ocorrer erro de chave duplicada. Para testar do zero, use um banco vazio.

Os testes SQL das procedures estão em `sql/T-10_testes_procedures.sql`. Use-os em banco de teste, pois eles incluem cenários de validação.

## Iniciar a aplicação Flask

Na raiz do projeto, crie o arquivo `.env` usando o exemplo:

```powershell
Copy-Item app/.env.example .env
```

Edite `.env` e configure `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` e `DB_PASSWORD` de acordo com o MySQL local. Não compartilhe nem envie `.env` ao Git.

No PowerShell, a partir da raiz do projeto:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r app/requirements.txt
python -m app.app
```

Abra <http://127.0.0.1:5000>, selecione um usuário e um funcionário e navegue pelas telas. O comprovante Pix é demonstrativo: informe um nome fictício de arquivo; não há upload real.

## Documentação adicional

- [Modelo lógico](docs/Modelo_Lógico_RU_UFRB_Esquema.md)
- [Regras de negócio](docs/Regras_de_Negocio_RU_UFRB.md)
- [Roteiro de demonstração](docs/Roteiro_Demonstracao.md)
- Diagramas editáveis em `DER_draw.io/`
- Relatório e PDFs do trabalho em `docs/`

Os dados de usuários e pagamentos são fictícios e servem apenas para demonstração.

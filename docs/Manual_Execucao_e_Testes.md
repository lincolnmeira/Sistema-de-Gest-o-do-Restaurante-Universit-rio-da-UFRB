# Manual de execução e testes — Sistema RU/UFRB

Guia para preparar o MySQL, iniciar a aplicação Flask, percorrer as telas e executar os testes das procedures. Os comandos abaixo são para Windows PowerShell.

## 1. O que você precisa

- O repositório do projeto completo no computador.
- MySQL Server 8.0 ou superior e um cliente, como MySQL Workbench ou `mysql` no terminal.
- Python 3.10 ou superior.
- Acesso ao projeto e permissão para criar/carregar o banco `ru_ufrb`.

O Flask não substitui o MySQL: primeiro o servidor do banco precisa estar ativo e com os scripts carregados.

## 2. Iniciar e conferir o servidor MySQL

Abra o PowerShell. Localize o serviço instalado:

```powershell
Get-Service *MySQL*
```

Se estiver parado, inicie o serviço cujo nome apareceu. Em muitas instalações o nome é `MySQL80`:

```powershell
Start-Service MySQL80
Get-Service MySQL80
```

Se o nome for diferente, use o nome exibido no primeiro comando. Outra opção é iniciar o servidor pelo MySQL Installer ou pelo painel de serviços do Windows (`services.msc`).

Teste a conexão pelo cliente:

```powershell
mysql -u root -p
```

Digite a senha configurada para o MySQL. No prompt `mysql>`, confira a versão e encerre:

```sql
SELECT VERSION();
EXIT;
```

Se `mysql` não for reconhecido, abra o MySQL Workbench ou use o caminho completo para `mysql.exe` da instalação.

## 3. Criar e carregar o banco

> **Atenção:** o script `Banco_Restaurante_UFRB.sql` cria/recria a estrutura oficial. Não o execute em um banco com dados que queira preservar. Use uma instalação de demonstração ou faça backup antes.

No MySQL Workbench, conecte ao servidor, abra cada arquivo na ordem abaixo e execute o script inteiro. No cliente de linha de comando, entre com `mysql -u root -p` e use `SOURCE` para cada caminho, substituindo `C:/CAMINHO/DO/PROJETO` pelo caminho real do repositório.

```sql
SOURCE C:/CAMINHO/DO/PROJETO/Banco_Restaurante_UFRB.sql;
SOURCE C:/CAMINHO/DO/PROJETO/dados_exemplo_RU_UFRB.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/T-02_dados_exemplo.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/O2-01_restricoes.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/O2-02_triggers.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/O2-03_views.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/T-07_auditoria_carteiras.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/T-08_auditar_carteiras.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/T-09_processar_faltas.sql;
SOURCE C:/CAMINHO/DO/PROJETO/sql/O2-04_procedures.sql;
```

As consultas 1–10 são lidas dos arquivos SQL pelo app e não precisam ser copiadas para dentro de procedures. Para confirmar que a estrutura e as rotinas existem:

```sql
USE ru_ufrb;
SHOW FULL TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'ru_ufrb';
```

Se algum script der erro, pare e corrija a causa antes de seguir. Não carregue scripts fora de ordem.

## 4. Configurar e iniciar o Flask

Na raiz do repositório, crie o arquivo `.env` a partir do exemplo somente se ele ainda não existir; se já existir, preserve-o e apenas confira os valores:

```powershell
if (-not (Test-Path .env)) { Copy-Item app/.env.example .env }
notepad .env
```

Configure `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` e `DB_PASSWORD` para o seu MySQL. O banco esperado é `ru_ufrb`. Não compartilhe nem envie o `.env` ao Git.

Na raiz do projeto, prepare o ambiente Python e inicie o servidor web:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r app/requirements.txt
python -m app.app
```

Se o PowerShell bloquear a ativação do ambiente, use a política temporária apenas na janela atual:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\.venv\Scripts\Activate.ps1
```

Quando aparecer que o servidor está rodando, abra `http://127.0.0.1:5000` no navegador. Deixe o terminal aberto enquanto usa a aplicação. Para desligar o Flask, volte ao terminal e pressione `Ctrl+C`.

## 5. Usar as telas e fazer um teste guiado

Os dados do projeto são fictícios. Faça esta demonstração em um banco carregado para teste, pois registrar Pix ou agendamento altera os dados.

1. **Início:** selecione um usuário e um funcionário e salve/continue. A lista vem das views de ativos.
2. **Carteira e extrato:** confira o saldo e as movimentações de crédito e débito do usuário selecionado.
3. **Pix:** registre um pagamento de demonstração com identificador de transação único, valor válido e um nome fictício para o comprovante. O campo de comprovante é apenas texto; não há upload de arquivo nem integração com banco Pix real.
4. Na mesma tela, usando o funcionário selecionado, localize o pagamento pendente e confirme ou rejeite com a justificativa solicitada. Ao confirmar, volte ao extrato e confira o crédito. A decisão e as validações são processadas pelas procedures do MySQL.
5. **Agendamento:** selecione um horário aberto com vaga. Confirme a operação e volte ao extrato para verificar o débito. O banco pode recusar saldo insuficiente, horário indisponível ou reserva incompatível.
6. **Consultas e views:** execute uma consulta (por exemplo, 1 e 10) e confirme que a tabela de resultados aparece. As consultas são executadas no MySQL e os resultados são exibidos no navegador.
7. Se houver falha, leia a mensagem mostrada na página e o terminal do Flask. Confirme que o serviço MySQL continua ativo e que o `.env` aponta para o banco correto.

Depois do fluxo, pode-se conferir o extrato e os registros no Workbench. Não faça `UPDATE` nem `DELETE` direto na tabela `MOVIMENTACAO`; correções financeiras devem seguir as regras do banco.

## 6. Executar e entender os testes das procedures

O arquivo `sql/T-10_testes_procedures.sql` testa auditoria de carteira, detecção de suspeitas, processamento de faltas, limite, validação de parâmetros e não duplicidade.

> **Use somente em um banco descartável limpo.** Esse roteiro cria uma procedure de teste temporária, insere situações inválidas e altera restrições durante alguns casos. Não rode no banco de demonstração que deseja preservar nem em banco compartilhado.

Para isolar o teste, crie uma segunda instalação de MySQL ou um banco descartável limpo e carregue nele os scripts-base e as rotinas obrigatórias seguindo a seção 3. Faça uma cópia dos dados originais antes de executar os casos. Depois:

```sql
SOURCE C:/CAMINHO/DO/PROJETO/sql/T-10_testes_procedures.sql;
```

O script chama `sp_testes_obrigatorios()` e imprime mensagens `PASSOU` para os casos validados. Verifique se todos os blocos esperados aparecem e se o cliente terminou sem erro SQL. A procedure temporária é removida ao final. Se houver uma mensagem `Falhou`, considere o teste malsucedido e preserve a saída do MySQL para investigação.

Também é possível demonstrar as rotinas obrigatórias manualmente no banco de demonstração, sem o script de casos inválidos:

```sql
USE ru_ufrb;
CALL auditar_carteiras_usuarios();
CALL processar_faltas_mensais(8, 2026, 0);
```

A primeira chamada apresenta o resumo da auditoria e registra divergências encontradas. A segunda processa agosto de 2026 com limite zero para a massa de exemplo do projeto; adapte mês, ano e limite se estiver usando outros dados.

## 7. Checklist rápido

- [ ] Serviço MySQL ativo e conexão confirmada.
- [ ] Scripts carregados na ordem indicada, sem erros.
- [ ] `.env` aponta para `ru_ufrb` e contém as credenciais locais corretas.
- [ ] Flask inicia e abre em `http://127.0.0.1:5000`.
- [ ] Seleção de usuário/funcionário e consulta de carteira funcionam.
- [ ] Pix, conferência, agendamento e consultas foram percorridos com dados de teste.
- [ ] Testes SQL da T-10 executados apenas em banco descartável, se necessário.

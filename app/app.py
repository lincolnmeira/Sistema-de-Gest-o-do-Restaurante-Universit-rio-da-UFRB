"""Aplicação Flask fina para demonstrar o banco do RU/UFRB."""

import os
import re
import secrets
from pathlib import Path

import mysql.connector
from dotenv import load_dotenv
from flask import Flask, abort, flash, redirect, render_template, request, session, url_for

from .db import conectar


ROOT_DIR = Path(__file__).resolve().parents[1]
load_dotenv(ROOT_DIR / ".env")

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY") or secrets.token_urlsafe(32)

CONSULTAS = {
    "1": ("Utilização por categoria", "CONSULTAS_do_MiniMundo.sql", 0),
    "2": ("Uso financeiro diversificado", "CONSULTAS_do_MiniMundo.sql", 1),
    "3": ("Horários com demanda acima da média", "sql/T-03_consultas_03_04.sql", 0),
    "4": ("Usuários com frequência e sem ocorrências", "sql/T-03_consultas_03_04.sql", 1),
    "5": ("Pix e saldos por categoria", "sql/T-04_consultas_05_06.sql", 0),
    "6": ("Atividade dos funcionários", "sql/T-04_consultas_05_06.sql", 1),
    "7": ("Refeições em todos os meses disponíveis", "sql/T-05_consultas_07_08.sql", 0),
    "8": ("Atendimento de todas as categorias", "sql/T-05_consultas_07_08.sql", 1),
    "9": ("Consistência financeira por usuário", "sql/T-06_consultas_09_10.sql", 0),
    "10": ("Usuários que atendem aos cinco critérios", "sql/T-06_consultas_09_10.sql", 1),
}


def carregar_sql_consulta(nome_arquivo, indice):
    """Carrega uma consulta numerada do repositório, sem executar USE."""
    caminho = ROOT_DIR / nome_arquivo
    conteudo = caminho.read_text(encoding="utf-8-sig")
    conteudo = re.sub(r"(?im)^\s*USE\s+`?ru_ufrb`?\s*;\s*", "", conteudo)
    conteudo = re.sub(r"(?m)^\s*--.*?$", "", conteudo)
    consultas = [trecho.strip() for trecho in conteudo.split(";") if re.search(r"\b(SELECT|WITH)\b", trecho, re.I)]
    return consultas[indice]


def carregar_opcoes():
    """Lê as opções disponíveis para o seletor de contexto da demonstração."""
    conexao = conectar()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(
            "SELECT u.id_usuario, u.nome FROM vw_usuarios_ativos AS u "
            "JOIN vw_carteira_resumo AS c ON c.id_usuario = u.id_usuario "
            "ORDER BY u.nome"
        )
        usuarios = cursor.fetchall()
        cursor.execute(
            "SELECT id_funcionario, nome FROM vw_funcionarios_ativos ORDER BY nome"
        )
        funcionarios = cursor.fetchall()
        cursor.close()
        return usuarios, funcionarios
    finally:
        conexao.close()


@app.route("/", methods=["GET", "POST"])
def inicio():
    erro = None
    if request.method == "POST":
        session["id_usuario"] = request.form.get("id_usuario", "")
        session["id_funcionario"] = request.form.get("id_funcionario", "")

    try:
        usuarios, funcionarios = carregar_opcoes()
    except mysql.connector.Error as exc:
        usuarios, funcionarios = [], []
        erro = f"Não foi possível carregar os usuários e funcionários: {exc}"

    return render_template(
        "inicio.html",
        usuarios=usuarios,
        funcionarios=funcionarios,
        erro=erro,
        id_usuario=session.get("id_usuario", ""),
        id_funcionario=session.get("id_funcionario", ""),
    )


@app.get("/carteira")
def carteira():
    id_usuario = session.get("id_usuario")
    if not id_usuario:
        return render_template("carteira.html", erro="Selecione um usuário na página inicial.", carteira=None, movimentos=[])

    conexao = conectar()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(
            "SELECT id_carteira, id_usuario, usuario, saldo, data_criacao "
            "FROM vw_carteira_resumo WHERE id_usuario = %s",
            (id_usuario,),
        )
        resumo = cursor.fetchone()
        if resumo is None:
            cursor.close()
            return render_template(
                "carteira.html",
                erro="O usuário selecionado não possui carteira. Volte ao início e escolha um usuário com carteira.",
                carteira=None,
                movimentos=[],
            )
        cursor.execute(
            "SELECT data_hora, tipo, valor, variacao_saldo, descricao "
            "FROM vw_extrato_carteira WHERE id_carteira = %s "
            "ORDER BY data_hora DESC, id_movimentacao DESC",
            (resumo["id_carteira"],),
        )
        movimentos = cursor.fetchall()
        cursor.close()
        return render_template("carteira.html", erro=None, carteira=resumo, movimentos=movimentos)
    except mysql.connector.Error as exc:
        return render_template("carteira.html", erro=f"Não foi possível consultar a carteira: {exc}", carteira=None, movimentos=[])
    finally:
        conexao.close()


@app.route("/pix", methods=["GET", "POST"])
def pix():
    id_usuario = session.get("id_usuario")
    id_funcionario = session.get("id_funcionario")
    if not id_usuario:
        return render_template("pix.html", erro="Selecione um usuário na página inicial.", pagamentos=[])

    conexao = conectar()
    try:
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(
            "SELECT id_carteira FROM vw_carteira_resumo WHERE id_usuario = %s",
            (id_usuario,),
        )
        carteira_usuario = cursor.fetchone()
        if carteira_usuario is None:
            cursor.close()
            return render_template(
                "pix.html",
                erro="O usuário selecionado não possui carteira. Volte ao início e escolha um usuário com carteira.",
                pagamentos=[],
            )

        if request.method == "POST":
            acao = request.form.get("acao")
            if acao == "registrar":
                cursor.execute(
                    "CALL sp_registrar_pix(%s, %s, %s, %s)",
                    (carteira_usuario["id_carteira"], request.form.get("transacao", ""),
                     request.form.get("valor", ""), request.form.get("comprovante", "")),
                )
                while cursor.nextset():
                    pass
                flash("Pix registrado para conferência.", "success")
            elif acao == "conferir":
                if not id_funcionario:
                    raise ValueError("Selecione um funcionário na página inicial para conferir pagamentos.")
                cursor.execute(
                    "CALL sp_conferir_pix(%s, %s, %s, %s)",
                    (request.form.get("id_pagamento"), id_funcionario,
                     request.form.get("decisao"), request.form.get("justificativa", "")),
                )
                while cursor.nextset():
                    pass
                flash("Conferência registrada.", "success")
            return redirect(url_for("pix"))

        cursor.execute(
            "SELECT id_pagamento, id_transacao_pix, valor, data_pagamento, comprovante, status "
            "FROM vw_pagamentos_pix_pendentes WHERE id_usuario = %s "
            "ORDER BY data_pagamento DESC",
            (id_usuario,),
        )
        pagamentos = cursor.fetchall()
        cursor.close()
        return render_template("pix.html", erro=None, pagamentos=pagamentos)
    except (mysql.connector.Error, ValueError) as exc:
        return render_template("pix.html", erro=str(exc), pagamentos=[])
    finally:
        conexao.close()


@app.route("/agendamento", methods=["GET", "POST"])
def agendamento():
    id_usuario = session.get("id_usuario")
    if not id_usuario:
        return render_template("agendamento.html", erro="Selecione um usuário na página inicial.", horarios=[])

    conexao = conectar()
    try:
        cursor = conexao.cursor(dictionary=True)
        if request.method == "POST":
            cursor.execute(
                "CALL sp_agendar_refeicao(%s, %s, %s)",
                (id_usuario, request.form.get("id_horario"), request.form.get("codigo_qr", "")),
            )
            while cursor.nextset():
                pass
            flash("Refeição agendada com sucesso.", "success")
            return redirect(url_for("agendamento"))

        cursor.execute(
            "SELECT id_horario, data, inicio, termino, tipo_refeicao, valor_refeicao, "
            "capacidade_maxima, reservas_ativas, vagas_disponiveis "
            "FROM vw_vagas_horarios "
            "WHERE data >= CURRENT_DATE AND status_horario = 'ABERTO' "
            "AND vagas_disponiveis > 0 ORDER BY data, inicio"
        )
        horarios = cursor.fetchall()
        cursor.close()
        return render_template("agendamento.html", erro=None, horarios=horarios)
    except mysql.connector.Error as exc:
        return render_template("agendamento.html", erro=str(exc), horarios=[])
    finally:
        conexao.close()


@app.route("/consultas", methods=["GET", "POST"])
def consultas():
    selecionada = request.values.get("consulta", "1")
    opcao = CONSULTAS.get(selecionada)
    resultado, colunas, erro = [], [], None
    if opcao is None:
        erro = "Consulta inválida. Escolha uma das dez consultas disponíveis."
        selecionada = "1"
        titulo = None
    else:
        titulo = opcao[0]
    if request.method == "POST" and erro is None:
        conexao = conectar()
        try:
            cursor = conexao.cursor(dictionary=True)
            sql = carregar_sql_consulta(*CONSULTAS[selecionada][1:])
            cursor.execute(sql)
            resultado = cursor.fetchall()
            colunas = [descricao[0] for descricao in cursor.description]
            cursor.close()
        except (mysql.connector.Error, OSError, IndexError) as exc:
            erro = str(exc)
        finally:
            conexao.close()
    return render_template(
        "consultas.html", opcoes=CONSULTAS, selecionada=selecionada,
        titulo=titulo, resultado=resultado, colunas=colunas, erro=erro,
    )


if __name__ == "__main__":
    app.run(debug=os.getenv("FLASK_DEBUG") == "1")

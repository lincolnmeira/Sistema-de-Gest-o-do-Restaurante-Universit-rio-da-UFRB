"""Conexão compartilhada com o MySQL usando as variáveis do .env."""

import os

import mysql.connector


def conectar():
    """Abre uma conexão nova; quem chamar deve fechá-la ao terminar."""
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "3306")),
        database=os.getenv("DB_NAME", "ru_ufrb"),
        user=os.getenv("DB_USER", "root"),
        password=os.getenv("DB_PASSWORD", ""),
    )

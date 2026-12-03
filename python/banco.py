"""Parte comum aos CRUDs do grupo: bibliotecas e conexão com o banco.
O SQL, as funções de escrita/consulta, o tratamento de erros e a tela ficam em cada notebook."""
import os
from dotenv import load_dotenv, find_dotenv

import pandas as pd
import psycopg2 as pg
import panel as pn
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from sqlalchemy.exc import DBAPIError

# procura o .env a partir da pasta onde o comando foi executado, subindo pelas pastas-pai
load_dotenv(find_dotenv(usecwd=True))

DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME")
DB_USER = os.getenv("DB_USER")
DB_PASS = os.getenv("DB_PASS") or None


def conectar():
    """Abre uma conexão psycopg2 (usada nas escritas)."""
    return pg.connect(host=DB_HOST, port=DB_PORT, dbname=DB_NAME, user=DB_USER, password=DB_PASS)


engine = create_engine(URL.create(
    "postgresql+psycopg2",
    username=DB_USER, password=DB_PASS, host=DB_HOST, port=int(DB_PORT or 5432), database=DB_NAME,
))

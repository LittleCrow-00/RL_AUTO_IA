#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Persistência de dados em arquivo JSON."""

import json
import os
import csv
from typing import Optional

from models import EstadoSistema


DATA_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
DB_FILE = os.path.join(DATA_DIR, "sistema.json")


def garantir_diretorio():
    os.makedirs(DATA_DIR, exist_ok=True)


def salvar_estado(estado: EstadoSistema) -> str:
    """Salva o estado completo no arquivo JSON. Retorna o caminho."""
    garantir_diretorio()
    with open(DB_FILE, "w", encoding="utf-8") as f:
        json.dump(estado.to_dict(), f, ensure_ascii=False, indent=2)
    return DB_FILE


def carregar_estado() -> Optional[EstadoSistema]:
    """Carrega o estado salvo. Retorna None se não existir arquivo."""
    if not os.path.exists(DB_FILE):
        return None
    with open(DB_FILE, "r", encoding="utf-8") as f:
        dados = json.load(f)
    return EstadoSistema.from_dict(dados)


def exportar_csv(estado: EstadoSistema, caminho: str) -> str:
    """Exporta todas as transações para CSV."""
    with open(caminho, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([
            "id", "tipo", "valor", "categoria", "descricao", "data", "usuario_id"
        ])
        for t in estado.transacoes:
            writer.writerow([
                t.id, t.tipo, t.valor, t.categoria,
                t.descricao, t.data, t.usuario_id
            ])
    return caminho


def existe_banco() -> bool:
    return os.path.exists(DB_FILE)

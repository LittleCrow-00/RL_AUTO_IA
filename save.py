#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Sistema de salvar e carregar partidas em JSON."""

import json
import os
from typing import Optional

from entities import Jogador
from world import Mundo


SAVE_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "saves")
SAVE_FILE = os.path.join(SAVE_DIR, "savegame.json")


def garantir_diretorio():
    os.makedirs(SAVE_DIR, exist_ok=True)


def salvar(jogador: Jogador, mundo: Mundo, slot: str = "savegame"):
    """Salva o estado atual do jogo em um arquivo JSON."""
    garantir_diretorio()
    caminho = os.path.join(SAVE_DIR, f"{slot}.json")

    dados = {
        "jogador": jogador.to_dict(),
        "mundo": mundo.to_dict(),
    }

    with open(caminho, "w", encoding="utf-8") as f:
        json.dump(dados, f, ensure_ascii=False, indent=2)

    return caminho


def carregar(slot: str = "savegame") -> Optional[dict]:
    """Carrega uma partida salva. Retorna None se não existir."""
    caminho = os.path.join(SAVE_DIR, f"{slot}.json")
    if not os.path.exists(caminho):
        return None

    with open(caminho, "r", encoding="utf-8") as f:
        return json.load(f)


def listar_saves() -> list:
    """Lista todos os saves disponíveis."""
    garantir_diretorio()
    saves = []
    for arquivo in os.listdir(SAVE_DIR):
        if arquivo.endswith(".json"):
            nome = arquivo[:-5]
            caminho = os.path.join(SAVE_DIR, arquivo)
            try:
                with open(caminho, "r", encoding="utf-8") as f:
                    dados = json.load(f)
                j = dados.get("jogador", {})
                saves.append({
                    "slot": nome,
                    "nome": j.get("nome", "Desconhecido"),
                    "nivel": j.get("nivel", 1),
                    "profundidade": j.get("profundidade_atual", 1),
                })
            except Exception:
                saves.append({
                    "slot": nome,
                    "nome": "Corrompido",
                    "nivel": 0,
                    "profundidade": 0,
                })
    return saves


def deletar_save(slot: str):
    caminho = os.path.join(SAVE_DIR, f"{slot}.json")
    if os.path.exists(caminho):
        os.remove(caminho)

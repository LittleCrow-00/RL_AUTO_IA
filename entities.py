#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Entidades do jogo: jogador, inimigos instanciados, itens no mundo."""

import random
from dataclasses import dataclass, field
from typing import Optional, List, Dict

from data import ITENS, INIMIGOS


@dataclass
class ItemMundo:
    """Um item físico que está no chão de uma sala."""
    item_id: str
    quantidade: int = 1

    @property
    def definicao(self):
        return ITENS[self.item_id]

    @property
    def nome(self):
        return self.definicao.nome

    @property
    def descricao(self):
        return self.definicao.descricao


@dataclass
class InimigoInstancia:
    """Um inimigo vivo em uma sala."""
    definicao_id: str
    vida_atual: int
    esta_vivo: bool = True

    @property
    def definicao(self):
        return INIMIGOS[self.definicao_id]

    @property
    def nome(self):
        return self.definicao.nome

    @property
    def ataque(self):
        return self.definicao.ataque

    @property
    def defesa(self):
        return self.definicao.defesa

    @property
    def xp(self):
        return self.definicao.xp

    @property
    def ouro(self):
        return self.definicao.ouro

    @property
    def esta_vivo_prop(self):
        return self.esta_vivo and self.vida_atual > 0

    def receber_dano(self, dano: int) -> int:
        dano_real = max(1, dano - self.defesa)
        self.vida_atual = max(0, self.vida_atual - dano_real)
        if self.vida_atual <= 0:
            self.esta_vivo = False
        return dano_real

    def esta_vivo(self_prop):  # tipo: ignore
        return self_prop.esta_vivo_prop


class Jogador:
    """O personagem controlado pelo usuário."""

    def __init__(self, nome: str = "Aventureiro"):
        self.nome = nome
        self.nivel = 1
        self.xp = 0
        self.xp_para_proximo = 50
        self.vida_max = 100
        self.vida_atual = 100
        self.ataque_base = 5
        self.defesa_base = 2
        self.ouro = 0
        self.profundidade_atual = 1
        self.pisos_limpos: List[int] = []
        self.andares_descidos = 0

        # Equipamento
        self.arma_equipada: Optional[str] = None  # item_id
        self.armadura_equipada: Optional[str] = None  # item_id

        # Inventário (item_id -> quantidade)
        self.inventario: Dict[str, int] = {}

        # Log de mensagens
        self.mensagens: List[str] = []

        # Histórico de salas visitadas (para o mapa)
        self.salas_visitadas: set = set()

    # --------------------------------------------------------------------- #
    # Estatísticas derivadas
    # --------------------------------------------------------------------- #
    @property
    def ataque_total(self) -> int:
        bonus = 0
        if self.arma_equipada and self.arma_equipada in ITENS:
            bonus += ITENS[self.arma_equipada].bonus_ataque
        return self.ataque_base + bonus

    @property
    def defesa_total(self) -> int:
        bonus = 0
        if self.armadura_equipada and self.armadura_equipada in ITENS:
            bonus += ITENS[self.armadura_equipada].bonus_defesa
        return self.defesa_base + bonus

    @property
    def esta_vivo(self) -> bool:
        return self.vida_atual > 0

    @property
    def vida_porcentagem(self) -> float:
        if self.vida_max == 0:
            return 0.0
        return (self.vida_atual / self.vida_max) * 100

    # --------------------------------------------------------------------- #
    # Inventário
    # --------------------------------------------------------------------- #
    def adicionar_item(self, item_id: str, quantidade: int = 1) -> str:
        if item_id not in ITENS:
            return f"Item desconhecido: {item_id}"
        self.inventario[item_id] = self.inventario.get(item_id, 0) + quantidade
        nome = ITENS[item_id].nome
        if quantidade > 1:
            return f"Você pegou {quantidade}x {nome}."
        return f"Você pegou {nome}."

    def remover_item(self, item_id: str, quantidade: int = 1) -> bool:
        if item_id not in self.inventario:
            return False
        self.inventario[item_id] -= quantidade
        if self.inventario[item_id] <= 0:
            del self.inventario[item_id]
        return True

    def tem_item(self, item_id: str) -> bool:
        return self.inventario.get(item_id, 0) > 0

    def usar_item(self, item_id: str) -> str:
        if item_id not in self.inventario or self.inventario[item_id] <= 0:
            return "Você não possui este item."

        item = ITENS[item_id]

        if item.tipo == "cura" and item.consumavel:
            cura = item.efeito_cura
            antiga = self.vida_atual
            self.vida_atual = min(self.vida_max, self.vida_atual + cura)
            realmente_curado = self.vida_atual - antiga
            self.remover_item(item_id, 1)
            return f"Você usou {item.nome} e restaurou {realmente_curado} de vida."

        if item.tipo == "feitiço" and item.consumavel:
            self.remover_item(item_id, 1)
            return f"Você lançou {item.nome}! (efeito de batalha aplicado no próximo ataque)"

        if item.tipo == "misc" and not item.consumavel:
            # Itens passivos como anel de vida
            if item.bonus_vida_max > 0:
                self.vida_max += item.bonus_vida_max
                self.vida_atual += item.bonus_vida_max
                self.remover_item(item_id, 1)
                return f"{item.nome}! Sua vida máxima aumentou em {item.bonus_vida_max}."
            return f"{item.nome} não pode ser usado diretamente."

        if item.tipo in ("arma", "armadura") and not item.consumavel:
            return f"Use 'equipar {item.nome}' para equipar este item."

        return f"Você não pode usar {item.nome} agora."

    def equipar(self, item_id: str) -> str:
        if item_id not in self.inventario or self.inventario[item_id] <= 0:
            return "Você não possui este item."

        item = ITENS[item_id]

        if item.tipo == "arma":
            antiga = self.arma_equipada
            self.arma_equipada = item_id
            msg = f"Você equipou {item.nome}."
            if antiga:
                msg += f" (trocou {ITENS[antiga].nome})"
            return msg

        if item.tipo == "armadura":
            antiga = self.armadura_equipada
            self.armadura_equipada = item_id
            msg = f"Você equipou {item.nome}."
            if antiga:
                msg += f" (trocou {ITENS[antiga].nome})"
            return msg

        return f"{item.nome} não pode ser equipado."

    def ganhar_xp(self, quantidade: int) -> List[str]:
        mensagens = []
        self.xp += quantidade
        mensagens.append(f"Você ganhou {quantidade} de XP.")

        while self.xp >= self.xp_para_proximo:
            self.subir_nivel()
            mensagens.append(
                f"╔═════════════════════════════════════════╗\n"
                f"║  NÍVEL AUMENTADO! Você agora é nível {self.nivel}!   ║\n"
                f"╚═════════════════════════════════════════╝"
            )
            mensagens.append(
                f"Vida máxima aumentada em 10. Ataque +1. Defesa +1.\n"
                f"Vida completamente restaurada."
            )
        return mensagens

    def subir_nivel(self):
        self.nivel += 1
        self.xp -= self.xp_para_proximo
        self.xp_para_proximo = int(self.xp_para_proximo * 1.5)
        self.vida_max += 10
        self.ataque_base += 1
        self.defesa_base += 1
        self.vida_atual = self.vida_max

    def receber_dano(self, dano: int) -> int:
        dano_real = max(1, dano - self.defesa_total)
        self.vida_atual = max(0, self.vida_atual - dano_real)
        return dano_real

    def curar(self, quantidade: int):
        antiga = self.vida_atual
        self.vida_atual = min(self.vida_max, self.vida_atual + quantidade)
        return self.vida_atual - antiga

    def adicionar_ouro(self, quantidade: int):
        self.ouro += quantidade

    def adicionar_mensagem(self, texto: str):
        self.mensagens.append(texto)
        if len(self.mensagens) > 15:
            self.mensagens.pop(0)

    def limpar_mensagens(self):
        self.mensagens.clear()

    def to_dict(self) -> dict:
        return {
            "nome": self.nome,
            "nivel": self.nivel,
            "xp": self.xp,
            "xp_para_proximo": self.xp_para_proximo,
            "vida_max": self.vida_max,
            "vida_atual": self.vida_atual,
            "ataque_base": self.ataque_base,
            "defesa_base": self.defesa_base,
            "ouro": self.ouro,
            "profundidade_atual": self.profundidade_atual,
            "pisos_limpos": self.pisos_limpos,
            "andares_descidos": self.andares_descidos,
            "arma_equipada": self.arma_equipada,
            "armadura_equipada": self.armadura_equipada,
            "inventario": self.inventario,
            "salas_visitadas": list(self.salas_visitadas),
        }

    @classmethod
    def from_dict(cls, dados: dict) -> "Jogador":
        p = cls(nome=dados.get("nome", "Aventureiro"))
        p.nivel = dados.get("nivel", 1)
        p.xp = dados.get("xp", 0)
        p.xp_para_proximo = dados.get("xp_para_proximo", 50)
        p.vida_max = dados.get("vida_max", 100)
        p.vida_atual = dados.get("vida_atual", 100)
        p.ataque_base = dados.get("ataque_base", 5)
        p.defesa_base = dados.get("defesa_base", 2)
        p.ouro = dados.get("ouro", 0)
        p.profundidade_atual = dados.get("profundidade_atual", 1)
        p.pisos_limpos = dados.get("pisos_limpos", [])
        p.andares_descidos = dados.get("andares_descidos", 0)
        p.arma_equipada = dados.get("arma_equipada")
        p.armadura_equipada = dados.get("armadura_equipada")
        p.inventario = dados.get("inventario", {})
        p.salas_visitadas = set(dados.get("salas_visitadas", []))
        return p

    def get_status_texto(self) -> str:
        vida_barra = self._barra_vida()
        return (
            f"\n╔════════════════════════════════════════════════════════════╗\n"
            f"║  {self.nome:<30} Nível {self.nivel:<5}║\n"
            f"║  Vida: {vida_barra}  ║\n"
            f"║  XP: {self.xp}/{self.xp_para_proximo}   Ouro: {self.ouro:>6}   ║\n"
            f"║  Andar: {self.profundidade_atual}/10                    ║\n"
            f"║  Ataque: {self.ataque_total:<3}  Defesa: {self.defesa_total:<3}              ║\n"
            f"║  Arma: {self.arma_equipada or 'Nenhuma':<24}║\n"
            f"║  Armadura: {self.armadura_equipada or 'Nenhuma':<22}║\n"
            f"╚════════════════════════════════════════════════════════════╝"
        )

    def _barra_vida(self) -> str:
        tamanho = 20
        cheios = int((self.vida_atual / self.vida_max) * tamanho) if self.vida_max > 0 else 0
        return "█" * cheios + "░" * (tamanho - cheios) + f" {self.vida_atual}/{self.vida_max}"

    def get_inventario_texto(self) -> str:
        if not self.inventario:
            return "\nSeu inventário está vazio.\n"
        linhas = ["\n═══ INVENTÁRIO ═══\n"]
        for item_id, qtd in self.inventario.items():
            item = ITENS[item_id]
            linha = f"  {item.nome}"
            if qtd > 1:
                linha += f" x{qtd}"
            linha += f"  [{item.tipo}]"
            linhas.append(linha)
        linhas.append(f"\nOuro: {self.ouro}\n")
        linhas.append("════════════════════\n")
        return "\n".join(linhas)

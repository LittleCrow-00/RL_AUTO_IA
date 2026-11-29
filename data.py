#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Definições de dados do jogo: inimigos, itens, armas, feitiços, salas."""

from dataclasses import dataclass, field
from typing import List, Optional, Dict, Any


@dataclass
class Item:
    """Item que pode ser carregado no inventário."""
    id: str
    nome: str
    descricao: str
    tipo: str  # 'cura', 'arma', 'armadura', 'feitiço', 'chave', 'misc'
    valor: int = 0
    consumavel: bool = False
    efeito_cura: int = 0
    bonus_ataque: int = 0
    bonus_defesa: int = 0
    bonus_vida_max: int = 0
    drop_chance: float = 0.0


@dataclass
class Inimigo:
    """Definição de um tipo de inimigo."""
    id: str
    nome: str
    descricao: str
    vida: int
    ataque: int
    defesa: int
    xp: int
    ouro: int
    drop_table: List[str] = field(default_factory=list)
    profundidade_min: int = 1
    profundidade_max: int = 99
    frequencia: float = 1.0


@dataclass
class DefinicaoSala:
    """Tipo de sala especial que pode gerar na masmorra."""
    id: str
    nome: str
    descricao: str
    profundidade_min: int = 1
    chance: float = 0.0


# =============================================================================
# ITENS
# =============================================================================

ITENS: dict = {
    "poçao_cura_pequena": Item(
        id="poçao_cura_pequena",
        nome="Poção de Cura Pequena",
        descricao="Restaura 30 pontos de vida.",
        tipo="cura",
        valor=25,
        consumavel=True,
        efeito_cura=30,
        drop_chance=0.35,
    ),
    "poçao_cura_grande": Item(
        id="poçao_cura_grande",
        nome="Poção de Cura Grande",
        descricao="Restaura 80 pontos de vida.",
        tipo="cura",
        valor=60,
        consumavel=True,
        efeito_cura=80,
        drop_chance=0.15,
    ),
    "espada_ferro": Item(
        id="espada_ferro",
        nome="Espada de Ferro",
        descricao="Uma lâmina simples, mas confiável. +3 ataque.",
        tipo="arma",
        valor=50,
        bonus_ataque=3,
        drop_chance=0.20,
    ),
    "espada_aço": Item(
        id="espada_aço",
        nome="Espada de Aço",
        descricao="Lâmina afiada e durável. +6 ataque.",
        tipo="arma",
        valor=120,
        bonus_ataque=6,
        drop_chance=0.10,
    ),
    "espada_lâmina_sombria": Item(
        id="espada_lâmina_sombria",
        nome="Lâmina Sombria",
        descricao="Emana uma névoa escura. +10 ataque. Maldita?",
        tipo="arma",
        valor=300,
        bonus_ataque=10,
        drop_chance=0.02,
    ),
    "couro_reforçado": Item(
        id="couro_reforçado",
        nome="Armadura de Couro Reforçado",
        descricao="Protege contra golpes leves. +2 defesa.",
        tipo="armadura",
        valor=40,
        bonus_defesa=2,
        drop_chance=0.20,
    ),
    "malha_ferro": Item(
        id="malha_ferro",
        nome="Malha de Ferro",
        descricao="Anéis entrelaçados. +4 defesa.",
        tipo="armadura",
        valor=100,
        bonus_defesa=4,
        drop_chance=0.10,
    ),
    "placa_abissal": Item(
        id="placa_abissal",
        nome="Placa Abissal",
        descricao="Forjada nas profundezas. +8 defesa.",
        tipo="armadura",
        valor=250,
        bonus_defesa=8,
        drop_chance=0.02,
    ),
    "chave_abismo": Item(
        id="chave_abismo",
        nome="Chave do Abismo",
        descricao="Abre portas trancadas nos níveis mais profundos.",
        tipo="chave",
        valor=0,
        drop_chance=0.05,
    ),
    "pergaminho_fogo": Item(
        id="pergaminho_fogo",
        nome="Pergaminho de Bola de Fogo",
        descricao="Causa 25 de dano a um inimigo à distância.",
        tipo="feitiço",
        valor=45,
        consumavel=True,
        drop_chance=0.08,
    ),
    "anel_vida": Item(
        id="anel_vida",
        nome="Anel de Vitalidade",
        descricao="Aumenta sua vida máxima em 25.",
        tipo="misc",
        valor=200,
        bonus_vida_max=25,
        drop_chance=0.03,
    ),
}


# =============================================================================
# INIMIGOS
# =============================================================================

INIMIGOS: dict = {
    "esqueleto": Inimigo(
        id="esqueleto",
        nome="Esqueleto",
        descricao="Ossos animados por magia negra.",
        vida=35,
        ataque=6,
        defesa=2,
        xp=20,
        ouro=5,
        drop_table=["poçao_cura_pequena", "espada_ferro"],
        profundidade_min=1,
        profundidade_max=6,
        frequencia=1.5,
    ),
    "goblin": Inimigo(
        id="goblin",
        nome="Goblin",
        descricao="Pequeno, verde e muito irritado.",
        vida=30,
        ataque=5,
        defesa=1,
        xp=18,
        ouro=8,
        drop_table=["poçao_cura_pequena"],
        profundidade_min=1,
        profundidade_max=5,
        frequencia=1.4,
    ),
    "zumbi": Inimigo(
        id="zumbi",
        nome="Zumbi",
        descricao="Morto-vivo lento, mas resistente.",
        vida=55,
        ataque=7,
        defesa=3,
        xp=30,
        ouro=6,
        drop_table=["couro_reforçado", "poçao_cura_pequena"],
        profundidade_min=2,
        profundidade_max=7,
        frequencia=1.2,
    ),
    "aranha_gigante": Inimigo(
        id="aranha_gigante",
        nome="Aranha Gigante",
        descricao="Suas patas fazem barulho no chão de pedra.",
        vida=40,
        ataque=8,
        defesa=2,
        xp=35,
        ouro=10,
        drop_table=["poçao_cura_pequena"],
        profundidade_min=3,
        profundidade_max=8,
        frequencia=1.0,
    ),
    "orco": Inimigo(
        id="orco",
        nome="Orco",
        descricao="Guerreiro brutamontes com uma clava enorme.",
        vida=70,
        ataque=11,
        defesa=5,
        xp=55,
        ouro=20,
        drop_table=["espada_aço", "malha_ferro"],
        profundidade_min=4,
        profundidade_max=9,
        frequencia=0.9,
    ),
    "espectro": Inimigo(
        id="espectro",
        nome="Espectro",
        descricao="Uma sombra que flutua no ar, frio e mortal.",
        vida=50,
        ataque=13,
        defesa=1,
        xp=60,
        ouro=15,
        drop_table=["poçao_cura_grande", "pergaminho_fogo"],
        profundidade_min=5,
        profundidade_max=10,
        frequencia=0.8,
    ),
    "dragão_crioulo": Inimigo(
        id="dragão_crioulo",
        nome="Dragão Anão",
        descricao="Pequeno, mas sopra fogo verdadeiro.",
        vida=90,
        ataque=14,
        defesa=6,
        xp=90,
        ouro=40,
        drop_table=["espada_lâmina_sombria", "placa_abissal"],
        profundidade_min=7,
        profundidade_max=10,
        frequencia=0.5,
    ),
    "guardião_abismo": Inimigo(
        id="guardião_abismo",
        nome="Guardião do Abismo",
        descricao="O sentinela eterno do último andar.",
        vida=200,
        ataque=20,
        defesa=10,
        xp=500,
        ouro=200,
        drop_table=["placa_abissal", "anel_vida"],
        profundidade_min=10,
        profundidade_max=10,
        frequencia=1.0,
    ),
}


# =============================================================================
# SALAS ESPECIAIS
# =============================================================================

SALAS_ESPECIAIS: dict = {
    "câmara_tesouro": DefinicaoSala(
        id="câmara_tesouro",
        nome="Câmara do Tesouro",
        descricao="Uma sala cheia de baús e brilho.",
        profundidade_min=3,
        chance=0.08,
    ),
    "altar_sombrio": DefinicaoSala(
        id="altar_sombrio",
        nome="Altar Sombrio",
        descricao="Um altar estranho pulsa com energia negra.",
        profundidade_min=5,
        chance=0.05,
    ),
    "biblioteca_ruinosa": DefinicaoSala(
        id="biblioteca_ruinosa",
        nome="Biblioteca Ruinosa",
        descricao="Pergaminhos espalhados pelo chão.",
        profundidade_min=4,
        chance=0.06,
    ),
    "prisão_abandonada": DefinicaoSala(
        id="prisão_abandonada",
        nome="Cela Abandonada",
        descricao="Gratas de ferro e cheiro de desespero.",
        profundidade_min=2,
        chance=0.07,
    ),
}


# =============================================================================
# MENSAGENS INICIAIS
# =============================================================================

MENSAGEM_BOAS_VINDAS = """
╔══════════════════════════════════════════════════════════════════════════╗
║                                                                          ║
║                    ABYSSAL CRAWLER                                       ║
║              Um dungeon crawler de texto para terminal                   ║
║                                                                          ║
╚══════════════════════════════════════════════════════════════════════════╝

Você acorda em uma cela úmida. O cheiro de mofo e ferro velho enche o ar.
À sua frente, uma porta de madeira está entreaberta. O silêncio é
interrompido apenas por gemidos distantes e o gotejar de água.

Seu objetivo: descer os 10 andares da Masmorra do Abismo, derrotar o
Guardião do Abismo e escapar com vida.

Comandos:
  mover <norte|sul|leste|oeste>  - Mova-se pelo dungeon
  atacar                          - Ataca o inimigo na sala atual
  pegar <item>                    - Pega um item do chão
  usar <item>                     - Usa um item do inventário
  equipar <item>                  - Equipa uma arma ou armadura
  inventario                      - Mostra seus itens equipados e mochila
  status                          - Mostra sua ficha de personagem
  mapa                            - Mostra o mapa da área explorada
  salvar                          - Salva a partida
  carregar                        - Carrega uma partida salva
  ajuda                           - Mostra esta mensagem
  sair                            - Sai do jogo

Boa sorte, aventureiro. O Abismo está observando.
"""

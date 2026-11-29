#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Geração procedural de mapas da masmorra."""

import random
from dataclasses import dataclass, field
from typing import List, Tuple, Optional, Set, Dict

from data import ITENS, INIMIGOS, SALAS_ESPECIAIS
from entities import ItemMundo, InimigoInstancia


@dataclass
class Sala:
    x: int
    y: int
    largura: int
    altura: int

    @property
    def centro_x(self) -> int:
        return self.x + self.largura // 2

    @property
    def centro_y(self) -> int:
        return self.y + self.altura // 2

    def intersecciona(self, outra: "Sala") -> bool:
        return (
            self.x < outra.x + outra.largura
            and self.x + self.largura > outra.x
            and self.y < outra.y + outra.altura
            and self.y + self.altura > outra.y
        )

    def contem(self, x: int, y: int) -> bool:
        return self.x <= x < self.x + self.largura and self.y <= y < self.y + self.altura


@dataclass
class Celula:
    """Uma célula do mapa do dungeon."""
    bloqueada: bool = True  # parede por padrão
    explorada: bool = False
    visivel: bool = False
    sala_id: Optional[int] = None
    tipo: str = "parede"  # 'parede', 'chao', 'porta', 'escada_baixo', 'escada_cima'
    itens: List[ItemMundo] = field(default_factory=list)
    inimigo: Optional[InimigoInstancia] = None
    sala_especial: Optional[str] = None  # id da sala especial


class Mundo:
    """Gera e gerencia o mapa de um andar da masmorra."""

    def __init__(self, largura: int = 60, altura: int = 30, profundidade: int = 1):
        self.largura = largura
        self.altura = altura
        self.profundidade = profundidade
        self.grid: List[List[Celula]] = []
        self.salas: List[Sala] = []
        self.posicao_inicial: Tuple[int, int] = (0, 0)
        self.posicao_escada: Tuple[int, int] = (0, 0)
        self.portas_trancadas: List[Tuple[int, int]] = []
        self._gerar()

    # --------------------------------------------------------------------- #
    # Geração
    # --------------------------------------------------------------------- #
    def _gerar(self):
        # Cria grade cheia de paredes
        self.grid = [[Celula() for _ in range(self.largura)] for _ in range(self.altura)]

        tentativas_maximas = 1000
        salas_tentadas = 0
        max_salas = 12

        while len(self.salas) < max_salas and salas_tentadas < tentativas_maximas:
            salas_tentadas += 1
            largura = random.randint(4, 10)
            altura = random.randint(4, 8)
            x = random.randint(1, self.largura - largura - 1)
            y = random.randint(1, self.altura - altura - 1)

            nova = Sala(x, y, largura, altura)

            # Verifica interseção com salas existentes (com margem de 1)
            colidiu = False
            for existente in self.salas:
                if (
                    nova.x < existente.x + existente.largura + 1
                    and nova.x + nova.largura > existente.x - 1
                    and nova.y < existente.y + existente.altura + 1
                    and nova.y + nova.altura > existente.y - 1
                ):
                    colidiu = True
                    break

            if colidiu:
                continue

            self._criar_sala(nova)

            if len(self.salas) > 1:
                anterior = self.salas[-2]
                self._criar_corredor(anterior.centro_x, anterior.centro_y,
                                     nova.centro_x, nova.centro_y)

            self.salas.append(nova)

        # Sala inicial = primeira sala
        self.posicao_inicial = self.salas[0].centro_x, self.salas[0].centro_y

        # Escada na última sala
        ultima = self.salas[-1]
        self.posicao_escada = ultima.centro_x, ultima.centro_y
        self.grid[self.posicao_escada[1]][self.posicao_escada[0]].tipo = "escada_baixo"

        # Decide sala especial (opcional)
        self._escolher_sala_especial()

        # Preenche salas com itens e inimigos
        self._popular_salas()

    def _criar_sala(self, sala: Sala):
        for y in range(sala.y, sala.y + sala.altura):
            for x in range(sala.x, sala.x + sala.largura):
                self.grid[y][x].bloqueada = False
                self.grid[y][x].tipo = "chao"
                self.grid[y][x].sala_id = len(self.salas)

    def _criar_corredor(self, x1: int, y1: int, x2: int, y2: int):
        # Corredor em L
        if random.random() < 0.5:
            self._criar_tunel_h(x1, x2, y1)
            self._criar_tunel_v(y1, y2, x2)
        else:
            self._criar_tunel_v(y1, y2, x1)
            self._criar_tunel_h(x1, x2, y2)

    def _criar_tunel_h(self, x1: int, x2: int, y: int):
        for x in range(min(x1, x2), max(x1, x2) + 1):
            if 0 <= y < self.altura and 0 <= x < self.largura:
                self.grid[y][x].bloqueada = False
                self.grid[y][x].tipo = "chao"

    def _criar_tunel_v(self, y1: int, y2: int, x: int):
        for y in range(min(y1, y2), max(y1, y2) + 1):
            if 0 <= y < self.altura and 0 <= x < self.largura:
                self.grid[y][x].bloqueada = False
                self.grid[y][x].tipo = "chao"

    def _escolher_sala_especial(self):
        # Sala especial aleatória com base na profundidade
        candidatas = []
        for sid, sala_def in SALAS_ESPECIAIS.items():
            if (
                sala_def.profundidade_min <= self.profundidade
                and random.random() < sala_def.chance
            ):
                candidatas.append(sid)

        if not candidatas:
            return

        escolhida = random.choice(candidatas)

        # Coloca em uma sala aleatória (não a primeira, nem a última)
        if len(self.salas) < 3:
            return
        sala_alvo = random.choice(self.salas[1:-1])
        cx, cy = sala_alvo.centro_x, sala_alvo.centro_y
        self.grid[cy][cx].sala_especial = escolhida

        # Se for câmara do tesouro, adiciona baú
        if escolhida == "câmara_tesouro":
            self.grid[cy][cx].itens.append(ItemMundo("poçao_cura_grande"))
            self.grid[cy][cx].itens.append(ItemMundo("ouro", quantidade=random.randint(30, 80)))
        elif escolhida == "altar_sombrio":
            self.grid[cy][cx].itens.append(ItemMundo("pergaminho_fogo"))
        elif escolhida == "biblioteca_ruinosa":
            self.grid[cy][cx].itens.append(ItemMundo("poçao_cura_pequena"))
            self.grid[cy][cx].itens.append(ItemMundo("poçao_cura_pequena"))

    def _popular_salas(self):
        rng_inimigos = [
            (iid, idef) for iid, idef in INIMIGOS.items()
            if idef.profundidade_min <= self.profundidade <= idef.profundidade_max
        ]
        if not rng_inimigos:
            rng_inimigos = [("esqueleto", INIMIGOS["esqueleto"])]

        for sala in self.salas:
            # Chance de inimigo na sala
            sala_area = sala.largura * sala.altura
            chance_inimigo = min(0.8, 0.25 + (self.profundidade * 0.05))
            if random.random() < chance_inimigo:
                # Escolhe inimigo ponderado por frequência
                pesos = [idef.frequencia for _, idef in rng_inimigos]
                escolhido = random.choices(rng_inimigos, weights=pesos, k=1)[0]
                iid, idef = escolhido
                inimigo = InimigoInstancia(
                    definicao_id=iid,
                    vida_atual=idef.vida + (self.profundidade - 1) * 5,
                )
                # Coloca em posição aleatória dentro da sala
                px = random.randint(sala.x + 1, sala.x + sala.largura - 2)
                py = random.randint(sala.y + 1, sala.y + sala.altura - 2)
                self.grid[py][px].inimigo = inimigo

            # Chance de item no chão
            if random.random() < 0.35:
                item_pool = [
                    iid for iid, it in ITENS.items()
                    if it.drop_chance > 0 and random.random() < it.drop_chance * 3
                ]
                if item_pool:
                    item_id = random.choice(item_pool)
                    qtd = random.randint(1, 2) if ITENS[item_id].consumavel else 1
                    px = random.randint(sala.x + 1, sala.x + sala.largura - 2)
                    py = random.randint(sala.y + 1, sala.y + sala.altura - 2)
                    self.grid[py][px].itens.append(ItemMundo(item_id, quantidade=qtd))

    # --------------------------------------------------------------------- #
    # Consultas
    # --------------------------------------------------------------------- #
    def esta_dentro(self, x: int, y: int) -> bool:
        return 0 <= x < self.largura and 0 <= y < self.altura

    def esta_bloqueada(self, x: int, y: int) -> bool:
        if not self.esta_dentro(x, y):
            return True
        return self.grid[y][x].bloqueada

    def marcar_explorada(self, x: int, y: int, raio: int = 3):
        for dy in range(-raio, raio + 1):
            for dx in range(-raio, raio + 1):
                nx, ny = x + dx, y + dy
                if self.esta_dentro(nx, ny):
                    self.grid[ny][nx].explorada = True
                    self.grid[ny][nx].visivel = (abs(dx) + abs(dy)) <= raio

    def get_celula(self, x: int, y: int) -> Optional[Celula]:
        if self.esta_dentro(x, y):
            return self.grid[y][x]
        return None

    def esta_na_escada(self, x: int, y: int) -> bool:
        return (x, y) == self.posicao_escada

    def to_dict(self) -> dict:
        return {
            "profundidade": self.profundidade,
            "posicao_jogador": self.posicao_inicial,
            "posicao_escada": self.posicao_escada,
        }

    @classmethod
    def from_dict(cls, dados: dict) -> "Mundo":
        mundo = cls(
            largura=60,
            altura=30,
            profundidade=dados.get("profundidade", 1),
        )
        # Nota: para salvar realmente o estado do mapa precisaríamos serializar
        # toda a grade. Por simplicidade, regeneramos o mesmo andar.
        mundo.posicao_inicial = tuple(dados.get("posicao_jogador", (0, 0)))
        mundo.posicao_escada = tuple(dados.get("posicao_escada", (0, 0)))
        return mundo

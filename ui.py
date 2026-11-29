#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Interface de terminal para Abyssal Crawler."""

import os
import sys
import shutil
from typing import Optional, List, Tuple

from data import ITENS, INIMIGOS
from entities import Jogador, ItemMundo, InimigoInstancia
from world import Mundo, Sala


# Cores ANSI
class Cor:
    RESET = "\033[0m"
    NEGRITO = "\033[1m"
    VERMELHO = "\033[91m"
    VERDE = "\033[92m"
    AMARELO = "\033[93m"
    AZUL = "\033[94m"
    MAGENTA = "\033[95m"
    CIANO = "\033[96m"
    BRANCO = "\033[97m"
    CINZA = "\033[90m"


def limpar_tela():
    os.system("cls" if os.name == "nt" else "clear")


def centralizar(texto: str, largura: int) -> str:
    if len(texto) >= largura:
        return texto
    espaco = largura - len(texto)
    esquerda = espaco // 2
    direita = espaco - esquerda
    return " " * esquerda + texto + " " * direita


class UI:
    """Gerencia toda a entrada e saída do terminal."""

    def __init__(self):
        self.largura_terminal, self.altura_terminal = self._obter_tamanho()
        self.largura_mapa = min(50, self.largura_terminal - 2)
        self.altura_mapa = min(20, self.altura_terminal - 10)

    def _obter_tamanho(self) -> Tuple[int, int]:
        try:
            tamanho = shutil.get_terminal_size()
            return tamanho.columns, tamanho.lines
        except Exception:
            return 80, 24

    def atualizar_tamanho(self):
        self.largura_terminal, self.altura_terminal = self._obter_tamanho()
        self.largura_mapa = min(50, self.largura_terminal - 2)
        self.altura_mapa = min(20, self.altura_terminal - 10)

    # ----------------------------------------------------------------- #
    # Exibição
    # ----------------------------------------------------------------- #
    def mostrar_titulo(self):
        limpar_tela()
        print(Cor.CIANO + Cor.NEGRITO)
        print("╔═════════════════════════════════════════════════════════════════════════╗")
        print("║                                                                          ║")
        print("║                  A B Y S S A L   C R A W L E R                          ║")
        print("║                                                                          ║")
        print("╚══════════════════════════════════════════════════════════════════════════╝")
        print(Cor.RESET)
        print()
        print("  Bem-vindo, aventureiro. Desça os 10 andares do Abismo.")
        print("  Derrote o Guardião e escapes com vida.")
        print()

    def mostrar_menu_principal(self) -> str:
        self.mostrar_titulo()
        print("  " + Cor.AMARELO + "1." + Cor.RESET + " Novo Jogo")
        print("  " + Cor.AMARELO + "2." + Cor.RESET + " Carregar Jogo")
        print("  " + Cor.AMARELO + "3." + Cor.RESET + " Sair")
        print()
        while True:
            escolha = input("  Escolha: ").strip()
            if escolha in ("1", "2", "3"):
                return escolha
            print("  Opção inválida.")

    def pedir_nome(self) -> str:
        print()
        nome = input("  Digite o nome do seu personagem: ").strip()
        if not nome:
            nome = "Aventureiro"
        return nome

    def mostrar_salvos(self, saves: list) -> Optional[str]:
        limpar_tela()
        print(Cor.CIANO + Cor.NEGRITO + "  CARREGAR JOGO" + Cor.RESET)
        print()
        if not saves:
            print("  Nenhum salvamento encontrado.")
            input("  Pressione Enter para voltar...")
            return None
        for i, s in enumerate(saves, 1):
            print(f"  {i}. {s['nome']}  (Nível {s['nivel']}, Andar {s['profundidade']})  [{s['slot']}]")
        print("  0. Voltar")
        print()
        while True:
            escolha = input("  Escolha o save: ").strip()
            if escolha == "0":
                return None
            try:
                idx = int(escolha) - 1
                if 0 <= idx < len(saves):
                    return saves[idx]["slot"]
            except ValueError:
                pass
            print("  Opção inválida.")

    def mostrar_cabecalho(self, jogador: Jogador, nome_andar: str):
        limpar_tela()
        print(Cor.NEGRITO + f"  Andar {jogador.profundidade_atual}/10  |  {nome_andar}" + Cor.RESET)
        print(jogador.get_status_texto())
        print()

    def mostrar_mapa(self, mundo: Mundo, jogador: Jogador, jogador_x: int, jogador_y: int):
        """Renderiza uma janela do mapa centrada no jogador."""
        # Calcula viewport
        x_inicio = max(0, min(jogador_x - self.largura_mapa // 2, mundo.largura - self.largura_mapa))
        y_inicio = max(0, min(jogador_y - self.altura_mapa // 2, mundo.altura - self.altura_mapa))
        x_fim = min(mundo.largura, x_inicio + self.largura_mapa)
        y_fim = min(mundo.altura, y_inicio + self.altura_mapa)

        print(Cor.CINZA + "  MAPA:" + Cor.RESET)
        print("  " + "═" * (self.largura_mapa + 2))

        for y in range(y_inicio, y_fim):
            linha = "  ║"
            for x in range(x_inicio, x_fim):
                celula = mundo.grid[y][x]
                char = self._char_celula(celula, x, y, jogador_x, jogador_y, mundo)
                linha += char
            linha += "║"
            print(linha)

        print("  " + "═" * (self.largura_mapa + 2))
        print()
        print("  " + Cor.CINZA + "Legenda:" + Cor.RESET + "  @ = Você   █ = Parede   · = Chão   > = Escada")
        print("  " + Cor.CINZA + "        " + Cor.VERDE + "I" + Cor.RESET + " = Item   " + Cor.VERMELHO + "E" + Cor.RESET + " = Inimigo   " + Cor.AMARELO + "S" + Cor.RESET + " = Sala Especial")
        print()

    @staticmethod
    def _char_celula(celula: Celula, x: int, y: int, jx: int, jy: int,
                     mundo: Mundo, jogador_x: int, jogador_y: int) -> str:
        if not celula.explorada:
            return Cor.CINZA + "#" + Cor.RESET

        if x == jogador_x and y == jogador_y:
            return Cor.CIANO + Cor.NEGRITO + "@" + Cor.RESET

        if celula.tipo == "parede":
            return Cor.CINZA + "█" + Cor.RESET

        if celula.tipo == "escada_baixo":
            return Cor.AMARELO + Cor.NEGRITO + ">" + Cor.RESET

        if celula.inimigo and celula.inimigo.esta_vivo_prop:
            return Cor.VERMELHO + Cor.NEGRITO + "E" + Cor.RESET

        if celula.itens:
            return Cor.VERDE + Cor.NEGRITO + "I" + Cor.RESET

        if celula.sala_especial:
            return Cor.MAGENTA + Cor.NEGRITO + "S" + Cor.RESET

        if celula.tipo == "chao":
            return "·"

        return " "

    def mostrar_mensagens(self, jogador: Jogador):
        if not jogador.mensagens:
            return
        print(Cor.AMARELO + "  ÚLTIMOS ACONTECIMENTOS:" + Cor.RESET)
        for msg in jogador.mensagens[-8:]:
            print(f"  > {msg}")
        print()

    def mostrar_inventario(self, jogador: Jogador):
        print(jogador.get_inventario_texto())

    def mostrar_ajuda(self):
        limpar_tela()
        print(Cor.CIANO + Cor.NEGRITO + "  AJUDA - COMANDOS" + Cor.RESET)
        print()
        comandos = [
            ("mover <dir>", "Mova-se: norte, sul, leste, oeste (n, s, l, o)"),
            ("atacar", "Ataque o inimigo na sala atual"),
            ("pegar <item>", "Pegue um item do chão"),
            ("usar <item>", "Use um item do inventário (poção, pergaminho)"),
            ("equipar <item>", "Equipe uma arma ou armadura"),
            ("inventario", "Veja seus itens e ouro"),
            ("status", "Ficha do personagem"),
            ("mapa", "Veja o mapa da área"),
            ("salvar", "Salve a partida"),
            ("carregar", "Carregue uma partida salva"),
            ("ajuda", "Mostra esta mensagem"),
            ("sair", "Sair do jogo"),
        ]
        for cmd, desc in comandos:
            print(f"  {Cor.AMARELO}{cmd:<20}{Cor.RESET}  {desc}")
        print()
        input("  Pressione Enter para continuar...")

    # ----------------------------------------------------------------- #
    # Entrada
    # ----------------------------------------------------------------- #
    def obter_comando(self) -> str:
        try:
            return input("  > ").strip().lower()
        except (EOFError, KeyboardInterrupt):
            return "sair"

    def confirmar(self, mensagem: str) -> bool:
        resposta = input(f"  {mensagem} (s/n): ").strip().lower()
        return resposta in ("s", "sim", "y", "yes")

    def pausa(self, mensagem: str = "Pressione Enter para continuar..."):
        input(f"\n  {mensagem}")

    def mensagem_sistema(self, texto: str, cor: str = Cor.BRANCO):
        print(f"  {cor}{texto}{Cor.RESET}")

    def erro(self, texto: str):
        print(f"  {Cor.VERMELHO}Erro: {texto}{Cor.RESET}")

    def sucesso(self, texto: str):
        print(f"  {Cor.VERDE}{texto}{Cor.RESET}")

    def destaque(self, texto: str):
        print(f"  {Cor.CIANO}{texto}{Cor.RESET}")


# Import local para evitar import circular no type hint
from entities import Jogador  # noqa: E402
from world import Mundo, Celula  # noqa: E402

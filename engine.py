#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Engine do jogo: loop principal, movimento, combate, interações."""

import random
import os
import sys

from data import ITENS, INIMIGOS, MENSAGEM_BOAS_VINDAS
from entities import Jogador, ItemMundo, InimigoInstancia
from world import Mundo
from ui import UI
from save import salvar, carregar, listar_saves, deletar_save


DIRECOCOES = {
    "norte": (0, -1),
    "sul": (0, 1),
    "leste": (1, 0),
    "oeste": (-1, 0),
    "n": (0, -1),
    "s": (0, 1),
    "l": (1, 0),
    "o": (-1, 0),
}


class GameEngine:
    """Motor principal do jogo."""

    def __init__(self):
        self.ui = UI()
        self.jogador: Optional[Jogador] = None
        self.mundo: Optional[Mundo] = None
        self.jogador_x: int = 0
        self.jogador_y: int = 0
        self.rodando: bool = False
        self.em_combate: bool = False
        self.inimigo_atual: Optional[InimigoInstancia] = None

    # ------------------------------------------------------------------ #
    # Loop principal
    # ------------------------------------------------------------------ #
    def run(self):
        self.ui.mostrar_titulo()
        escolha = self.ui.mostrar_menu_principal()

        if escolha == "1":
            nome = self.ui.pedir_nome()
            self.iniciar_novo_jogo(nome)
        elif escolha == "2":
            self.carregar_jogo_existente()
            if self.jogador is None:
                return
        else:
            print("Até a próxima!")
            return

        self.rodando = True
        self.loop_principal()

    def iniciar_novo_jogo(self, nome: str):
        self.jogador = Jogador(nome=nome)
        self.mundo = Mundo(profundidade=1)
        self.jogador_x, self.jogador_y = self.mundo.posicao_inicial
        self.mundo.marcar_explorada(self.jogador_x, self.jogador_y)
        self.jogador.adicionar_mensagem("Você acorda na cela. O Abismo espera.")
        self.jogador.adicionar_mensagem("Encontre a escada para descer ao próximo andar.")

    def carregar_jogo_existente(self):
        saves = listar_saves()
        slot = self.ui.mostrar_salvos(saves)
        if slot is None:
            return
        dados = carregar(slot)
        if dados is None:
            self.ui.erro("Falha ao carregar o save.")
            return

        self.jogador = Jogador.from_dict(dados["jogador"])
        self.mundo = Mundo.from_dict(dados["mundo"])
        self.mundo.profundidade = self.jogador.profundidade_atual
        # Regenera o mundo para este andar
        self.mundo = Mundo(profundidade=self.jogador.profundidade_atual)
        self.jogador_x, self.jogador_y = self.mundo.posicao_inicial
        self.mundo.marcar_explorada(self.jogador_x, self.jogador_y)
        self.ui.sucesso(f"Jogo carregado: {self.jogador.nome} (Nível {self.jogador.nivel})")

    def loop_principal(self):
        while self.rodando and self.jogador.esta_vivo:
            self.ui.atualizar_tamanho()
            self.ui.mostrar_cabecalho(self.jogador, f"Andar {self.jogador.profundidade_atual}")
            self.ui.mostrar_mapa(self.mundo, self.jogador, self.jogador_x, self.jogador_y)
            self.ui.mostrar_mensagens(self.jogador)

            celula = self.mundo.get_celula(self.jogador_x, self.jogador_y)
            self._mostrar_info_sala(celula)

            comando = self.ui.obter_comando()
            self.processar_comando(comando)

            if not self.jogador.esta_vivo:
                break

        if not self.jogador.esta_vivo:
            self.game_over()

    def _mostrar_info_sala(self, celula):
        if celula.inimigo and celula.inimigo.esta_vivo_prop:
            inimigo = celula.inimigo
            self.ui.destaque(f"⚔️  Um {inimigo.nome} está nesta sala! (Vida: {inimigo.vida_atual}/{inimigo.definicao.vida})")
        if celula.itens:
            nomes_itens = ", ".join(i.nome for i in celula.itens)
            self.ui.destaque(f"📦 Itens no chão: {nomes_itens}")
        if celula.tipo == "escada_baixo":
            self.ui.destaque(f"🪜 Há uma escada aqui. Use 'mover' para descer.")
        if celula.sala_especial:
            self.ui.destaque(f"✨ Esta é uma sala especial!")

    # ------------------------------------------------------------------ #
    # Processamento de comandos
    # ------------------------------------------------------------------ #
    def processar_comando(self, comando: str):
        if not comando:
            return

        partes = comando.split()
        verbo = partes[0]
        argumento = " ".join(partes[1:]) if len(partes) > 1 else ""

        if verbo in ("sair", "exit", "quit"):
            self.rodando = False
            return

        if verbo in ("ajuda", "help", "?"):
            self.ui.mostrar_ajuda()
            return

        if verbo in ("status", "ficha", "f"):
            self.ui.mostrar_cabecalho(self.jogador, "")
            print(self.jogador.get_status_texto())
            self.ui.pausa()
            return

        if verbo in ("inventario", "inventário", "mochila", "i"):
            self.ui.mostrar_inventario(self.jogador)
            self.ui.pausa()
            return

        if verbo in ("mapa", "map"):
            self.ui.mostrar_mapa(self.mundo, self.jogador, self.jogador_x, self.jogador_y)
            self.ui.pausa()
            return

        if verbo == "salvar":
            salvar(self.jogador, self.mundo)
            self.ui.sucesso("Jogo salvo com sucesso!")
            return

        if verbo == "carregar":
            self.carregar_jogo_existente()
            return

        # Movimento
        if verbo in ("mover", "mover", "mv", "m") and argumento:
            direcao = argumento.lower()
            if direcao in DIRECOCOES:
                self.mover(direcao)
            else:
                self.ui.erro(f"Direção desconhecida: {argumento}. Use: norte, sul, leste, oeste.")
            return

        # Atalhos de movimento (wasd / setas)
        if verbo in ("n", "s", "l", "o", "norte", "sul", "leste", "oeste"):
            self.mover(verbo)
            return

        if verbo == "atacar":
            self.combater()
            return

        if verbo == "pegar" and argumento:
            self.pegar_item(argumento)
            return

        if verbo == "usar" and argumento:
            self.usar_item(argumento)
            return

        if verbo == "equipar" and argumento:
            self.equipar_item(argumento)
            return

        self.ui.erro(f"Comando desconhecido: {comando}. Digite 'ajuda' para ver os comandos.")

    # ------------------------------------------------------------------ #
    # Movimento
    # ------------------------------------------------------------------ #
    def mover(self, direcao: str):
        dx, dy = DIRECOCOES[direcao]
        novo_x = self.jogador_x + dx
        novo_y = self.jogador_y + dy

        if self.mundo.esta_bloqueada(novo_x, novo_y):
            self.ui.erro("Você não pode ir por ali. Há uma parede.")
            return

        # Verifica se há inimigo no caminho
        celula_destino = self.mundo.get_celula(novo_x, novo_y)
        if celula_destino.inimigo and celula_destino.inimigo.esta_vivo_prop:
            self.ui.erro(f"Há um {celula_destino.inimigo.nome} no caminho! Ataque-o primeiro.")
            return

        self.jogador_x = novo_x
        self.jogador_y = novo_y
        self.mundo.marcar_explorada(self.jogador_x, self.jogador_y)
        self.jogador.salas_visitadas.add((self.jogador_x, self.jogador_y))

        celula = self.mundo.get_celula(self.jogador_x, self.jogador_y)

        # Verifica escada
        if self.mundo.esta_na_escada(self.jogador_x, self.jogador_y):
            self.ui.destaque("Você encontrou a escada para o próximo andar!")
            self.ui.pausa("Pressione Enter para descer...")
            self.descender_andar()
            return

        # Verifica itens no chão
        if celula.itens:
            nomes = ", ".join(i.nome for i in celula.itens)
            self.ui.destaque(f"Você vê no chão: {nomes}")

        # Verifica inimigo (não bloqueia movimento, mas avisa)
        if celula.inimigo and celula.inimigo.esta_vivo_prop:
            self.ui.destaque(f"Cuidado! Há um {celula.inimigo.nome} nesta sala.")

    def descender_andar(self):
        self.jogador.profundidade_atual += 1
        self.jogador.andares_descidos += 1
        self.jogador.pisos_limpos.append(self.jogador.profundidade_atual - 1)

        # Cura parcial ao descer andar
        cura = 20
        self.jogador.curar(cura)
        self.ui.sucesso(f"Você desceu para o andar {self.jogador.profundidade_atual} e descansou (+{cura} vida).")

        if self.jogador.profundidade_atual > 10:
            self.vitoria()
            return

        self.mundo = Mundo(profundidade=self.jogador.profundidade_atual)
        self.jogador_x, self.jogador_y = self.mundo.posicao_inicial
        self.mundo.marcar_explorada(self.jogador_x, self.jogador_y)
        self.jogador.adicionar_mensagem(f"Você chegou ao andar {self.jogador.profundidade_atual}.")

    # ------------------------------------------------------------------ #
    # Combate
    # ------------------------------------------------------------------ #
    def combater(self):
        celula = self.mundo.get_celula(self.jogador_x, self.jogador_y)
        if not celula.inimigo or not celula.inimigo.esta_vivo_prop:
            self.ui.erro("Não há ninguém para atacar aqui.")
            return

        inimigo = celula.inimigo
        self.ui.destaque(f"⚔️  Combate iniciado contra {inimigo.nome}!")

        while inimigo.esta_vivo_prop and self.jogador.esta_vivo:
            # Turno do jogador
            dano_jogador = self.jogador.ataque_total + random.randint(-2, 3)
            dano_causado = inimigo.receber_dano(dano_jogador)
            self.ui.sucesso(f"Você acertou {inimigo.nome} causando {dano_causado} de dano!")

            if not inimigo.esta_vivo_prop:
                self.ui.sucesso(f"✦ {inimigo.nome} foi derrotado!")
                self._recompensa_vitoria(inimigo)
                celula.inimigo = None
                break

            # Turno do inimigo
            dano_inimigo = inimigo.ataque + random.randint(-1, 2)
            dano_recebido = self.jogador.receber_dano(dano_inimigo)
            self.ui.erro(f"{inimigo.nome} te atacou causando {dano_recebido} de dano!")

            if not self.jogador.esta_vivo:
                break

            self.ui.pausa("Pressione Enter para continuar o combate...")

    def _recompensa_vitoria(self, inimigo: InimigoInstancia):
        xp = inimigo.xp + (self.jogador.profundidade_atual * 5)
        ouro = inimigo.ouro + random.randint(0, 10)

        mensagens_xp = self.jogador.ganhar_xp(xp)
        self.jogador.adicionar_ouro(ouro)

        self.ui.sucesso(f"Você ganhou {xp} de XP e {ouro} de ouro!")
        for msg in mensagens_xp:
            self.ui.destaque(msg)

        # Drop de itens
        for item_id in inimigo.definicao.drop_table:
            if random.random() < ITENS[item_id].drop_chance:
                msg = self.jogador.adicionar_item(item_id)
                self.ui.sucesso(f"Drop: {msg}")

    # ------------------------------------------------------------------ #
    # Interação com itens
    # ------------------------------------------------------------------ #
    def pegar_item(self, argumento: str):
        celula = self.mundo.get_celula(self.jogador_x, self.jogador_y)
        if not celula.itens:
            self.ui.erro("Não há itens no chão aqui.")
            return

        item_encontrado = None
        for item in celula.itens:
            if item.item_id == argumento or item.nome.lower() == argumento.lower():
                item_encontrado = item
                break

        if item_encontrado is None:
            self.ui.erro(f"Não há '{argumento}' no chão.")
            return

        msg = self.jogador.adicionar_item(item_encontrado.item_id, item_encontrado.quantidade)
        self.ui.sucesso(msg)
        celula.itens.remove(item_encontrado)

    def usar_item(self, argumento: str):
        # Busca item no inventário por id ou nome
        item_encontrado = None
        for item_id in self.jogador.inventario:
            if item_id == argumento or ITENS[item_id].nome.lower() == argumento.lower():
                item_encontrado = item_id
                break

        if item_encontrado is None:
            self.ui.erro(f"Você não tem '{argumento}' no inventário.")
            return

        msg = self.jogador.usar_item(item_encontrado)
        if "não pode" in msg or "não possui" in msg:
            self.ui.erro(msg)
        else:
            self.ui.sucesso(msg)

    def equipar_item(self, argumento: str):
        item_encontrado = None
        for item_id in self.jogador.inventario:
            if item_id == argumento or ITENS[item_id].nome.lower() == argumento.lower():
                item_encontrado = item_id
                break

        if item_encontrado is None:
            self.ui.erro(f"Você não tem '{argumento}' no inventário.")
            return

        msg = self.jogador.equipar(item_encontrado)
        if "não pode" in msg:
            self.ui.erro(msg)
        else:
            self.ui.sucesso(msg)

    # ------------------------------------------------------------------ #
    # Fim de jogo
    # ------------------------------------------------------------------ #
    def game_over(self):
        limpar_tela()
        print(Cor.VERMELHO + Cor.NEGRITO)
        print("╔═════════════════════════════════════════════════════════════════════════╗")
        print("║                                                                          ║")
        print("║                         GAME OVER                                        ║")
        print("║                                                                          ║")
        print("╚══════════════════════════════════════════════════════════════════════════╝")
        print(Cor.RESET)
        print(f"\n  {self.jogador.nome} caiu nas profundezas do Abismo.")
        print(f"  Nível alcançado: {self.jogador.nivel}")
        print(f"  Andar alcançado: {self.jogador.profundidade_atual}/10")
        print(f"  Ouro coletado: {self.jogador.ouro}")
        print()

    vitoria_completada = False

    def vitoria(self):
        limpar_tela()
        print(Cor.VERDE + Cor.NEGRITO)
        print("╔═════════════════════════════════════════════════════════════════════════╗")
        print("║                                                                          ║")
        print("║                   VOCÊ VENCEU O ABYSSAL CRAWLER!                         ║")
        print("║                                                                          ║")
        print("╚══════════════════════════════════════════════════════════════════════════╝")
        print(Cor.RESET)
        print(f"\n  Parabéns, {self.jogador.nome}!")
        print(f"  Você desceu todos os 10 andares da Masmorra do Abismo.")
        print(f"  Nível final: {self.jogador.nivel}")
        print(f"  Ouro coletado: {self.jogador.ouro}")
        print()
        self.vitoria_completada = True
        self.rodando = False

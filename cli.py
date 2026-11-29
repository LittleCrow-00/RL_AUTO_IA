#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Interface de linha de comando para o sistema de finanças."""

import sys
import os
from datetime import datetime

from finance_manager import FinanceManager


class Cor:
    RESET = "\033[0m"
    NEGRITO = "\033[1m"
    VERDE = "\033[92m"
    VERMELHO = "\033[91m"
    AMARELO = "\033[93m"
    AZUL = "\033[94m"
    CIANO = "\033[96m"
    MAGENTA = "\033[95m"


def cor(texto, c):
    return f"{c}{texto}{Cor.RESET}"


class FinanceCLI:
    def __init__(self):
        nome = os.environ.get("FINANCE_USER", "Usuario")
        self.manager = FinanceManager(usuario_nome=nome)

    def executar(self):
        self.limpar()
        self.mostrar_cabecalho()
        while True:
            self.mostrar_menu()
            opcao = input(f"\n{cor('Escolha uma opcao: ', Cor.CIANO)}").strip()
            if not self.processar_opcao(opcao):
                break

    def limpar(self):
        os.system("cls" if os.name == "nt" else "clear")

    def mostrar_cabecalho(self):
        print(cor("=" * 50, Cor.AZUL))
        print(cor("   GERENCIADOR DE FINANCAS PESSOAIS", Cor.NEGRITO + Cor.CIANO))
        print(cor(f"   Usuario: {self.manager.estado.usuario.nome}", Cor.AMARELO))
        print(cor(f"   Saldo atual: R$ {self.manager.saldo_total():.2f}", Cor.VERDE))
        print(cor("=" * 50, Cor.AZUL))

    def mostrar_menu(self):
        print()
        print(cor("1.", Cor.AMARELO) + "  Adicionar receita")
        print(cor("2.", Cor.AMARELO) + "  Adicionar despesa")
        print(cor("3.", Cor.AMARELO) + "  Listar transacoes")
        print(cor("4.", Cor.AMARELO) + "  Ver saldos e relatorios")
        print(cor("5.", Cor.AMARELO) + "  Gerenciar metas")
        print(cor("6.", Cor.AMARELO) + "  Gerenciar categorias")
        print(cor("7.", Cor.AMARELO) + "  Exportar transacoes (CSV)")
        print(cor("8.", Cor.AMARELO) + "  Resumo geral")
        print(cor("0.", Cor.VERMELHO) + "  Sair")
        print()

    def processar_opcao(self, opcao):
        if opcao == "1":
            self.adicionar_receita()
        elif opcao == "2":
            self.adicionar_despesa()
        elif opcao == "3":
            self.listar_transacoes()
        elif opcao == "4":
            self.relatorios()
        elif opcao == "5":
            self.menu_metas()
        elif opcao == "6":
            self.menu_categorias()
        elif opcao == "7":
            self.exportar_csv()
        elif opcao == "8":
            self.resumo_geral()
        elif opcao == "0":
            print(cor("\nObrigado por usar o Gerenciador de Financas!\n", Cor.VERDE))
            return False
        else:
            print(cor("Opcao invalida.", Cor.VERMELHO))
        return True

    # ---------------------------------------------------------------- #
    # Transacoes
    # ---------------------------------------------------------------- #
    def adicionar_receita(self):
        self.limpar()
        print(cor("--- NOVA RECEITA ---", Cor.VERDE))
        categorias = self.manager.listar_categorias("receita")
        self._listar_categorias(categorias)
        categoria = input("Categoria (id ou nome): ").strip()
        valor = self._ler_valor("Valor: R$ ")
        if valor is None:
            return
        descricao = input("Descricao: ").strip()
        data = input("Data (YYYY-MM-DD) [hoje]: ").strip() or datetime.now().strftime("%Y-%m-%d")
        try:
            self.manager.adicionar_transacao(
                tipo="receita",
                valor=valor,
                categoria=categoria,
                descricao=descricao,
                data=data,
            )
            print(cor("✓ Receita adicionada com sucesso!", Cor.VERDE))
        except ValueError as e:
            print(cor(f"Erro: {e}", Cor.VERMELHO))
        input("Pressione Enter para continuar...")

    def adicionar_despesa(self):
        self.limpar()
        print(cor("--- NOVA DESPESA ---", Cor.VERMELHO))
        categorias = self.manager.listar_categorias("despesa")
        self._listar_categorias(categorias)
        categoria = input("Categoria (id ou nome): ").strip()
        valor = self._ler_valor("Valor: R$ ")
        if valor is None:
            return
        descricao = input("Descricao: ").strip()
        data = input("Data (YYYY-MM-DD) [hoje]: ").strip() or datetime.now().strftime("%Y-%m-%d")
        try:
            self.manager.adicionar_transacao(
                tipo="despesa",
                valor=valor,
                categoria=categoria,
                descricao=descricao,
                data=data,
            )
            print(cor("✓ Despesa adicionada com sucesso!", Cor.VERDE))
        except ValueError as e:
            print(cor(f"Erro: {e}", Cor.VERMELHO))
        input("Pressione Enter para continuar...")

    def listar_transacoes(self):
        self.limpar()
        print(cor("--- TRANSACOES ---", Cor.CIANO))
        transacoes = self.manager.listar_transacoes()
        if not transacoes:
            print("Nenhuma transacao encontrada.")
        else:
            print(f"{'Data':<12} {'Tipo':<10} {'Categoria':<18} {'Valor':>12}  Descricao")
            print("-" * 65)
            for t in transacoes[:30]:
                tipo_cor = Cor.VERDE if t.tipo == "receita" else Cor.VERMELHO
                sinal = "+" if t.tipo == "receita" else "-"
                print(
                    f"{t.data:<12} "
                    f"{cor(t.tipo, tipo_cor):<10} "
                    f"{t.categoria:<18} "
                    f"{sinal}R$ {t.valor:>10.2f}  {t.descricao}"
                )
            if len(transacoes) > 30:
                print(f"... e mais {len(transacoes) - 30} transacoes")
        input("\nPressione Enter para continuar...")

    # ---------------------------------------------------------------- #
    # Relatorios
    # ---------------------------------------------------------------- #
    def relatorios(self):
        while True:
            self.limpar()
            print(cor("--- RELATORIOS ---", Cor.CIANO))
            print("1. Saldo por categoria")
            print("2. Saldo por mes (ultimos 6 meses)")
            print("3. Voltar")
            op = input("\nEscolha: ").strip()
            if op == "1":
                self.relatorio_categoria()
            elif op == "2":
                self.relatorio_meses()
            elif op == "3":
                break
            else:
                print(cor("Opcao invalida.", Cor.VERMELHO))

    def relatorio_categoria(self):
        self.limpar()
        print(cor("--- SALDO POR CATEGORIA ---", Cor.CIANO))
        dados = self.manager.saldo_por_categoria()
        if not dados:
            print("Sem dados.")
        else:
            for cat, valores in sorted(dados.items(), key=lambda x: -x[1]["saldo"]):
                sinal = "+" if valores["saldo"] >= 0 else "-"
                cor_valor = Cor.VERDE if valores["saldo"] >= 0 else Cor.VERMELHO
                print(
                    f"{cat:<20} Receita: R$ {valores['receita']:>10.2f}  "
                    f"Despesa: R$ {valores['despesa']:>10.2f}  "
                    f"Saldo: {cor(sinal + 'R$ ' + f"{abs(valores['saldo']):.2f}", cor_valor)}"
                )
        input("\nPressione Enter para continuar...")

    def relatorio_meses(self):
        self.limpar()
        print(cor("--- SALDO POR MES (ULTIMOS 6 MESES) ---", Cor.CIANO))
        meses = self.manager.ultimos_meses(6)
        print(f"{'Mes':<10} {'Receitas':>12} {'Despesas':>12} {'Saldo':>12}")
        print("-" * 50)
        for m in meses:
            nome_mes = f"{m['mes']:02d}/{m['ano']}"
            saldo_cor = Cor.VERDE if m['saldo'] >= 0 else Cor.VERMELHO
            print(
                f"{nome_mes:<10} "
                f"R$ {m['receitas']:>10.2f} "
                f"R$ {m['despesas']:>10.2f} "
                f"{cor(f'R$ {m['saldo']:>10.2f}', saldo_cor)}"
            )
        input("\nPressione Enter para continuar...")

    # ---------------------------------------------------------------- #
    # Metas
    # ---------------------------------------------------------------- #
    def menu_metas(self):
        while True:
            self.limpar()
            print(cor("--- METAS ---", Cor.MAGENTA))
            print("1. Listar metas")
            print("2. Adicionar meta")
            print("3. Atualizar progresso da meta")
            print("4. Remover meta")
            print("5. Voltar")
            op = input("\nEscolha: ").strip()
            if op == "1":
                self.listar_metas()
            elif op == "2":
                self.adicionar_meta()
            elif op == "3":
                self.atualizar_meta()
            elif op == "4":
                self.remover_meta()
            elif op == "5":
                break
            else:
                print(cor("Opcao invalida.", Cor.VERMELHO))

    def listar_metas(self):
        self.limpar()
        print(cor("--- SUAS METAS ---", Cor.MAGENTA))
        metas = self.manager.listar_metas()
        if not metas:
            print("Nenhuma meta cadastrada.")
        else:
            for m in metas:
                status = cor("✓ CONCLUIDA", Cor.VERDE) if m.concluida else "Em andamento"
                barra = self._barra_progresso(m.percentual)
                print(f"{m.nome}")
                print(f"  {barra} {m.percentual:.1f}%  (R$ {m.valor_atual:.2f} / R$ {m.valor_alvo:.2f})")
                print(f"  Status: {status}  |  Prazo: {m.prazo or 'Nao definido'}")
                print()
        input("Pressione Enter para continuar...")

    def adicionar_meta(self):
        self.limpar()
        print(cor("--- NOVA META ---", Cor.MAGENTA))
        nome = input("Nome da meta: ").strip()
        if not nome:
            print(cor("Nome obrigatorio.", Cor.VERMELHO))
            input("Pressione Enter...")
            return
        valor = self._ler_valor("Valor alvo: R$ ")
        if valor is None:
            return
        prazo = input("Prazo (YYYY-MM-DD) [opcional]: ").strip() or None
        categoria = input("Categoria relacionada [opcional]: ").strip() or None
        mid = self.manager.adicionar_meta(nome, valor, prazo, categoria)
        print(cor(f"✓ Meta '{nome}' criada com ID {mid}", Cor.VERDE))
        input("Pressione Enter...")

    def atualizar_meta(self):
        self.limpar()
        print(cor("--- ATUALIZAR META ---", Cor.MAGENTA))
        meta_id = input("ID da meta: ").strip()
        valor = self._ler_valor("Valor a adicionar: R$ ")
        if valor is None:
            return
        if self.manager.atualizar_meta(meta_id, valor):
            print(cor("✓ Meta atualizada!", Cor.VERDE))
        else:
            print(cor("Meta nao encontrada.", Cor.VERMELHO))
        input("Pressione Enter...")

    def remover_meta(self):
        self.limpar()
        print(cor("--- REMOVER META ---", Cor.MAGENTA))
        meta_id = input("ID da meta: ").strip()
        if self.manager.remover_meta(meta_id):
            print(cor("✓ Meta removida.", Cor.VERDE))
        else:
            print(cor("Meta nao encontrada.", Cor.VERMELHO))
        input("Pressione Enter...")

    # ---------------------------------------------------------------- #
    # Categorias
    # ---------------------------------------------------------------- #
    def menu_categorias(self):
        while True:
            self.limpar()
            print(cor("--- CATEGORIAS ---", Cor.AMARELO))
            print("1. Listar categorias")
            print("2. Adicionar categoria")
            print("3. Voltar")
            op = input("\nEscolha: ").strip()
            if op == "1":
                self.listar_categorias()
            elif op == "2":
                self.adicionar_categoria()
            elif op == "3":
                break
            else:
                print(cor("Opcao invalida.", Cor.VERMELHO))

    def listar_categorias(self):
        self.limpar()
        print(cor("--- CATEGORIAS CADASTRADAS ---", Cor.AMARELO))
        for tipo in ("receita", "despesa"):
            cats = self.manager.listar_categorias(tipo)
            print(f"\n{cor(tipo.upper(), Cor.NEGRITO)}")
            for c in cats:
                print(f"  {c.id:<15} {c.icone} {c.nome}")
        input("\nPressione Enter para continuar...")

    def adicionar_categoria(self):
        self.limpar()
        print(cor("--- NOVA CATEGORIA ---", Cor.AMARELO))
        nome = input("Nome: ").strip()
        tipo = input("Tipo (receita/despesa): ").strip().lower()
        if tipo not in ("receita", "despesa"):
            print(cor("Tipo invalido.", Cor.VERMELHO))
            input("Pressione Enter...")
            return
        icone = input("Ícone [📦]: ").strip() or "📦"
        cor_str = input("Cor [cinza]: ").strip() or "cinza"
        cid = self.manager.adicionar_categoria(nome, tipo, icone, cor_str)
        print(cor(f"✓ Categoria '{nome}' criada (ID: {cid})", Cor.VERDE))
        input("Pressione Enter...")

    # ---------------------------------------------------------------- #
    # Utilitários
    # ---------------------------------------------------------------- #
    def _listar_categorias(self, categorias):
        for c in categorias:
            print(f"  {c.id:<15} {c.icone} {c.nome}")

    def _ler_valor(self, prompt):
        try:
            return float(input(prompt).replace(",", "."))
        except ValueError:
            print(cor("Valor invalido.", Cor.VERMELHO))
            return None

    def _barra_progresso(self, percentual, tamanho=20):
        cheios = int((percentual / 100) * tamanho)
        return "█" * cheios + "░" * (tamanho - cheios)

    def exportar_csv(self):
        self.limpar()
        print(cor("--- EXPORTAR CSV ---", Cor.CIANO))
        caminho = input("Caminho do arquivo [transacoes.csv]: ").strip() or "transacoes.csv"
        try:
            self.manager.exportar_transacoes_csv(caminho)
            print(cor(f"✓ Exportado para: {caminho}", Cor.VERDE))
        except Exception as e:
            print(cor(f"Erro ao exportar: {e}", Cor.VERMELHO))
        input("Pressione Enter...")

    def resumo_geral(self):
        self.limpar()
        print(cor("--- RESUMO GERAL ---", Cor.CIANO))
        r = self.manager.resumo()
        print(f"Usuario: {r['usuario']}")
        print(f"Saldo inicial: R$ {r['saldo_inicial']:.2f}")
        saldo_cor = Cor.VERDE if r['saldo_atual'] >= 0 else Cor.VERMELHO
        print(f"Saldo atual:   {cor(f'R$ {r['saldo_atual']:.2f}', saldo_cor)}")
        print(f"Total receitas: R$ {r['total_receitas']:.2f}")
        print(f"Total despesas: R$ {r['total_despesas']:.2f}")
        print(f"Transacoes: {r['quantidade_transacoes']}")
        print(f"Metas: {r['quantidade_metas']} (concluidas: {r['metas_concluidas']})")
        input("\nPressione Enter para continuar...")


def main():
    cli = FinanceCLI()
    try:
        cli.executar()
    except KeyboardInterrupt:
        print(f"\n{cor('Saindo...', Cor.AMARELO)}")
        sys.exit(0)


if __name__ == "__main__":
    main()

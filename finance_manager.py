#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Lógica de negócio do sistema de finanças pessoais."""

from datetime import datetime, timedelta
from typing import List, Optional, Dict

from models import (
    Transacao, CategoriaModel, Meta, Usuario, EstadoSistema,
)
from storage import salvar_estado, carregar_estado, exportar_csv
from data import CATEGORIAS_PADRAO, obter_categorias


class FinanceManager:
    """Gerenciador central de finanças."""

    def __init__(self, usuario_nome: str = "Usuário"):
        estado = carregar_estado()
        if estado is None:
            self.estado = EstadoSistema(
                usuario=Usuario(id="default", nome=usuario_nome)
            )
            self._popular_categorias_padrao()
            salvar_estado(self.estado)
        else:
            self.estado = estado

    # ------------------------------------------------------------------ #
    # Categorias
    # ------------------------------------------------------------------ #
    def _popular_categorias_padrao(self):
        for cid, cat in CATEGORIAS_PADRAO.items():
            self.estado.categorias.append(
                CategoriaModel(
                    id=cid,
                    nome=cat.nome,
                    tipo=cat.tipo,
                    icone=cat.icone,
                    cor=cat.cor,
                )
            )

    def listar_categorias(self, tipo: str = None) -> List[CategoriaModel]:
        if tipo:
            return [c for c in self.estado.categorias if c.tipo == tipo]
        return list(self.estado.categorias)

    def adicionar_categoria(self, nome: str, tipo: str, icone: str = "📦", cor: str = "cinza") -> str:
        cid = f"cat_{len(self.estado.categorias) + 1}"
        cat = CategoriaModel(id=cid, nome=nome, tipo=tipo, icone=icone, cor=cor)
        self.estado.categorias.append(cat)
        salvar_estado(self.estado)
        return cid

    # ------------------------------------------------------------------ #
    # Transações
    # ------------------------------------------------------------------ #
    def adicionar_transacao(
        self,
        tipo: str,
        valor: float,
        categoria: str,
        descricao: str,
        data: Optional[str] = None,
    ) -> str:
        if tipo not in ("receita", "despesa"):
            raise ValueError("Tipo deve ser 'receita' ou 'despesa'")
        if valor <= 0:
            raise ValueError("Valor deve ser positivo")
        if not data:
            data = datetime.now().strftime("%Y-%m-%d")

        t = Transacao(
            id=f"tx_{len(self.estado.transacoes) + 1}",
            tipo=tipo,
            valor=round(float(valor), 2),
            categoria=categoria,
            descricao=descricao,
            data=data,
            usuario_id=self.estado.usuario.id,
        )
        self.estado.transacoes.append(t)
        salvar_estado(self.estado)
        return t.id

    def listar_transacoes(
        self,
        tipo: Optional[str] = None,
        categoria: Optional[str] = None,
        data_inicio: Optional[str] = None,
        data_fim: Optional[str] = None,
    ) -> List[Transacao]:
        resultado = list(self.estado.transacoes)
        if tipo:
            resultado = [t for t in resultado if t.tipo == tipo]
        if categoria:
            resultado = [t for t in resultado if t.categoria == categoria]
        if data_inicio:
            resultado = [t for t in resultado if t.data >= data_inicio]
        if data_fim:
            resultado = [t for t in resultado if t.data <= data_fim]
        resultado.sort(key=lambda t: t.data, reverse=True)
        return resultado

    def remover_transacao(self, transacao_id: str) -> bool:
        for i, t in enumerate(self.estado.transacoes):
            if t.id == transacao_id:
                self.estado.transacoes.pop(i)
                salvar_estado(self.estado)
                return True
        return False

    # ------------------------------------------------------------------ #
    # Saldos e Relatórios
    # ------------------------------------------------------------------ #
    def saldo_total(self) -> float:
        total = self.estado.usuario.saldo_inicial
        for t in self.estado.transacoes:
            if t.tipo == "receita":
                total += t.valor
            else:
                total -= t.valor
        return round(total, 2)

    def total_por_tipo(self, tipo: str) -> float:
        return round(
            sum(t.valor for t in self.estado.transacoes if t.tipo == tipo), 2
        )

    def saldo_por_categoria(self) -> Dict[str, dict]:
        resultado: Dict[str, dict] = {}
        for t in self.estado.transacoes:
            cat = t.categoria
            if cat not in resultado:
                resultado[cat] = {
                    "receita": 0.0,
                    "despesa": 0.0,
                    "saldo": 0.0,
                }
            resultado[cat][t.tipo] += t.valor
            resultado[cat]["saldo"] = (
                resultado[cat]["receita"] - resultado[cat]["despesa"]
            )
        for cat in resultado:
            resultado[cat] = {k: round(v, 2) for k, v in resultado[cat].items()}
        return resultado

    def saldo_por_mes(self, ano: int, mes: int) -> dict:
        prefixo = f"{ano:04d}-{mes:02d}"
        receitas = 0.0
        despesas = 0.0
        for t in self.estado.transacoes:
            if t.data.startswith(prefixo):
                if t.tipo == "receita":
                    receitas += t.valor
                else:
                    despesas += t.valor
        return {
            "ano": ano,
            "mes": mes,
            "receitas": round(receitas, 2),
            "despesas": round(despesas, 2),
            "saldo": round(receitas - despesas, 2),
        }

    def ultimos_meses(self, n: int = 6) -> List[dict]:
        resultado = []
        hoje = datetime.now()
        for i in range(n):
            data = hoje - timedelta(days=30 * i)
            resultado.append(self.saldo_por_mes(data.year, data.month))
        return list(reversed(resultado))

    # ------------------------------------------------------------------ #
    # Metas
    # ------------------------------------------------------------------ #
    def adicionar_meta(
        self,
        nome: str,
        valor_alvo: float,
        prazo: Optional[str] = None,
        categoria: Optional[str] = None,
    ) -> str:
        m = Meta(
            id=f"meta_{len(self.estado.metas) + 1}",
            nome=nome,
            valor_alvo=round(float(valor_alvo), 2),
            prazo=prazo,
            categoria=categoria,
        )
        self.estado.metas.append(m)
        salvar_estado(self.estado)
        return m.id

    def listar_metas(self) -> List[Meta]:
        return list(self.estado.metas)

    def atualizar_meta(self, meta_id: str, valor_adicionado: float) -> bool:
        for m in self.estado.metas:
            if m.id == meta_id:
                m.valor_atual = round(m.valor_atual + float(valor_adicionado), 2)
                if m.valor_atual >= m.valor_alvo:
                    m.concluida = True
                salvar_estado(self.estado)
                return True
        return False

    def remover_meta(self, meta_id: str) -> bool:
        for i, m in enumerate(self.estado.metas):
            if m.id == meta_id:
                self.estado.metas.pop(i)
                salvar_estado(self.estado)
                return True
        return False

    # ------------------------------------------------------------------ #
    # Exportação
    # ------------------------------------------------------------------ #
    def exportar_transacoes_csv(self, caminho: str) -> str:
        return exportar_csv(self.estado, caminho)

    def resumo(self) -> dict:
        return {
            "usuario": self.estado.usuario.nome,
            "saldo_inicial": self.estado.usuario.saldo_inicial,
            "saldo_atual": self.saldo_total(),
            "total_receitas": self.total_por_tipo("receita"),
            "total_despesas": self.total_por_tipo("despesa"),
            "quantidade_transacoes": len(self.estado.transacoes),
            "quantidade_metas": len(self.estado.metas),
            "metas_concluidas": sum(1 for m in self.estado.metas if m.concluida),
        }

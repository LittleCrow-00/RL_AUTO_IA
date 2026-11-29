#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Categorias padrão e dados iniciais do sistema de finanças."""

from dataclasses import dataclass


@dataclass
class Categoria:
    id: str
    nome: str
    tipo: str  # 'receita' ou 'despesa'
    icone: str
    cor: str


CATEGORIAS_PADRAO = {
    # Despesas
    "alimentacao": Categoria(
        id="alimentacao",
        nome="Alimentação",
        tipo="despesa",
        icone="🍽️",
        cor="vermelho",
    ),
    "moradia": Categoria(
        id="moradia",
        nome="Moradia",
        tipo="despesa",
        icone="🏠",
        cor="azul",
    ),
    "transporte": Categoria(
        id="transporte",
        nome="Transporte",
        tipo="despesa",
        icone="🚗",
        cor="laranja",
    ),
    "saude": Categoria(
        id="saude",
        nome="Saúde",
        tipo="despesa",
        icone="💊",
        cor="roxo",
    ),
    "educacao": Categoria(
        id="educacao",
        nome="Educação",
        tipo="despesa",
        icone="📚",
        cor="cinza",
    ),
    "lazer": Categoria(
        id="lazer",
        nome="Lazer",
        tipo="despesa",
        icone="🎮",
        cor="amarelo",
    ),
    "servicos": Categoria(
        id="servicos",
        nome="Serviços",
        tipo="despesa",
        icone="📱",
        cor="marrom",
    ),
    "vestuario": Categoria(
        id="vestuario",
        nome="Vestuário",
        tipo="despesa",
        icone="👕",
        cor="rosa",
    ),
    "outros": Categoria(
        id="outros",
        nome="Outros",
        tipo="despesa",
        icone="📦",
        cor="cinza",
    ),
    # Receitas
    "salario": Categoria(
        id="salario",
        nome="Salário",
        tipo="receita",
        icone="💰",
        cor="verde",
    ),
    "freelance": Categoria(
        id="freelance",
        nome="Freelance / Bicos",
        tipo="receita",
        icone="💻",
        cor="verde",
    ),
    "investimentos": Categoria(
        id="investimentos",
        nome="Investimentos",
        tipo="receita",
        icone="📈",
        cor="verde",
    ),
    "presentes": Categoria(
        id="presentes",
        nome="Presentes Recebidos",
        tipo="receita",
        icone="🎁",
        cor="verde",
    ),
    "outros_receitas": Categoria(
        id="outros_receitas",
        nome="Outras Receitas",
        tipo="receita",
        icone="💵",
        cor="verde",
    ),
}


def obter_categorias(tipo=None):
    """Retorna categorias filtradas por tipo (receita/despesa) ou todas."""
    if tipo:
        return {k: v for k, v in CATEGORIAS_PADRAO.items() if v.tipo == tipo}
    return CATEGORIAS_PADRAO

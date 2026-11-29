#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Modelos de dados do sistema de finanças pessoais."""

from dataclasses import dataclass, field, asdict
from datetime import datetime
from typing import Optional, List
import uuid


@dataclass
class Transacao:
    """Uma movimentação financeira (receita ou despesa)."""

    id: str
    tipo: str  # 'receita' ou 'despesa'
    valor: float
    categoria: str
    descricao: str
    data: str  # ISO format YYYY-MM-DD
    usuario_id: str = "default"

    def __post_init__(self):
        if not self.id:
            self.id = str(uuid.uuid4())
        if not self.data:
            self.data = datetime.now().strftime("%Y-%m-%d")

    def to_dict(self) -> dict:
        return asdict(self)

    @classmethod
    def from_dict(cls, dados: dict) -> "Transacao":
        return cls(**dados)


@dataclass
class CategoriaModel:
    """Categoria de transação personalizada pelo usuário."""

    id: str
    nome: str
    tipo: str  # 'receita' ou 'despesa'
    icone: str = "📦"
    cor: str = "cinza"

    def to_dict(self) -> dict:
        return asdict(self)

    @classmethod
    def from_dict(cls, dados: dict) -> "CategoriaModel":
        return cls(**dados)


@dataclass
class Meta:
    """Meta de economia ou gasto."""

    id: str
    nome: str
    valor_alvo: float
    valor_atual: float = 0.0
    prazo: Optional[str] = None  # YYYY-MM-DD
    categoria: Optional[str] = None
    concluida: bool = False

    def __post_init__(self):
        if not self.id:
            self.id = str(uuid.uuid4())

    @property
    def percentual(self) -> float:
        if self.valor_alvo == 0:
            return 0.0
        return min(100.0, (self.valor_atual / self.valor_alvo) * 100)

    def to_dict(self) -> dict:
        return asdict(self)

    @classmethod
    def from_dict(cls, dados: dict) -> "Meta":
        return cls(**dados)


@dataclass
class Usuario:
    """Usuário do sistema."""

    id: str
    nome: str
    moeda: str = "BRL"
    saldo_inicial: float = 0.0
    criado_em: str = field(default_factory=lambda: datetime.now().strftime("%Y-%m-%d"))

    def to_dict(self) -> dict:
        return asdict(self)

    @classmethod
    def from_dict(cls, dados: dict) -> "Usuario":
        return cls(**dados)


@dataclass
class EstadoSistema:
    """Estado completo do sistema para persistência."""

    usuario: Usuario
    transacoes: List[Transacao] = field(default_factory=list)
    categorias: List[CategoriaModel] = field(default_factory=list)
    metas: List[Meta] = field(default_factory=list)

    def to_dict(self) -> dict:
        return {
            "usuario": self.usuario.to_dict(),
            "transacoes": [t.to_dict() for t in self.transacoes],
            "categorias": [c.to_dict() for c in self.categorias],
            "metas": [m.to_dict() for m in self.metas],
        }

    @classmethod
    def from_dict(cls, dados: dict) -> "EstadoSistema":
        return cls(
            usuario=Usuario.from_dict(dados["usuario"]),
            transacoes=[Transacao.from_dict(t) for t in dados.get("transacoes", [])],
            categorias=[CategoriaModel.from_dict(c) for c in dados.get("categorias", [])],
            metas=[Meta.from_dict(m) for m in dados.get("metas", [])],
        )

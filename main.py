#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Abyssal Crawler - Dungeon Crawler em texto para terminal (CLI)."""

import sys
import os

# Adiciona o diretório atual ao path para imports funcionarem
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from engine import GameEngine


def main():
    try:
        engine = GameEngine()
        engine.run()
    except KeyboardInterrupt:
        print("\n\nJogo interrompido pelo usuário. Até a próxima!\n")
        sys.exit(0)
    except Exception as e:
        print(f"\nErro inesperado: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)


if __name__ == "__main__":
    main()

# Abyssal Crawler

Um dungeon crawler de texto (CLI) escrito em Python puro. Desça 10 andares de uma masmorra gerada proceduralmente, lute contra inimigos, colete itens, suba de nível e derrote o Guardião do Abismo.

## Como jogar

```bash
# Instale as dependências (opcional, o jogo roda em Python puro)
pip install -r requirements.txt

# Execute
python main.py
```

## Comandos

| Comando | Descrição |
|---------|-----------|
| `mover <norte\|sul\|leste\|oeste>` | Move o personagem |
| `atacar` | Ataca o inimigo na sala atual |
| `pegar <item>` | Pega um item do chão |
| `usar <item>` | Usa poção ou pergaminho |
| `equipar <item>` | Equipa arma ou armadura |
| `inventario` | Mostra itens e ouro |
| `status` | Ficha do personagem |
| `mapa` | Mapa da área explorada |
| `salvar` | Salva a partida |
| `carregar` | Carrega uma partida salva |
| `ajuda` | Lista todos os comandos |
| `sair` | Encerra o jogo |

## Recursos

- Mapas gerados proceduralmente a cada andar
- 8 tipos de inimigos com escalonamento por dificuldade
- 10 tipos de itens (poções, armas, armaduras, feitiços)
- Sistema de XP, níveis e vida máxima
- Combate por turnos com dano variável
- Salas especiais (tesouro, altar, biblioteca, cela)
- Salvamento automático em JSON
- Interface completa no terminal com mapa ASCII e cores

## Estrutura

```
main.py          - Ponto de entrada
engine.py        - Loop do jogo, combate, movimento
world.py         - Geração procedural de mapas
entities.py      - Jogador, inimigos, itens
ui.py            - Interface de terminal
save.py          - Salvar/carregar partidas
data.py          - Definições de inimigos, itens, salas
```

Licença: MIT

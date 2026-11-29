# Gerenciador de Finanças Pessoais

Software de linha de comando (CLI) para ajudar pessoas a controlar receitas, despesas, orçamento e metas de economia.

## Funcionalidades

- ✅ Adicionar receitas e despesas com categoria e data
- ✅ Listar e filtrar transações
- ✅ Saldo atual e saldo por categoria
- ✅ Relatório mensal (últimos 6 meses)
- ✅ Metas de economia com acompanhamento de progresso
- ✅ Categorias personalizáveis
- ✅ Exportação de transações para CSV
- ✅ Resumo geral das finanças
- ✅ Persistência automática em JSON
- ✅ Sem dependências externas (roda com Python padrão)

## Como usar

```bash
# Clone o repositório
git clone https://github.com/SEU_USUARIO/SEU_REPO.git
cd SEU_REPO

# Execute
python main.py
```

## Comandos principais

| Opção | Descrição |
|-------|-----------|
| 1 | Adicionar receita |
| 2 | Adicionar despesa |
| 3 | Listar transações |
| 4 | Relatórios (categoria e mensal) |
| 5 | Gerenciar metas |
| 6 | Gerenciar categorias |
| 7 | Exportar para CSV |
| 8 | Resumo geral |
| 0 | Sair |

## Exemplo de uso

1. Escolha "1" para adicionar uma receita de salário
2. Escolha "2" para adicionar despesas de alimentação, moradia, transporte
3. Escolha "4" para ver quanto gastou por categoria
4. Escolha "5" para criar uma meta de "Viagem de férias" com valor alvo
5. Escolha "7" para exportar todas as transações para CSV e abrir no Excel

## Estrutura do projeto

- `main.py` — Ponto de entrada
- `cli.py` — Interface de linha de comando
- `finance_manager.py` — Lógica de negócio
- `models.py` — Modelos de dados (Transação, Categoria, Meta, Usuário)
- `storage.py` — Persistência em JSON e exportação CSV
- `data.py` — Categorias padrão
- `requirements.txt` — Dependências (nenhuma obrigatória)
- `README.md` — Este arquivo

## Licença

MIT

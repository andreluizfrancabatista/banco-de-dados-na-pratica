#!/usr/bin/env python3
"""Executa um comando SQL num banco novo, criado a partir do script inicial do jogo.

Uso: python3 executar_sql.py <script-inicial.sql>  (o comando chega pela entrada padrão)

Saída (JSON): {"colunas": [...], "linhas": [[...]], "erro": "...", "alteradas": n}

O filtro comum/filtros/blocos.lua chama este script para gerar o bloco "Resultado".
Cada exemplo roda num banco recém-criado, por isso os exemplos do livro não dependem
uns dos outros nem do progresso do leitor no jogo.

Se o comando tiver mais de uma instrução, todas são executadas e o resultado mostrado
é o da última (útil para mostrar um UPDATE seguido do SELECT que confere a alteração).
"""
import json
import sqlite3
import sys


def dividir(sql):
    """Divide o texto em instruções completas, respeitando strings com ponto e vírgula."""
    partes, atual = [], ""
    for linha in sql.splitlines(keepends=True):
        atual += linha
        if sqlite3.complete_statement(atual):
            partes.append(atual.strip())
            atual = ""
    if atual.strip():
        partes.append(atual.strip())
    return [p for p in partes if p]


def main():
    with open(sys.argv[1], encoding="utf-8") as f:
        inicial = f.read()
    sql = sys.stdin.read()
    db = sqlite3.connect(":memory:")
    db.executescript(inicial)
    saida = {"colunas": [], "linhas": [], "erro": None, "alteradas": None, "comando": None}
    try:
        for instrucao in dividir(sql):
            cur = db.execute(instrucao)
            if cur.description:
                saida["colunas"] = [d[0] for d in cur.description]
                saida["linhas"] = [["NULL" if v is None else str(v) for v in l] for l in cur.fetchall()]
                saida["alteradas"] = None
            else:
                saida["colunas"], saida["linhas"] = [], []
                saida["alteradas"] = cur.rowcount
                saida["comando"] = instrucao.split(None, 1)[0].upper()
    except sqlite3.Error as e:
        saida["erro"] = str(e)
    saida = {k: v for k, v in saida.items() if v is not None}  # sem null no JSON
    json.dump(saida, sys.stdout, ensure_ascii=False)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Recorta o rosto de cada personagem a partir dos sprites do jogo.

Uso: python3 comum/ferramentas/retratos.py consultas-sql/retratos.json /caminho/do/jogo/public/assets/sprites

Cada retrato é um quadrado (centro e lado em pixels do sprite original), salvo como PNG
transparente com o tamanho indicado. Os sprites do jogo não são alterados.
"""
import json
import pathlib
import sys

from PIL import Image


def main():
    cfg_path = pathlib.Path(sys.argv[1])
    origem = pathlib.Path(sys.argv[2])
    cfg = json.loads(cfg_path.read_text(encoding="utf-8"))
    saida = cfg_path.parent / cfg["saida"]
    saida.mkdir(parents=True, exist_ok=True)
    n = cfg["tamanho"]
    for nome, r in cfg["retratos"].items():
        im = Image.open(origem / r["arquivo"]).convert("RGBA")
        cx, cy = r["centro"]
        lado = r["lado"]
        caixa = (cx - lado // 2, cy - lado // 2, cx + lado // 2, cy + lado // 2)
        quadro = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
        recorte = im.crop((max(caixa[0], 0), max(caixa[1], 0), min(caixa[2], im.width), min(caixa[3], im.height)))
        quadro.paste(recorte, (max(-caixa[0], 0), max(-caixa[1], 0)), recorte)
        quadro.resize((n, n), Image.LANCZOS).save(saida / f"{nome}.png")
        print("ok", nome)


if __name__ == "__main__":
    main()

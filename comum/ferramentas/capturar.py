#!/usr/bin/env python3
"""Captura telas de um jogo da série com tamanho e recorte fixos.

Uso:
  python3 comum/ferramentas/capturar.py consultas-sql/capturas.json /caminho/do/jogo/public

O jogo é servido localmente (nada é enviado para o site) e aberto no Chromium headless.
Cada captura da lista do JSON tem:
  arquivo   nome do PNG de saída (na pasta "saida" do JSON)
  url       caminho relativo dentro do jogo, por exemplo "?missao=7"
  espera    seletor CSS que precisa estar visível antes da captura (opcional)
  acoes     lista de passos antes da captura (opcional):
            {"clicar": "seletor"} | {"digitar": ["seletor", "texto"]} | {"tecla": "Enter"} | {"pausa": ms}
  recorte   {"seletor": "..."} para capturar só um elemento (opcional; sem ele, a janela inteira)
  pagina_inteira  true para capturar a página toda, além da altura da janela (opcional)

Opções globais do JSON: largura, altura, escala (densidade de pixels), css (estilos extras
injetados na página, por exemplo para esconder a faixa do modo de teste) e substituir
(pares [de, para] aplicados aos arquivos .js servidos, sem alterar o repositório do jogo).
"""
import functools
import http.server
import json
import pathlib
import socketserver
import sys
import threading

from playwright.sync_api import sync_playwright


def servir(raiz):
    class Silencioso(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def handle(self):
            try:
                super().handle()
            except (BrokenPipeError, ConnectionResetError):
                pass

    handler = functools.partial(Silencioso, directory=str(raiz))
    socketserver.ThreadingTCPServer.daemon_threads = True
    srv = socketserver.ThreadingTCPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, f"http://127.0.0.1:{srv.server_address[1]}/"


def main():
    config_path = pathlib.Path(sys.argv[1])
    raiz = pathlib.Path(sys.argv[2])
    cfg = json.loads(config_path.read_text(encoding="utf-8"))
    saida = config_path.parent / cfg["saida"]
    saida.mkdir(parents=True, exist_ok=True)
    srv, base = servir(raiz)
    trocas = cfg.get("substituir", [])
    try:
        with sync_playwright() as p:
            nav = p.chromium.launch()
            ctx = nav.new_context(viewport={"width": cfg["largura"], "height": cfg["altura"]},
                                  device_scale_factor=cfg.get("escala", 2), locale="pt-BR")

            def reescrever(route):
                resp = route.fetch()
                corpo = resp.text()
                for de, para in trocas:
                    corpo = corpo.replace(de, para)
                route.fulfill(response=resp, body=corpo)

            if trocas:
                ctx.route("**/*.js", reescrever)
            # bloqueia estatísticas externas
            ctx.route("**/stats.*/**", lambda r: r.abort())
            for item in cfg["capturas"]:
                pg = ctx.new_page()
                pg.goto(base + item.get("url", ""), wait_until="load")
                try:
                    pg.wait_for_load_state("networkidle", timeout=8000)
                except Exception:
                    pass  # telas com animação contínua nunca ficam "ociosas"
                if cfg.get("css"):
                    pg.add_style_tag(content=cfg["css"])
                if item.get("espera"):
                    pg.wait_for_selector(item["espera"], state="visible")
                for a in item.get("acoes", []):
                    if "clicar" in a:
                        pg.click(a["clicar"])
                    elif "digitar" in a:
                        pg.fill(a["digitar"][0], a["digitar"][1])
                    elif "tecla" in a:
                        pg.keyboard.press(a["tecla"])
                    elif "pausa" in a:
                        pg.wait_for_timeout(a["pausa"])
                pg.wait_for_timeout(item.get("pausa_final", 600))
                destino = saida / item["arquivo"]
                if item.get("recorte"):
                    pg.locator(item["recorte"]["seletor"]).first.screenshot(path=str(destino))
                else:
                    pg.screenshot(path=str(destino), full_page=item.get("pagina_inteira", False))
                print("ok", destino.name)
                pg.close()
            nav.close()
    finally:
        srv.shutdown()


if __name__ == "__main__":
    main()

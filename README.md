# Banco de Dados na prática

Série de livros didáticos de Banco de Dados para o ensino técnico em Informática, integrada a jogos educacionais.
Cada volume é independente e acompanha um jogo: o livro traz a teoria, o jogo põe em prática e verifica o que foi aprendido.

| Volume | Jogo | Pasta | Situação |
|---|---|---|---|
| Consultas SQL | [SQL Planet](https://andrebatista.dev.br/sql-planet/) | `consultas-sql/` | texto pronto; ISBN 978-65-02-58731-7; DOI 10.5281/zenodo.25112312 (reservado); aguardando ficha catalográfica |
| Normalização | [Normaliza Aí](https://andrebatista.dev.br/normaliza-ai/) (história do engenheiro) | `normalizacao/` | planejado |

Autor: André Luiz França Batista. Ituiutaba, 2027. Licença: [CC BY-NC-SA 4.0](LICENSE.md).

Para editar textos, ajustar a posição dos blocos e gerar o PDF, veja o [Guia de edição](GUIA-DE-EDICAO.md).

## Organização

```
comum/                  estrutura compartilhada pela série
  filtros/blocos.lua    blocos especiais (dica, erro comum, pare e pense, exercício, missão, IA na prática, resultado)
  tex/blocos-base.tex   estrutura LaTeX dos blocos (as cores vêm do tema de cada volume)
  ferramentas/          executar_sql.py (gera os resultados) e capturar.py (capturas de tela dos jogos)
  fontes/               fontes usadas (Source Serif 4, Source Sans 3, JetBrains Mono; todas OFL)
consultas-sql/          volume Consultas SQL
  _quarto.yml           configuração do livro (A4, PDF)
  tema.tex              visual do volume (paleta e fontes do SQL Planet)
  kalyx.theme           cores do código SQL
  capitulos/            texto, um arquivo por capítulo
  dados/kalyx.sql       banco inicial do SQL Planet, usado para gerar os blocos "Resultado"
  capturas.json         lista de capturas de tela do jogo
  figuras/capturas/     capturas geradas
normalizacao/           volume Normalização (a fazer)
```

## Como gerar o PDF

Requisitos: [Quarto](https://quarto.org) 1.6 ou mais novo, TeX Live com XeLaTeX e hifenização em português,
Python 3 e a fonte DejaVu Sans instalada no sistema (usada nos símbolos dos blocos).
As demais fontes são carregadas direto de `comum/fontes/`, sem instalação.

```
quarto render consultas-sql
```

O PDF sai em `consultas-sql/_livro/consultas-sql.pdf`.

## Blocos especiais

No texto em Markdown:

```
::: dica
::: erro-comum
::: {.pare-e-pense momento="antes"}     (antes | durante | depois, do Ciclo Reflexivo de Programação)
::: {.exercicio nivel="2"}              (1 a 3 estrelas; numeração automática por capítulo)
::: {.missao missoes="Missões 1 a 6"}
::: ia
::: abertura                            (abertura narrativa do capítulo)
::: {.resposta exercicio="2.1"}         (gabarito)
```

Código com resultado gerado automaticamente (o comando roda num banco novo, igual ao do início do jogo):

````
```{.sql .resultado}
SELECT nome FROM habitante WHERE especie = 'robo';
```
````

Use `linhas="5"` para mostrar só as primeiras linhas. Comandos com erro mostram a mensagem do banco.

## Capturas de tela

```
python3 comum/ferramentas/capturar.py consultas-sql/capturas.json /caminho/para/sql-planet/public
```

Requer `pip install playwright` e `playwright install chromium`. O jogo é servido localmente e aberto no modo de teste
(`?missao=N`); nada é alterado no repositório do jogo.

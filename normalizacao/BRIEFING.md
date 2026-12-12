# Briefing: volume "Banco de Dados na prática: Normalização"

Cole este arquivo no início de uma nova conversa. Ele resume tudo o que foi decidido na série até o fim do volume "Consultas SQL" (dezembro de 2026), para que o volume de Normalização siga o mesmo padrão sem precisar repetir as conversas.

## 1. Contexto

Sou André Luiz França Batista, professor do IFTM, campus Ituiutaba. Estou escrevendo a série de livros didáticos **Banco de Dados na prática**, em que cada volume acompanha um jogo educacional web feito por mim. O livro traz a teoria; o jogo coloca em prática e verifica o que o aluno aprendeu.

- Volume 1, pronto: **Consultas SQL**, com o jogo SQL Planet (<https://andrebatista.dev.br/sql-planet/>).
- Volume 2, a fazer: **Normalização**, com o jogo Normaliza Aí (<https://andrebatista.dev.br/normaliza-ai/>).
- Volume futuro, sem data: modelagem conceitual e DDL, quando existir um jogo para isso.

## 2. Repositórios

- Livro: `andreluizfrancabatista/banco-de-dados-na-pratica` (público). Um repositório para a série, uma pasta por volume. O volume 2 vai em `normalizacao/`.
- Jogo: `andreluizfrancabatista/normaliza-ai` (público). Leia o código, as fases (`public/fases/`), os textos (`public/i18n/pt-BR.json`) e o CSS antes de propor qualquer coisa.
- Jogo do volume 1, para referência do universo: `andreluizfrancabatista/sql-planet`.

Antes de editar, faça `git pull`; ao terminar, `git push`. Eu também edito o repositório.

## 3. Decisões que valem para toda a série

**Público e tom**
- Estudantes do ensino técnico integrado ao ensino médio em Informática, nível básico, sem excluir o ensino superior.
- Não pressupõe nenhum conhecimento prévio.
- Volumes independentes: os conceitos básicos (banco de dados, tabela, linha, coluna, chaves, NULL) aparecem de forma resumida no início de cada volume.
- Só português.

**Formato e produção**
- Quarto, PDF em A4, digital (não será impresso), sem versão web.
- Licença CC BY-NC-SA 4.0. Edição: Ituiutaba, 2027; projeto gráfico, diagramação e capa: André L. F. Batista; ISBN pela CBL e DOI no Zenodo para cada volume.
- Capa feita por mim no Canva (`capa.pdf`); Claude gera o prompt para o Canva.
- A referência do meu artigo sobre o Ciclo Reflexivo de Programação (CRP), que será publicado na RBECT, ainda não saiu. Ela fica na linha `referencia-crp` do `_quarto.yml` e vira nota de rodapé automática em cada citação `[(BATISTA, 2027)]{.crp}`.

**Estrutura comum (já existe em `comum/`)**
- `comum/filtros/blocos.lua`: blocos especiais. A sintaxe está no `GUIA-DE-EDICAO.md` da raiz do repositório.
  - Blocos: dica, erro-comum, pare-e-pense (momento antes/durante/depois, do CRP), exercício (nível de 1 a 3 estrelas, numeração automática por capítulo), missão no jogo, IA na prática, abertura narrativa, resposta (gabarito), dados (tabela toda em fonte de código), larguras (larguras das colunas de um quadro).
- Resultados de SQL gerados automaticamente com ```` ```{.sql .resultado} ````, executando o comando num banco criado pelo script indicado em `banco-inicial` no `_quarto.yml`. Nunca se digita um resultado à mão.
- `comum/tex/blocos-base.tex`: aparência estrutural dos blocos. As cores vêm do `tema.tex` de cada volume.
- `comum/ferramentas/capturar.py`: capturas de tela automatizadas do jogo, com Playwright, servindo o jogo localmente, sem alterar o repositório do jogo. Cada volume tem o seu `capturas.json`.
- `comum/ferramentas/retratos.py`: recorte dos rostos dos personagens a partir dos sprites do jogo, para os cartões de personagens.
- Fontes em `comum/fontes/`: **Source Serif 4** (texto), **Source Sans 3** (títulos e rótulos), **JetBrains Mono** (código, com ligaduras desligadas).

**Regras de diagramação e texto**
- Nunca usar travessão; usar hífen ou reescrever a frase.
- Sem hifenização em todo o livro.
- Legendas de figuras e tabelas curtas, só descritivas. Explicações vão para o parágrafo antes ou depois da figura.
- Blocos, caixas de código, resultados e quadros não quebram de página.
- Quadros com linhas alternadas em cor clara (zebra); tabelas de dados do banco sem zebra, inteiras em fonte de código.
- Apêndices aparecem como "Apêndice A", e não "Capítulo A".
- Glossário no formato "**Termo**: definição."
- Valores gravados no banco sem acento.
- Figuras desenhadas com TikZ, no estilo da Figura 1.1 e da Figura 6.1 do volume 1.

**Estrutura de cada capítulo**
1. Abertura narrativa curta.
2. Objetivos.
3. Conteúdo, com exemplos, dicas, erros comuns e Pare e pense.
4. IA na prática (no máximo um bloco).
5. Exercícios.
6. Missão no jogo.
7. Resumo.

Exercícios:
- O gabarito fica no Apêndice C.
- Os exemplos e os exercícios não repetem as soluções das fases do jogo.

**Partes do livro**
- Pré-textuais.
- Apresentação.
- Como usar este livro, com a seção "Para o professor".
- Convenções usadas neste livro.
- Página do universo, com os cartões de personagens em 4 colunas e 2 linhas.
- Capítulos.
- Apêndices: referência rápida, erros comuns, gabarito e glossário.
- Não há seção de referências no fim; a referência do CRP vai em nota de rodapé.
- Não haverá material do professor à parte.

**Processo de escrita**
1. Primeiro, o mapa e o sumário esquemático, aprovados antes de qualquer prosa.
2. Depois, um capítulo por vez: escrever, gerar o PDF, conferir visualmente e enviar.
3. Sempre um PDF único do volume inteiro.
4. Os ajustes finos de posição eu mesmo faço, seguindo o `GUIA-DE-EDICAO.md`.

## 4. O que já foi decidido para o volume de Normalização

- Título: **Banco de Dados na prática: Normalização**.
- A narrativa segue a **história do engenheiro** do Normaliza Aí (colônia Vega-3, com a IA ORBI). A **história do detetive é extra** e não entra na narrativa do livro.
- O visual segue o estilo do Normaliza Aí (paleta e ícones do jogo), sem misturar com o estilo do SQL Planet. A estrutura dos blocos é a mesma da série.
- Os capítulos acompanham as fases do jogo: 10 fases mais uma fase bônus (FNBC), de 1FN a 3FN.
- Abordagem: o projeto **bottom-up**, que parte de dados já existentes e chega às tabelas pela normalização, em contraste com o top-down (modelo conceitual primeiro). A Apresentação do volume 1 já explica isso.
- O universo é compartilhado com o volume 1. No jogo do engenheiro, a Vega-3 compra suprimentos da "Vale Cristal Ltda" e da "Kalyx Peças". O volume 1 termina (Capítulo 9) com um gancho: Ravi Castelo, que era minerador nas Dunas de Prata, em Kalyx, aparece na Vega-3. No SQL Planet, Ravi Castelo é só uma linha da tabela `habitante`, sem gênero definido no texto; no Normaliza Aí, Ravi é homem. Não alterar os jogos.

## 5. Pontos a resolver no início da nova conversa

1. **Voz narrativa.** No volume 1, o leitor é "você", o astronauta. No Normaliza Aí, o protagonista da história do engenheiro se chama Ravi. O leitor é "você", acompanhando Ravi, ou é o próprio Ravi? Conferir também se o texto do Capítulo 9 do volume 1 ("Quem pede ajuda é Ravi, um engenheiro") combina com o jogo.
2. **Mapa de capítulos.** Agrupar as 11 fases em capítulos (anomalias, 1FN, dependências funcionais, 2FN, 3FN, desafio integrado, FNBC como extra, além de um capítulo de conceitos básicos e um de ponte para o SQL).
3. **Resultados automáticos.** Decidir como usar o executor de SQL neste volume. Por exemplo: mostrar as anomalias com consultas e alterações reais numa tabela não normalizada, e os `CREATE TABLE` gerados ao final de cada fase.
4. **Paleta exata.** O CSS do jogo tem mais de um conjunto de cores. Identificar qual é o da história do engenheiro.
5. **Capturas.** O jogo tem modo de teste (`?fase=engenheiro-06`) e uma faixa "modo de teste", que deve ser escondida via CSS no `capturas.json`.
6. **Página do universo.** Cartões de personagens (Ravi, ORBI e outros) com recortes dos sprites do jogo.

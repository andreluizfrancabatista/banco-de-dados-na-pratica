# Guia de edição

Como alterar os textos, ajustar a posição dos blocos e gerar um novo PDF do livro.

O livro é um único PDF, gerado a partir de vários arquivos de texto (um por capítulo).
Você nunca edita o PDF: edita os arquivos `.qmd` e manda o Quarto gerar o PDF de novo.

## 1. Instalar (uma vez só)

1. **Git**: <https://git-scm.com>
2. **Quarto** (1.6 ou mais novo): <https://quarto.org/docs/get-started/>
3. **LaTeX**: no terminal, rode `quarto install tinytex`. Na primeira vez que gerar o PDF, o Quarto baixa sozinho os pacotes que faltarem (demora alguns minutos só na primeira vez).
4. **Python 3**: <https://www.python.org> (no Windows, marque "Add Python to PATH" na instalação). Ele gera os blocos "Resultado".
5. **Fonte DejaVu Sans** (símbolos dos blocos). No Linux já vem instalada; no Windows e no macOS, baixe em <https://dejavu-fonts.github.io> e instale. As demais fontes já estão no repositório.
6. **Editor**: recomendo o VS Code com a extensão "Quarto". Ele mostra os arquivos com cores e tem um botão para gerar o PDF.

Depois, baixe o repositório:

```
git clone https://github.com/andreluizfrancabatista/banco-de-dados-na-pratica
```

## 2. Gerar o PDF

No terminal, dentro da pasta `banco-de-dados-na-pratica`:

```
quarto render consultas-sql
```

O PDF sai em `consultas-sql/_livro/consultas-sql.pdf`. Leva cerca de um minuto.

No VS Code: abra a pasta `consultas-sql`, abra qualquer arquivo `.qmd` e use o comando "Quarto: Render Project".

## 3. Onde está cada coisa

```
consultas-sql/
  _quarto.yml               ordem dos capítulos, fontes, margens, título
  index.qmd                 Apresentação
  capitulos/
    como-usar.qmd           Como usar este livro
    convencoes.qmd          Convenções usadas neste livro
    universo-kalyx.qmd      O universo de Kalyx
    01-antes-da-queda.qmd   Capítulo 1
    02-a-queda.qmd          Capítulo 2
    ...                     (um arquivo por capítulo)
    a-referencia-rapida.qmd Apêndice A
    c-gabarito.qmd          Apêndice C (respostas dos exercícios)
  pre-textuais.tex          folha de rosto e verso (licença, ficha)
  tema.tex                  cores e estilos do volume
  figuras/capturas/         capturas de tela do jogo
  figuras/personagens/      retratos dos personagens
```

## 4. Editar o texto

Os arquivos `.qmd` são texto simples em Markdown:

```
# Título do capítulo
## Seção
### Subseção

Um parágrafo. Uma linha em branco separa parágrafos.
**negrito**, *itálico*, `codigo_no_meio_do_texto`

- item de lista
- outro item
```

Regras do livro: sem travessões (use hífen ou reescreva a frase); valores do banco sem acento (`'robo'`, `'amigavel'`).

## 5. Os blocos

Cada bloco começa com `:::` e termina com `:::`. O conteúdo fica entre as duas linhas.

```
::: dica
Texto da dica.
:::

::: erro-comum
Texto do erro comum.
:::

::: {.pare-e-pense momento="antes"}
Texto. O momento pode ser antes, durante ou depois.
:::

::: {.exercicio nivel="2"}
Enunciado. Nível de 1 a 3 estrelas. A numeração (2.3, 2.4...) é automática.
:::

::: {.missao missoes="Missões 1 a 6"}
Texto da missão.
:::

::: ia
Texto do bloco IA na prática.
:::

::: abertura
Texto da abertura narrativa do capítulo.
:::
```

No gabarito (`c-gabarito.qmd`), cada resposta usa `::: {.resposta exercicio="2.3"}`. Se você inserir ou apagar um exercício, a numeração dos seguintes muda: atualize o gabarito.

### Código SQL e resultado

````
```sql
SELECT nome FROM habitante;
```
````

Mostra só o código. Para mostrar também o resultado, gerado automaticamente executando o comando no banco do jogo:

````
```{.sql .resultado}
SELECT nome FROM habitante WHERE especie = 'robo';
```
````

Opção `linhas`: mostra só as primeiras linhas do resultado. É o jeito mais fácil de encurtar um bloco que não cabe na página.

````
```{.sql .resultado linhas="5"}
SELECT * FROM item;
```
````

Nunca digite um resultado à mão: mude o comando, e o resultado se atualiza sozinho.

### Esquemas e dependências funcionais (volume Normalização)

Um esquema é escrito em fonte de código com a classe `.esquema`. Um `#` antes do atributo marca a chave
primária (sublinhada, com o ícone de chave dourada); um `&` marca a chave estrangeira (ícone verde-água):

```
`ferramenta(#cod_ferramenta, num_serie, nome, &cod_armario)`{.esquema}
```

Uma dependência funcional usa a classe `.df`, e a seta `->` vira →:

```
`cod_ferramenta -> nome, cod_armario`{.df}
```

### Definições (volume Normalização)

Um parágrafo começado por `>` vira uma caixa clara com barra verde-água, usada para as definições
das formas normais:

```
> Uma tabela está na **1FN** quando cada célula guarda um único valor atômico.
```

### Tabelas de dados largas

Uma tabela de dados (bloco `::: dados`) pode ser centralizada e ter a letra reduzida, quando não cabe:

```
::: {.dados alinhamento="centro" fonte="footnotesize"}
```

### Imagens

```
![Legenda da figura.](../figuras/capturas/modo-livre.png){width=100%}
```

Diminua `width` (por exemplo, `80%`) para a imagem ocupar menos espaço.

### Citação do artigo do CRP

Escreva `[(BATISTA, 2027)]{.crp}` no ponto da citação. O livro cria sozinho a nota de rodapé com a referência completa, que fica num lugar só: a linha `referencia-crp` do `_quarto.yml`. Quando o artigo for publicado, basta atualizar essa linha.

## 6. Ajustar a posição dos blocos

O PDF é diagramado automaticamente: o texto flui de página em página, e cada bloco fica onde aparece no arquivo. Quando um bloco não cabe no fim da página, ele vai inteiro para a página seguinte, deixando um espaço em branco. Para controlar isso, você tem estas ferramentas, todas escritas direto no arquivo `.qmd`, no ponto em que devem agir:

**Mudar a ordem.** Recorte o bloco e cole antes ou depois de outro parágrafo. É o ajuste mais comum: um parágrafo curto que vem depois do bloco pode ir para antes dele e preencher o espaço em branco.

**Forçar uma nova página:**

````
```{=latex}
\newpage
```
````

**Manter um trecho junto** (só começa o trecho se houver pelo menos 60 mm livres na página; senão, pula para a próxima):

````
```{=latex}
\Needspace{60mm}
```
````

**Ganhar ou perder um pouco de espaço vertical** (valores negativos aproximam):

````
```{=latex}
\vspace{-3mm}
```
````

**Encurtar um resultado:** `linhas="4"` no bloco de código.

**Diminuir uma imagem:** `{width=80%}`.

**Encurtar o texto** de uma abertura, dica ou parágrafo. Muitas vezes, cortar uma frase resolve.

Dica de trabalho: deixe os ajustes de posição para o fim, quando o texto do volume estiver pronto. Qualquer mudança de texto num capítulo empurra tudo o que vem depois, e um ajuste feito cedo demais precisa ser refeito.

## 7. Salvar no GitHub

Depois de editar e conferir o PDF:

```
git add -A
git commit -m "Descreva o que mudou"
git push
```

Antes de começar a editar, sempre traga as últimas mudanças:

```
git pull
```

Quando você e o Claude trabalham no mesmo repositório, combine assim: antes de você editar, `git pull`; quando terminar, `git push` e avise. O Claude também faz `git pull` antes de escrever e `git push` ao terminar. Se os dois mexerem no mesmo trecho ao mesmo tempo, o Git avisa que há um conflito.

## 8. Problemas comuns

- **Erro "python3 not found"**: instale o Python e confira se ele está no PATH.
- **Erro de fonte "DejaVu Sans not found"**: instale a fonte DejaVu Sans.
- **Erro com "LaTeX" ou "tlmgr"** na primeira vez: rode `quarto install tinytex` de novo e gere outra vez.
- **Um bloco "Resultado" mostra "Falha ao gerar o resultado"**: o Python não rodou. Veja o primeiro item.
- **Um bloco "Mensagem do banco" aparece onde você esperava um resultado**: o comando SQL tem um erro. Corrija o comando.

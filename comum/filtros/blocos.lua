--[[
Blocos especiais da série "Banco de Dados na prática".

No texto (Markdown do Quarto):

  ::: dica                              Dica
  ::: erro-comum                        Erro comum
  ::: {.pare-e-pense momento="antes"}   Pare e pense (antes | durante | depois), do Ciclo Reflexivo de Programação
  ::: {.exercicio nivel="2"}            Exercício com nível de 1 a 3 (numerado por capítulo)
  ::: {.missao missoes="1 a 6"}         Missão no jogo
  ::: ia                                IA na prática
  ::: abertura                          Abertura narrativa do capítulo
  ::: dados                             Tabela com dados do banco, toda na fonte de código
  ::: {.larguras valores="18,32,50"}    Larguras relativas (%) das colunas da tabela dentro do bloco
  ::: {.resposta exercicio="2.1"}       Resposta no gabarito (apêndice)

  ```sql                                só o código
  ```{.sql .resultado}                  código + resultado gerado executando o comando
  ```{.sql .resultado linhas="5"}       mostra no máximo 5 linhas do resultado

O resultado é calculado na hora da renderização: o comando roda num banco novo, criado
pelo script indicado em `banco-inicial` no _quarto.yml do volume (o mesmo banco do jogo).
Assim o livro nunca mostra um resultado inventado ou desatualizado.

A aparência de cada bloco (cores, fontes) é definida no tema de cada volume;
a estrutura (nomes, ordem, rótulos) é a mesma em toda a série.
]]

local banco_inicial = nil

local function latex(s) return pandoc.RawBlock("latex", s) end

local function escapar(s)
  s = s:gsub("\\", "\\textbackslash{}")
  s = s:gsub("([%%&#_%$%{%}])", "\\%1")
  s = s:gsub("%^", "\\^{}")
  s = s:gsub("~", "\\textasciitilde{}")
  return s
end

local function caminho_projeto(rel)
  local base = (quarto.project and quarto.project.directory) or "."
  return pandoc.path.join({base, rel})
end

local momentos = {
  antes = "Antes",
  durante = "Durante",
  depois = "Depois",
}

local function plural(n, s, p)
  n = math.floor(n)
  return string.format("%d", n) .. " " .. (n == 1 and s or p)
end

local function executar(sql)
  if not banco_inicial then
    return nil, "banco-inicial não definido no _quarto.yml"
  end
  local script = caminho_projeto("../comum/ferramentas/executar_sql.py")
  -- "python3" no Linux e no macOS; "python" ou "py" no Windows
  local ok, saida
  for _, py in ipairs({"python3", "python", "py"}) do
    ok, saida = pcall(pandoc.pipe, py, {script, caminho_projeto(banco_inicial)}, sql)
    if ok then break end
  end
  if not ok then return nil, tostring(saida) end
  return pandoc.json.decode(saida, false)
end

local function tabela_resultado(r, limite)
  local cols = r.colunas
  local total = #r.linhas
  local mostrar = total
  if limite and limite < total then mostrar = limite end
  local spec = string.rep("l", #cols)
  local t = {}
  -- se o resultado for mais largo que a caixa, é reduzido só o necessário para caber
  table.insert(t, "\\begin{adjustbox}{max width=\\linewidth}\\begin{tabular}{" .. spec .. "}")
  local cab = {}
  for _, c in ipairs(cols) do table.insert(cab, "\\cabecalhoresultado{" .. escapar(c) .. "}") end
  table.insert(t, table.concat(cab, " & ") .. " \\\\ \\hline")
  for i = 1, mostrar do
    local cel = {}
    for _, v in ipairs(r.linhas[i]) do
      if v == "NULL" then
        table.insert(cel, "\\nuloresultado")
      else
        table.insert(cel, escapar(v))
      end
    end
    table.insert(t, table.concat(cel, " & ") .. " \\\\")
  end
  table.insert(t, "\\end{tabular}\\end{adjustbox}")
  local rodape = plural(total, "linha", "linhas")
  if mostrar < total then
    rodape = "mostrando " .. mostrar .. " de " .. total .. " linhas"
  end
  return table.concat(t, "\n"), rodape
end

local function bloco_resultado(r, limite)
  if r.erro then
    return latex("\\begin{mensagemerro}" .. escapar(r.erro) .. "\\end{mensagemerro}")
  end
  if #r.colunas == 0 then
    local n = r.alteradas or 0
    local verbo = ({INSERT = "inserida", DELETE = "apagada"})[r.comando or ""] or "alterada"
    return latex("\\begin{resultado}{}\\textit{" ..
      plural(n, "linha " .. verbo, "linhas " .. verbo .. "s") .. "}\\end{resultado}")
  end
  if #r.linhas == 0 then
    return latex("\\begin{resultado}{0 linhas}\\textit{(nenhuma linha)}\\end{resultado}")
  end
  local tab, rodape = tabela_resultado(r, limite)
  return latex("\\begin{resultado}{" .. rodape .. "}\n" .. tab .. "\n\\end{resultado}")
end

local referencia_crp = nil

local function Meta(m)
  if m["referencia-crp"] then
    referencia_crp = pandoc.utils.stringify(m["referencia-crp"])
  end
  if m["banco-inicial"] then
    banco_inicial = pandoc.utils.stringify(m["banco-inicial"])
  end
end

local function CodeBlock(el)
  if not el.classes:includes("resultado") then return nil end
  if not quarto.doc.is_format("latex") then return nil end
  local limite = tonumber(el.attributes["linhas"])
  el.classes = el.classes:filter(function(c) return c ~= "resultado" end)
  el.attributes["linhas"] = nil
  local r, erro = executar(el.text)
  if not r then
    io.stderr:write("[blocos.lua] falha ao executar SQL: " .. tostring(erro) .. "\n")
    return {el, latex("\\begin{mensagemerro}Falha ao gerar o resultado.\\end{mensagemerro}")}
  end
  -- mantém o código e o resultado na mesma página
  local linhas_codigo = select(2, el.text:gsub("\n", "")) + 1
  local linhas_res = 2
  if r.linhas then linhas_res = #r.linhas end
  if limite and limite < linhas_res then linhas_res = limite end
  local altura = linhas_codigo + linhas_res + 5
  return {latex("\\Needspace{" .. altura .. "\\baselineskip}"), el,
          latex("\\resultadoaposcodigo"), bloco_resultado(r, limite)}
end

-- Citações do CRP: [(BATISTA, 2027)]{.crp} ganham nota de rodapé com a referência.
-- Dentro de uma caixa, a nota precisa ir para o pé da página, e não para dentro da caixa:
-- a marca fica no texto (\footnotemark) e o texto da nota vem logo depois da caixa.
local function nota_crp()
  return "\\footnote{" .. escapar(referencia_crp or "") .. "}"
end

local function envolver(div, inicio, fim)
  local notas = 0
  local conteudo = pandoc.walk_block(pandoc.Div(div.content), {Span = function(sp)
    if sp.classes:includes("crp") then
      notas = notas + 1
      local r = sp.content
      r:insert(pandoc.RawInline("latex", "\\footnotemark"))
      return r
    end
  end}).content
  local blocos = {latex(inicio)}
  for _, b in ipairs(conteudo) do table.insert(blocos, b) end
  table.insert(blocos, latex(fim))
  if notas > 0 then
    local t = {}
    for i = notas, 1, -1 do
      table.insert(t, "\\addtocounter{footnote}{-" .. (i - 1) .. "}\\footnotetext{" .. escapar(referencia_crp or "") .. "}\\addtocounter{footnote}{" .. (i - 1) .. "}")
    end
    table.insert(blocos, latex(table.concat(t)))
  end
  return blocos
end

local function Div(div)
  if not quarto.doc.is_format("latex") then return nil end
  local c = div.classes
  if c:includes("dica") then
    return envolver(div, "\\begin{blocodica}", "\\end{blocodica}")
  elseif c:includes("erro-comum") then
    return envolver(div, "\\begin{blocoerro}", "\\end{blocoerro}")
  elseif c:includes("pare-e-pense") then
    local m = momentos[div.attributes["momento"] or ""] or ""
    return envolver(div, "\\begin{blocopense}{" .. m .. "}", "\\end{blocopense}")
  elseif c:includes("exercicio") then
    local n = tonumber(div.attributes["nivel"]) or 1
    return envolver(div, "\\begin{blocoexercicio}{" .. n .. "}", "\\end{blocoexercicio}")
  elseif c:includes("missao") then
    local m = escapar(div.attributes["missoes"] or "")
    return envolver(div, "\\begin{blocomissao}{" .. m .. "}", "\\end{blocomissao}")
  elseif c:includes("larguras") then
    -- ::: {.larguras valores="18,32,50"} em volta de uma tabela: larguras relativas das colunas (%)
    local v = {}
    for n in (div.attributes["valores"] or ""):gmatch("[%d%.]+") do table.insert(v, tonumber(n) / 100) end
    return pandoc.walk_block(div, {Table = function(t)
      for i, spec in ipairs(t.colspecs) do
        if v[i] then t.colspecs[i] = {spec[1], v[i]} end
      end
      return t
    end}).content
  elseif c:includes("dados") then
    -- ::: dados em volta de uma tabela com dados do banco: tudo na fonte de código, como no Resultado
    -- ::: {.dados alinhamento="centro"} centraliza a tabela na página (o padrão é à esquerda)
    -- ::: {.dados fonte="footnotesize"} usa letra menor, para tabelas largas (o padrão é small)
    local esq = div.attributes["alinhamento"] == "centro" and "\\fill" or "0pt"
    local fonte = (div.attributes["fonte"] or "small"):gsub("[^%a]", "")
    return envolver(div, "\\begingroup\\ttfamily\\" .. fonte .. "\\setlength{\\LTleft}{" .. esq .. "}\\setlength{\\LTright}{\\fill}\\setlength{\\LTpre}{0pt}\\zebrafalse", "\\endgroup")
  elseif c:includes("abertura") then
    return envolver(div, "\\begin{abertura}", "\\end{abertura}")
  elseif c:includes("ia") then
    return envolver(div, "\\begin{blocoia}", "\\end{blocoia}")
  elseif c:includes("resposta") then
    local e = escapar(div.attributes["exercicio"] or "")
    return envolver(div, "\\begin{blocoresposta}{" .. e .. "}", "\\end{blocoresposta}")
  end
end

-- Tabelas: largura natural das colunas (o Pandoc divide a largura por igual
-- quando alguma linha do Markdown é longa, o que quebra nomes em duas linhas)
local function Table(t)
  if not quarto.doc.is_format("latex") then return nil end
  for i, spec in ipairs(t.colspecs) do
    t.colspecs[i] = {spec[1], pandoc.ColWidthDefault}
  end
  -- tabelas não quebram de página: reserva espaço para todas as linhas
  local n = 0
  for _, b in ipairs(t.bodies) do n = n + #b.body end
  return {latex("\\Needspace{" .. (n + 5) .. "\\baselineskip}"), t}
end

local function Span(sp)
  if sp.classes:includes("crp") and quarto.doc.is_format("latex") then
    local r = sp.content
    r:insert(pandoc.RawInline("latex", nota_crp()))
    return r
  end
end

return {
  {Meta = Meta},
  {CodeBlock = CodeBlock, Div = Div, Table = Table},
  {Span = Span},
}

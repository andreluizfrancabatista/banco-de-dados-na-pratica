--[[
Notação de esquemas e de dependências funcionais (volume Normalização e seguintes).

No texto em Markdown:

  `ferramenta(#cod_ferramenta, num_serie, nome, &cod_armario)`{.esquema}
      # antes do atributo: chave primária (sublinhada, com o ícone de chave primária)
      & antes do atributo: chave estrangeira (com o ícone de chave estrangeira)
      #& antes do atributo: as duas coisas

  `cod_ferramenta -> nome, cod_armario`{.df}
      dependência funcional; a seta -> vira →

A aparência (fonte, cor, ícones) vem dos comandos \esquema, \atributo, \atributopk,
\atributofk, \atributopkfk e \df, definidos no tema.tex de cada volume.
]]

local function escapar(s)
  return (s:gsub("\\", "\\textbackslash{}"):gsub("([_&#%%{}%$])", "\\%1"))
end

local function aparar(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function esquema(texto)
  local nome, corpo = texto:match("^%s*([^%(]+)%((.*)%)%s*$")
  if not nome then return nil end
  local partes = {}
  for attr in (corpo .. ","):gmatch("([^,]*),") do
    attr = aparar(attr)
    if attr ~= "" then
      local pk, fk = false, false
      while true do
        local c = attr:sub(1, 1)
        if c == "#" then pk = true; attr = attr:sub(2)
        elseif c == "&" then fk = true; attr = attr:sub(2)
        else break end
      end
      local cmd = (pk and fk) and "atributopkfk" or pk and "atributopk" or fk and "atributofk" or "atributo"
      table.insert(partes, "\\" .. cmd .. "{" .. escapar(attr) .. "}")
    end
  end
  return "\\esquema{" .. escapar(aparar(nome)) .. "}{" .. table.concat(partes, ", ") .. "}"
end

local function df(texto)
  local esq, dir = texto:match("^(.-)%-%>(.*)$")
  if not esq then return nil end
  return "\\df{" .. escapar(aparar(esq)) .. "}{" .. escapar(aparar(dir)) .. "}"
end

function Code(el)
  if el.classes:includes("esquema") then
    local r = esquema(el.text)
    if r then return pandoc.RawInline("latex", r) end
  elseif el.classes:includes("df") then
    local r = df(el.text)
    if r then return pandoc.RawInline("latex", r) end
  end
  return nil
end

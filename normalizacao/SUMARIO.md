# Sumário esquemático: Banco de Dados na prática: Normalização

Aprovado em 12/12/2026. Página do universo: opção B (cartões grandes de Ravi e ORBI e quadro da tripulação).

## Princípios deste volume

- Narrativa: história do engenheiro do Normaliza Aí. O leitor é "você", ao lado de Ravi (engenheiro recém-chegado de Kalyx) e de ORBI (a IA da colônia, que fala no feminino).
- Fio da história: ORBI começa com 37 falhas abertas no banco da colônia. O jogo conserta umas; o livro, outras. Por isso os exemplos e exercícios usam **subsistemas que não aparecem no jogo** (oficina, estufa, laboratório, centro de treinamento, hangar, simuladores) e nunca repetem as soluções das fases.
- Pessoas dos dados: a tripulação do jogo (Yara Sol, Bruno Kepler, Tainá Lua, Omar Vega, Lia Cometa, Zuri Nakamura, Ian Petrov) e os fornecedores (Vale Cristal Ltda, Kalyx Peças, AeroNova). Sempre o nome completo, para não confundir com Yara Lunis e Lia Moura, de Kalyx.
- SQL: só para ler até o Capítulo 8. Todo resultado é gerado pelo executor, a partir de `dados/vega3.sql`. Nenhum exercício pede para escrever SQL antes do Capítulo 9.
- Notação de esquema: `emprestimo(num_emprestimo, data, ...)` com a chave primária sublinhada e marcada com o ícone de chave dourada do jogo; chave estrangeira com o ícone de chave ciano. Dependências funcionais como `cod_ferramenta → nome_ferramenta`.
- Figuras em TikZ, no estilo da série: tabelas como caixas, DFs como setas (diagrama de dependências), decomposições como árvores de tabelas ligadas por FKs.

## Banco do livro (`dados/vega3.sql`)

Todas as tabelas abaixo são do livro, com valores sem acento. `PRAGMA foreign_keys = ON` no início. As tabelas mal projetadas ficam no banco; as tabelas normalizadas são criadas dentro dos próprios exemplos (`CREATE TABLE` + `INSERT ... SELECT DISTINCT`), para o leitor ver a decomposição acontecer.

| Tabela | Subsistema | Problema | Capítulo |
|---|---|---|---|
| `armario`, `ferramenta` | oficina | nenhum (bem projetadas, com uma ferramenta sem armário: NULL) | 1 |
| `emprestimo` | oficina | ramal do tripulante e nome da ferramenta repetidos | 2 |
| `refeicao` | refeitório | calorias do prato repetidas | 2 (exercícios) |
| `canteiro` | estufa | posição composta (`'B-3'`) e cultivos em lista | 3 |
| `kit_emergencia` | segurança | grupo repetido `item1, qtd1, item2, qtd2, item3, qtd3` | 3 |
| `contato`, `curso_livre` | comunicação, treinamento | composto, multivalorado, grupo repetido | 3 (exercícios) |
| `amostra` | laboratório | coincidência nos dados que parece uma DF | 4 |
| `leitura_sensor` | manutenção | DFs para descobrir | 4 (exercícios) |
| `inscricao` | centro de treinamento | duas dependências parciais | 5 |
| `plantio` | estufa | dependência parcial | 5 (exercícios) |
| `voo` | hangar | cadeia voo → veículo → hangar | 6 |
| `pedido_compra` | suprimentos | cadeia pedido → fornecedor → planeta | 6 (exercícios) |
| `relatorio_hangar` | hangar | tudo junto: composto, grupo repetido, parcial e transitiva | 7 |
| `diario_estufa` | estufa | tudo junto | 7 (exercícios) |
| `aula_simulador` | simuladores | 3FN sem FNBC: o instrutor determina o simulador | 8 |

## Pré-textuais e partes iniciais

- **Folha de rosto e verso**: como no volume 1; ISBN, DOI e ficha a definir.
- **Apresentação**: origem do livro na sala de aula; o jogo Normaliza Aí; uma história do começo ao fim; o projeto bottom-up e o top-down; os dois princípios (CRP e IA na prática); volumes independentes; a ligação com Kalyx (Ravi Castelo).
- **Como usar este livro**: roteiro de estudo (ler, jogar a missão, fazer os exercícios); como o jogo corrige (fecho das DFs, chase, soluções diferentes aceitas); "Para o professor": sequência em aulas, uso das duas histórias do jogo (o detetive como revisão, sem entrar na narrativa), tempo previsto, cuidados com o progresso no navegador, avaliação com IA.
- **Convenções usadas neste livro**: blocos; notação de esquema (ícones de PK e FK); notação de DF; código e resultado; como ler as figuras de dependências.
- **A colônia Vega-3** (página do universo, opção B): quem você vai encontrar (Ravi e ORBI em cartões grandes; tripulação num quadro); a colônia (anéis, módulos, subsistemas, fornecedores); o banco da colônia e as 37 falhas; as tabelas do livro.

## Capítulo 1. Bem-vindo à Vega-3

- **Abertura**: a nave chega à Vega-3; Ravi apresenta ORBI; 37 falhas abertas.
- **Objetivos**: dizer o que são banco de dados e SGBD; reconhecer tabela, linha, coluna; identificar chave primária, candidata e estrangeira; entender NULL; ler um comando SQL simples; distinguir projeto bottom-up e top-down.
- **Seções**:
  1. Dados, banco de dados e SGBD.
  2. Tabelas, linhas e colunas (exemplo: `ferramenta`).
  3. Chaves: primária, candidata, estrangeira (`ferramenta.cod_armario` → `armario`).
  4. Valor ausente: NULL (a ferramenta sem armário).
  5. Como ler os comandos deste livro: `SELECT`, `INSERT`, `UPDATE`, `DELETE`, `CREATE TABLE`, em nível de leitura, com resultado gerado.
  6. Projetar um banco: de cima para baixo ou de baixo para cima. O que é normalizar.
- **Blocos**: dica (a chave como "documento de identidade" da linha); erro comum (achar que o nome é um bom identificador); Pare e pense (antes): o que você já sabe sobre planilhas que pode ajudar aqui?
- **IA na prática**: pedir a uma IA que explique a diferença entre chave primária e candidata com um exemplo, e conferir o exemplo contra a definição do livro.
- **Exercícios** (5): identificar PK e candidatas em tabelas dadas (1); achar a FK (1); prever o resultado de um `SELECT` simples e conferir (2); explicar o NULL num caso (2); propor uma chave para uma tabela sem identificador óbvio (3).
- **Missão no jogo**: abrir o jogo, escolher a história do engenheiro e conhecer o mapa (sem fase). Capturas: `inicio.png`, `mapa.png`.
- **Resumo**.

## Capítulo 2. Trinta e sete falhas (anomalias)

- **Abertura**: na oficina, uma chave de torque emprestada "desaparece" do banco quando o empréstimo é apagado.
- **Objetivos**: reconhecer redundância; identificar e classificar anomalias de inserção, atualização e exclusão; explicar a causa comum (dois assuntos na mesma tabela).
- **Seções**:
  1. A tabela `emprestimo` e o que ela repete.
  2. Anomalia de atualização: `UPDATE` em uma linha só, depois `SELECT DISTINCT tripulante, ramal` mostra dois ramais.
  3. Anomalia de exclusão: `DELETE` do único empréstimo de uma ferramenta, depois `SELECT` mostra que ela sumiu.
  4. Anomalia de inserção: `INSERT` de uma ferramenta nova sem empréstimo falha (mensagem do banco).
  5. A causa: uma tabela, um assunto.
- **Blocos**: Pare e pense (durante): em cada anomalia, que fato eu queria guardar, mudar ou apagar?; erro comum (confundir anomalia com erro de digitação); dica (contar em quantas linhas o fato aparece).
- **IA na prática**: pedir a uma IA que classifique as anomalias de uma tabela e verificar cada classificação executando o comando que a provaria.
- **Exercícios** (5, tabela `refeicao`): marcar redundâncias (1); classificar três situações (1); escrever, em português, a operação que causa cada anomalia (2); dizer quais assuntos estão misturados (2); propor a divisão em duas tabelas (3).
- **Missão no jogo**: fases 1 e 2. Capturas: `cap2-fase01.png`, `cap2-fase02.png` (primeira etapa, sem resposta).
- **Resumo**.

## Capítulo 3. Uma célula, um valor (1FN)

- **Abertura**: ORBI procura quem cultiva rúcula na estufa e não encontra ninguém, embora a Tainá Lua tenha rúcula no canteiro.
- **Objetivos**: definir valor atômico; reconhecer atributo composto, multivalorado e grupo repetido; levar uma tabela à 1FN; escolher a nova chave; comparar as duas soluções para o multivalorado.
- **Seções**:
  1. O que é um valor atômico (e por que "atômico" depende do uso).
  2. Atributo composto: `canteiro.posicao` vira `bloco` e `fileira`.
  3. Atributo multivalorado: `cultivos`; `SELECT ... WHERE cultivos = 'rucula'` devolve zero linhas; depois da 1FN, devolve a linha certa.
  4. A nova chave: quando o multivalorado vira linhas, a chave muda.
  5. Duas soluções aceitas: chave composta numa tabela só ou tabela separada.
  6. Grupo repetido: `kit_emergencia`; a tabela que cresce para o lado e a que cresce para baixo.
- **Blocos**: dica (colunas numeradas são o sinal do grupo repetido); erro comum (separar em colunas `cultivo1`, `cultivo2`: trocar um problema por outro); Pare e pense (depois): a chave que eu escolhi ainda identifica cada linha?
- **IA na prática**: pedir a uma IA para levar `kit_emergencia` à 1FN e conferir se a resposta não criou um grupo repetido novo.
- **Exercícios** (5, tabelas `contato` e `curso_livre`): classificar colunas (1); atomizar um composto (1); transformar um multivalorado e indicar a nova chave (2); eliminar um grupo repetido (2); discutir se um endereço deve ser atômico em dois usos diferentes (3).
- **Missão no jogo**: fases 3 e 4. Capturas: `cap3-fase03.png`, `cap3-fase04.png`.
- **Resumo**.

## Capítulo 4. Quem determina o quê (dependências funcionais)

- **Abertura**: no laboratório, ORBI concluiu que cada local de coleta tem um único analista. Ravi desconfia.
- **Objetivos**: definir DF; ler e escrever DFs; deduzir DFs das regras de negócio; distinguir regra de coincidência nos dados; derivar DFs; calcular o fecho de atributos; encontrar chaves candidatas.
- **Seções**:
  1. Saber um valor é saber outro: a DF.
  2. Determinante e dependentes; DFs com mais de um atributo.
  3. As regras mandam, os dados só desmentem: `GROUP BY ... HAVING COUNT(DISTINCT ...) > 1` encontra a linha que derruba uma DF; a falsa DF `local_coleta → cod_analista`, que vale nos dados mas não nas regras.
  4. DFs que vêm de graça: transitividade e união, sem nome formal de axiomas (Armstrong só citado).
  5. Fecho de atributos, passo a passo, com figura.
  6. Do fecho à chave: chaves candidatas.
- **Blocos**: Pare e pense (antes): que regra garante essa DF?; erro comum (tomar coincidência por regra); dica (comece pelos códigos).
- **IA na prática**: pedir a uma IA as DFs de `amostra` só a partir dos dados, sem as regras, e comparar com as DFs das regras.
- **Exercícios** (6, tabela `leitura_sensor` e exercícios abstratos): ler DFs (1); dizer se uma DF vale nos dados (1); deduzir DFs das regras (2); derivar uma DF (2); calcular um fecho (2); encontrar todas as chaves candidatas (3).
- **Missão no jogo**: fase 5. Captura: `cap4-fase05.png`.
- **Resumo**.

## Capítulo 5. Meia chave (2FN)

- **Abertura**: no centro de treinamento, o título de um curso aparece com duas grafias, dependendo do aluno.
- **Objetivos**: identificar dependência parcial; levar à 2FN; decompor sem perda; declarar chaves estrangeiras.
- **Seções**:
  1. Chave composta e atributo não chave.
  2. Dependência parcial em `inscricao` (duas parciais e uma total), com figura de dependências.
  3. Decompor: `CREATE TABLE` + `INSERT ... SELECT DISTINCT` para cada tabela nova; contagem de linhas.
  4. Juntar de novo: decomposição sem perda (o `JOIN` reconstrói a original, `EXCEPT` dá nenhuma linha) e decomposição com perda (uma divisão errada gera linhas falsas, com a contagem gerada).
  5. A regra prática: o atributo em comum precisa ser chave de uma das tabelas.
  6. Chaves estrangeiras: a tabela de ligação.
  7. Quando a tabela já está na 2FN sem esforço (chave simples).
- **Blocos**: erro comum (esquecer a tabela de ligação); dica (só existe dependência parcial com chave composta); Pare e pense (durante): essa coluna depende da chave inteira?
- **IA na prática**: pedir a uma IA uma decomposição de `plantio` e testar se ela é sem perda pela regra prática.
- **Exercícios** (5, tabela `plantio` e outras): achar as parciais (1); dizer se uma tabela está na 2FN (1); decompor (2); verificar se uma decomposição dada é sem perda (2); explicar por que uma decomposição gera linhas falsas (3).
- **Missão no jogo**: fases 6 e 7. Capturas: `cap5-fase06.png`, `cap5-fase07.png`.
- **Resumo**.

## Capítulo 6. A cadeia (3FN)

- **Abertura**: no hangar, o mesmo hangar aparece com dois nomes no log de voos.
- **Objetivos**: identificar dependência transitiva; levar à 3FN; decompor cadeias; verificar a preservação de dependências.
- **Seções**:
  1. Atributo que depende de outro atributo não chave.
  2. A cadeia `voo → veiculo → hangar`, com figura.
  3. Decompor elo por elo; por que separar só um elo não basta.
  4. Preservação de dependências: cada DF continua verificável numa tabela só.
  5. A definição da 3FN e um teste prático.
- **Blocos**: erro comum (separar o atributo errado da cadeia); dica (siga as setas da figura de dependências); Pare e pense (depois): alguma DF ficou espalhada entre tabelas?
- **IA na prática**: pedir a uma IA para dizer se `pedido_compra` está na 3FN e verificar a justificativa contra a definição.
- **Exercícios** (5, tabela `pedido_compra` e outras): achar a transitiva (1); 2FN ou 3FN? (1); decompor uma cadeia (2); verificar preservação (2); comparar duas decomposições da mesma cadeia (3).
- **Missão no jogo**: fases 8 e 9. Capturas: `cap6-fase08.png`, `cap6-fase09.png`.
- **Resumo**.

## Capítulo 7. O banco central (desafio integrado)

- **Abertura**: o relatório do hangar junta voos, veículos, hangares e tripulações numa tabela só.
- **Objetivos**: aplicar o roteiro completo da tabela suja à 3FN; justificar cada passo.
- **Seções**:
  1. O roteiro em cinco passos: anomalias, 1FN, DFs, 2FN, 3FN (quadro, que também vai para o Apêndice A).
  2. Passo a passo em `relatorio_hangar`, com figura de cada estado.
  3. Conferência final: sem perda, preservação, chaves estrangeiras.
- **Blocos**: Pare e pense (antes, durante, depois), um em cada momento do roteiro; erro comum (pular a 1FN e procurar DFs numa tabela com grupos repetidos).
- **IA na prática**: não tem (o capítulo inteiro é prática do roteiro).
- **Exercícios** (3, tabela `diario_estufa`): cada um leva uma tabela integrada até a 3FN, com níveis 2, 2 e 3.
- **Missão no jogo**: fase 10. Captura: `cap7-fase10.png`.
- **Resumo**.

## Capítulo 8. Extra: o parafuso que gira (FNBC)

- **Abertura**: ORBI tem uma tabela na 3FN e mesmo assim algo a incomoda.
- **Objetivos**: definir FNBC; reconhecer uma tabela na 3FN que não está na FNBC; decompor; reconhecer a DF que se perde.
- **Seções**:
  1. A tabela `aula_simulador` e as suas DFs.
  2. Por que ela está na 3FN.
  3. A FNBC: todo determinante é chave.
  4. Decompor e perder uma DF.
  5. Por que a 3FN é o alvo mais comum; 4FN e 5FN só citadas.
- **Blocos**: dica (procure um determinante que não é chave); Pare e pense (depois): vale a pena perder a DF?
- **IA na prática**: pedir a uma IA se toda tabela na 3FN está na FNBC e conferir com o contraexemplo do capítulo.
- **Exercícios** (3): FNBC ou não? (2); decompor (2); explicar a DF perdida (3).
- **Missão no jogo**: fase bônus. Captura: `cap8-bonus.png`.
- **Resumo**.

## Capítulo 9. Depois da Vega-3: do esquema ao SQL

- **Abertura**: a colônia volta a funcionar; ORBI pede para "escrever as tabelas de verdade".
- **Objetivos**: transformar um esquema normalizado em `CREATE TABLE`; escolher tipos; declarar PK, FK e NOT NULL; reconstruir dados com `JOIN`; saber quando se desnormaliza; conhecer os próximos passos.
- **Seções**:
  1. Do esquema ao `CREATE TABLE` (os esquemas dos Capítulos 5 e 6).
  2. Tipos de dados: os do jogo (`INTEGER`, `VARCHAR(100)`, `DATE`, `TIME`, `DECIMAL`) e as diferenças entre SGBDs.
  3. Chave estrangeira em ação: um `INSERT` que viola a FK e a mensagem do banco.
  4. Juntar de novo com `JOIN` (ponte para o volume *Consultas SQL*).
  5. Os `CREATE TABLE` que o jogo gera ao fim de cada fase.
  6. Desnormalização: quando e por quê (só apresentação).
  7. O que vem depois: 4FN, 5FN, modelagem conceitual (volume futuro).
- **Blocos**: dica (o nome da FK igual ao da PK, como no jogo); erro comum (criar a tabela que referencia antes da referenciada).
- **IA na prática**: pedir a uma IA o `CREATE TABLE` de um esquema e conferir chaves e tipos.
- **Exercícios** (5): escrever o `CREATE TABLE` de esquemas dos capítulos anteriores (1, 2, 2); prever o erro de um `INSERT` (2); ordenar a criação das tabelas (3).
- **Missão no jogo**: rever os `CREATE TABLE` da tela de conclusão das fases já feitas (sem captura, porque mostraria a solução).
- **Resumo**.

## Apêndices

- **A. Referência rápida**: anomalias; 1FN, 2FN, 3FN e FNBC em uma linha cada; notação de DF; fecho; teste de junção sem perda; roteiro do Capítulo 7.
- **B. Erros comuns e mensagens do jogo**: cada mensagem do validador do Normaliza Aí (de `public/i18n/pt-BR.json`), o que ela significa e em que capítulo o conceito está.
- **C. Gabarito**.
- **D. Glossário** ("**Termo**: definição.").

## Capturas (`capturas.json`)

Jogo servido localmente, modo de teste (`?fase=engenheiro-NN`), faixa escondida com `.faixa-teste{display:none !important}`, conversa pulada com o botão "Pular conversa". Só telas sem solução: tela inicial, mapa e a primeira etapa de cada fase.

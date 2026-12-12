# Banco da Vega-3 usado no livro

`vega3.sql` cria as tabelas da colônia Vega-3 usadas nos exemplos e exercícios deste volume.
Ele **não** é uma cópia do banco do Normaliza Aí: o jogo trabalha com os subsistemas de suprimentos,
ocupação, tripulação, missões e reparos, e o livro trabalha com outros (oficina, refeitório, estufa,
segurança, laboratório, treinamento, hangar, compras e simuladores). Assim, os exemplos não repetem
as soluções das fases do jogo.

Quase todas as tabelas estão mal projetadas de propósito, cada uma com o problema de um capítulo.
As tabelas normalizadas são criadas dentro dos próprios exemplos (`CREATE TABLE` seguido de
`INSERT ... SELECT DISTINCT`), e o bloco "Resultado" mostra o efeito.

Os blocos "Resultado" são gerados executando cada exemplo num banco novo criado por este script
(`comum/ferramentas/executar_sql.py`), com `PRAGMA foreign_keys = ON`. Para mudar um dado, edite
o script e renderize o livro: todos os resultados se atualizam.

As pessoas são a tripulação do jogo, com as mesmas matrículas: T01 Yara Sol, T02 Bruno Kepler,
T03 Tainá Lua e T04 Omar Vega. O livro acrescenta T05 Lia Cometa e T08 Ravi Castelo.

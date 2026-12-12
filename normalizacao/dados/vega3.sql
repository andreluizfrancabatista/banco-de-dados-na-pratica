-- Banco de dados da colônia Vega-3, criado para o livro "Banco de Dados na prática: Normalização".
-- Não é o banco do jogo Normaliza Aí: são subsistemas que o jogo não usa, para que os exemplos
-- e os exercícios do livro não repitam as soluções das fases. Veja LEIAME.md.
--
-- Quase todas as tabelas estão MAL PROJETADAS de propósito: cada uma tem o problema estudado
-- num capítulo. As tabelas normalizadas são criadas dentro dos próprios exemplos do livro.
-- Valores gravados sem acento. Tipos no mesmo estilo dos CREATE TABLE gerados pelo jogo.

PRAGMA foreign_keys = ON;

-- ------------------------------------------------------------------ Capítulo 1 (bem projetadas)
CREATE TABLE armario (
  cod_armario VARCHAR(100) NOT NULL,
  setor       VARCHAR(100),
  PRIMARY KEY (cod_armario)
);
INSERT INTO armario VALUES
  ('A1', 'oficina norte'),
  ('A2', 'oficina sul'),
  ('A3', 'hangar');

CREATE TABLE ferramenta (
  cod_ferramenta VARCHAR(100) NOT NULL,
  num_serie      VARCHAR(100) NOT NULL UNIQUE,
  nome           VARCHAR(100),
  cod_armario    VARCHAR(100),
  PRIMARY KEY (cod_ferramenta),
  FOREIGN KEY (cod_armario) REFERENCES armario (cod_armario)
);
INSERT INTO ferramenta VALUES
  ('F01', 'KX-4471', 'chave de torque', 'A1'),
  ('F02', 'AN-0912', 'solda a plasma', 'A1'),
  ('F03', 'KX-5530', 'multimetro', 'A2'),
  ('F04', 'VC-1188', 'serra de corte', 'A2'),
  ('F05', 'AN-3307', 'scanner de casco', 'A3'),
  ('F06', 'KX-4472', 'chave de torque', 'A2'),
  ('F07', 'VC-2041', 'trena laser', NULL);

-- ------------------------------------------------------------------ Capítulo 2 (anomalias)
CREATE TABLE emprestimo (
  cod_emprestimo   VARCHAR(100) NOT NULL,
  data             DATE,
  cod_ferramenta   VARCHAR(100),
  ferramenta       VARCHAR(100),
  tripulante       VARCHAR(100),
  canal            INTEGER,
  PRIMARY KEY (cod_emprestimo)
);
INSERT INTO emprestimo VALUES
  ('E01', '2026-04-01', 'F01', 'chave de torque', 'Yara Sol', 4),
  ('E02', '2026-04-01', 'F03', 'multimetro', 'Omar Vega', 6),
  ('E03', '2026-04-02', 'F02', 'solda a plasma', 'Yara Sol', 4),
  ('E04', '2026-04-03', 'F05', 'scanner de casco', 'Bruno Kepler', 2),
  ('E05', '2026-04-04', 'F01', 'chave de torque', 'Yara Sol', 4),
  ('E06', '2026-04-04', 'F03', 'multimetro', 'Taina Lua', 3);

CREATE TABLE refeicao (
  cod_refeicao  VARCHAR(100) NOT NULL,
  data          DATE,
  prato         VARCHAR(100),
  calorias      INTEGER,
  porcoes       INTEGER,
  PRIMARY KEY (cod_refeicao)
);
INSERT INTO refeicao VALUES
  ('R01', '2026-04-01', 'sopa de lentilha', 320, 12),
  ('R02', '2026-04-01', 'omelete de algas', 410, 9),
  ('R03', '2026-04-02', 'sopa de lentilha', 320, 14),
  ('R04', '2026-04-03', 'pao de batata-doce', 250, 20),
  ('R05', '2026-04-03', 'omelete de algas', 410, 8);

-- ------------------------------------------------------------------ Capítulo 3 (1FN)
CREATE TABLE canteiro (
  cod_canteiro VARCHAR(100) NOT NULL,
  posicao      VARCHAR(100),
  cultivos     VARCHAR(100),
  responsavel  VARCHAR(100),
  PRIMARY KEY (cod_canteiro)
);
INSERT INTO canteiro VALUES
  ('C1', 'A-1', 'alface, rucula', 'Taina Lua'),
  ('C2', 'A-2', 'tomate', 'Omar Vega'),
  ('C3', 'B-1', 'rucula, manjericao, cebolinha', 'Taina Lua'),
  ('C4', 'B-2', 'batata-doce', 'Omar Vega');

CREATE TABLE kit_emergencia (
  cod_kit VARCHAR(100) NOT NULL,
  local   VARCHAR(100),
  item1   VARCHAR(100),
  qtd1    INTEGER,
  item2   VARCHAR(100),
  qtd2    INTEGER,
  item3   VARCHAR(100),
  qtd3    INTEGER,
  PRIMARY KEY (cod_kit)
);
INSERT INTO kit_emergencia VALUES
  ('K1', 'M1', 'mascara de oxigenio', 4, 'kit de curativos', 2, 'lanterna', 2),
  ('K2', 'M4', 'mascara de oxigenio', 6, 'lanterna', 3, NULL, NULL),
  ('K3', 'M7', 'extintor', 1, NULL, NULL, NULL, NULL);

CREATE TABLE contato (
  matricula     VARCHAR(100) NOT NULL,
  nome_completo VARCHAR(100),
  idiomas       VARCHAR(100),
  PRIMARY KEY (matricula)
);
INSERT INTO contato VALUES
  ('T01', 'Yara Sol', 'portugues, ingles'),
  ('T02', 'Bruno Kepler', 'alemao, portugues'),
  ('T03', 'Taina Lua', 'portugues, tupi, espanhol'),
  ('T08', 'Ravi Castelo', 'portugues');

CREATE TABLE curso_livre (
  cod_curso  VARCHAR(100) NOT NULL,
  titulo     VARCHAR(100),
  instrutor1 VARCHAR(100),
  instrutor2 VARCHAR(100),
  instrutor3 VARCHAR(100),
  PRIMARY KEY (cod_curso)
);
INSERT INTO curso_livre VALUES
  ('CL1', 'astronomia de bolso', 'Yara Sol', 'Omar Vega', NULL),
  ('CL2', 'culinaria com algas', 'Lia Cometa', NULL, NULL),
  ('CL3', 'consertos domesticos', 'Ravi Castelo', 'Ian Petrov', 'Zuri Nakamura');

-- ------------------------------------------------------------------ Capítulo 4 (dependências funcionais)
-- Regras: cada amostra tem um único local e um único analista; cada analista trabalha num único
-- laboratório; qualquer analista pode receber amostras de qualquer local.
CREATE TABLE amostra (
  cod_amostra   VARCHAR(100) NOT NULL,
  data_coleta   DATE,
  local_coleta  VARCHAR(100),
  cod_analista  VARCHAR(100),
  nome_analista VARCHAR(100),
  laboratorio   VARCHAR(100),
  PRIMARY KEY (cod_amostra)
);
INSERT INTO amostra VALUES
  ('A01', '2026-04-02', 'estufa', 'AN2', 'Taina Lua', 'botanica'),
  ('A02', '2026-04-02', 'reservatorio', 'AN3', 'Ian Petrov', 'agua'),
  ('A03', '2026-04-05', 'estufa', 'AN2', 'Taina Lua', 'botanica'),
  ('A04', '2026-04-06', 'enfermaria', 'AN1', 'Bruno Kepler', 'bioquimica'),
  ('A05', '2026-04-08', 'reservatorio', 'AN3', 'Ian Petrov', 'agua');

-- Regras: cada sensor fica num único módulo e é de um único tipo; cada sensor faz uma leitura
-- por momento; há sensores de todos os tipos em todos os módulos.
CREATE TABLE leitura_sensor (
  cod_sensor  VARCHAR(100) NOT NULL,
  momento     VARCHAR(100) NOT NULL,
  modulo      VARCHAR(100),
  tipo_sensor VARCHAR(100),
  valor       DECIMAL(10,2),
  PRIMARY KEY (cod_sensor, momento)
);
INSERT INTO leitura_sensor VALUES
  ('S1', '2026-04-10 08:00', 'M1', 'temperatura', 21.5),
  ('S2', '2026-04-10 08:00', 'M1', 'oxigenio', 98.0),
  ('S3', '2026-04-10 08:00', 'M7', 'umidade', 74.0),
  ('S1', '2026-04-10 12:00', 'M1', 'temperatura', 22.0),
  ('S3', '2026-04-10 12:00', 'M7', 'umidade', 71.5);

-- ------------------------------------------------------------------ Capítulo 5 (2FN)
CREATE TABLE inscricao (
  matricula       VARCHAR(100) NOT NULL,
  cod_curso       VARCHAR(100) NOT NULL,
  nome_tripulante VARCHAR(100),
  titulo_curso    VARCHAR(100),
  carga_horaria   INTEGER,
  nota            DECIMAL(3,1),
  PRIMARY KEY (matricula, cod_curso)
);
INSERT INTO inscricao VALUES
  ('T01', 'CR1', 'Yara Sol', 'pilotagem avancada', 40, 9.0),
  ('T01', 'CR2', 'Yara Sol', 'primeiros socorros', 20, 8.5),
  ('T02', 'CR2', 'Bruno Kepler', 'primeiros socorros', 20, 9.0),
  ('T03', 'CR3', 'Taina Lua', 'hidroponia', 30, 9.5),
  ('T04', 'CR2', 'Omar Vega', 'primeiros socorros', 20, 7.0),
  ('T04', 'CR3', 'Omar Vega', 'hidroponia', 30, 8.0);

CREATE TABLE plantio (
  cod_canteiro  VARCHAR(100) NOT NULL,
  cod_semente   VARCHAR(100) NOT NULL,
  responsavel   VARCHAR(100),
  nome_semente  VARCHAR(100),
  data_plantio  DATE,
  PRIMARY KEY (cod_canteiro, cod_semente)
);
INSERT INTO plantio VALUES
  ('C1', 'SM1', 'Taina Lua', 'alface crespa', '2026-03-20'),
  ('C1', 'SM2', 'Taina Lua', 'rucula', '2026-03-22'),
  ('C2', 'SM3', 'Omar Vega', 'tomate cereja', '2026-03-15'),
  ('C3', 'SM2', 'Taina Lua', 'rucula', '2026-03-25'),
  ('C4', 'SM4', 'Omar Vega', 'batata-doce roxa', '2026-03-10');

-- ------------------------------------------------------------------ Capítulo 6 (3FN)
CREATE TABLE voo (
  cod_voo     VARCHAR(100) NOT NULL,
  data        DATE,
  cod_veiculo VARCHAR(100),
  modelo      VARCHAR(100),
  cod_hangar  VARCHAR(100),
  nome_hangar VARCHAR(100),
  PRIMARY KEY (cod_voo)
);
INSERT INTO voo VALUES
  ('V01', '2026-04-03', 'N1', 'Colibri', 'H1', 'Hangar Norte'),
  ('V02', '2026-04-04', 'N2', 'Garca', 'H2', 'Hangar Sul'),
  ('V03', '2026-04-05', 'N1', 'Colibri', 'H1', 'Hangar Norte'),
  ('V04', '2026-04-07', 'N3', 'Colibri', 'H1', 'Hangar Norte'),
  ('V05', '2026-04-09', 'N2', 'Garca', 'H2', 'Hangar Sul');

CREATE TABLE pedido_compra (
  num_pedido      VARCHAR(100) NOT NULL,
  data            DATE,
  cod_fornecedor  VARCHAR(100),
  nome_fornecedor VARCHAR(100),
  cod_planeta     VARCHAR(100),
  nome_planeta    VARCHAR(100),
  PRIMARY KEY (num_pedido)
);
INSERT INTO pedido_compra VALUES
  ('PC1', '2026-03-28', 'FN1', 'Vale Cristal Ltda', 'PL1', 'Kalyx'),
  ('PC2', '2026-03-30', 'FN3', 'AeroNova', 'PL2', 'Marte'),
  ('PC3', '2026-04-02', 'FN2', 'Kalyx Pecas', 'PL1', 'Kalyx'),
  ('PC4', '2026-04-06', 'FN4', 'AeroNova', 'PL3', 'Tita'),
  ('PC5', '2026-04-11', 'FN1', 'Vale Cristal Ltda', 'PL1', 'Kalyx');

-- ------------------------------------------------------------------ Capítulo 7 (desafio integrado)
CREATE TABLE relatorio_hangar (
  cod_voo     VARCHAR(100) NOT NULL,
  partida     VARCHAR(100),
  cod_veiculo VARCHAR(100),
  modelo      VARCHAR(100),
  cod_hangar  VARCHAR(100),
  nome_hangar VARCHAR(100),
  matricula1  VARCHAR(100),
  nome1       VARCHAR(100),
  funcao1     VARCHAR(100),
  matricula2  VARCHAR(100),
  nome2       VARCHAR(100),
  funcao2     VARCHAR(100),
  PRIMARY KEY (cod_voo)
);
INSERT INTO relatorio_hangar VALUES
  ('V10', '2026-05-02 08:00', 'N1', 'Colibri', 'H1', 'Hangar Norte', 'T01', 'Yara Sol', 'piloto', 'T04', 'Omar Vega', 'carga'),
  ('V11', '2026-05-03 14:30', 'N2', 'Garca', 'H2', 'Hangar Sul', 'T04', 'Omar Vega', 'piloto', NULL, NULL, NULL),
  ('V12', '2026-05-05 06:15', 'N1', 'Colibri', 'H1', 'Hangar Norte', 'T01', 'Yara Sol', 'piloto', 'T02', 'Bruno Kepler', 'medico de bordo');

CREATE TABLE diario_estufa (
  cod_canteiro     VARCHAR(100) NOT NULL,
  posicao          VARCHAR(100),
  cod_responsavel  VARCHAR(100),
  nome_responsavel VARCHAR(100),
  cultivo1         VARCHAR(100),
  colheita_kg1     DECIMAL(10,2),
  cultivo2         VARCHAR(100),
  colheita_kg2     DECIMAL(10,2),
  PRIMARY KEY (cod_canteiro)
);
INSERT INTO diario_estufa VALUES
  ('C1', 'A-1', 'T03', 'Taina Lua', 'alface', 3.5, 'rucula', 1.2),
  ('C2', 'A-2', 'T04', 'Omar Vega', 'tomate', 6.0, NULL, NULL),
  ('C3', 'B-1', 'T03', 'Taina Lua', 'rucula', 0.8, 'manjericao', 0.5);

-- ------------------------------------------------------------------ Capítulo 8 (FNBC)
-- Regras: cada instrutor ensina um único simulador; em cada simulador, cada tripulante tem um
-- único instrutor; um simulador tem vários instrutores.
CREATE TABLE aula_simulador (
  matricula VARCHAR(100) NOT NULL,
  simulador VARCHAR(100) NOT NULL,
  instrutor VARCHAR(100),
  PRIMARY KEY (matricula, simulador)
);
INSERT INTO aula_simulador VALUES
  ('T04', 'voo orbital', 'Yara Sol'),
  ('T04', 'acoplagem', 'Bia Okafor'),
  ('T05', 'voo orbital', 'Lev Moreau'),
  ('T08', 'voo orbital', 'Yara Sol'),
  ('T08', 'acoplagem', 'Bia Okafor');

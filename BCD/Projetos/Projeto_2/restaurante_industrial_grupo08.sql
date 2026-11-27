-- ============================================================
-- PROJETO 2 - CENÁRIO 7 - RESTAURANTE INDUSTRIAL - GRUPO 08
-- Matheus Oricolli da Silva / Nicolas Filipe Amancio
-- Vanessa Queiroz da Silva / Rennan Campos Vieira
-- ============================================================

-- NORMALIZAÇÃO DA TABELA PEDIDO_RESTAURANTE
-- 1FN: produto1/2/3 e quantidade1/2 são grupos repetitivos -> tabela ITEM_PEDIDO
-- 2FN: cliente_nome descreve o cliente e não o pedido -> tabela CLIENTE
-- 3FN: fornecedor_produto1 depende do produto -> tabela FORNECEDOR ligada ao PRODUTO
-- valor_total é calculado pelos itens (SUM), por isso não vira coluna


-- ============================================================
-- DDL - CRIAÇÃO DO BANCO E DAS TABELAS
-- ============================================================

DROP DATABASE IF EXISTS pindorama;
CREATE DATABASE pindorama;
USE pindorama;

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome_cliente VARCHAR(100) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    cpf_cnpj VARCHAR(18) NOT NULL UNIQUE
);

CREATE TABLE fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj_fornecedor VARCHAR(18) NOT NULL UNIQUE,
    email_fornecedor VARCHAR(100) NOT NULL,
    endereco_fornecedor VARCHAR(255) NOT NULL,
    telefone_fornecedor VARCHAR(15) NOT NULL
);

CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    descricao_produto VARCHAR(255),
    categoria_produto VARCHAR(50) NOT NULL,
    unidade_medida VARCHAR(10) NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario >= 0),
    quantidade_minima DECIMAL(10, 3) NOT NULL DEFAULT 0,
    id_fornecedor INT NOT NULL,
    CONSTRAINT fk_produto_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor (id_fornecedor)
);

CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    lote_estoque VARCHAR(50) NOT NULL,
    quantidade_atual DECIMAL(10, 3) NOT NULL CHECK (quantidade_atual >= 0),
    data_validade DATE NOT NULL,
    local_armazenamento VARCHAR(100) NOT NULL,
    id_produto INT NOT NULL,
    CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_pedido DATETIME NOT NULL,
    data_entrega DATETIME NOT NULL,
    status_pedido VARCHAR(30) NOT NULL DEFAULT 'PENDENTE' CHECK (status_pedido IN ('PENDENTE', 'EM PREPARO', 'ENTREGUE', 'CANCELADO')),
    forma_pagamento VARCHAR(50) NOT NULL,
    id_cliente INT NOT NULL,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
);

-- ENTIDADE ASSOCIATIVA (N:N ENTRE PEDIDO E PRODUTO)
CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade DECIMAL(10, 3) NOT NULL CHECK (quantidade > 0),
    preco_unitario_pedido DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);


-- ============================================================
-- DML - INSERT
-- ============================================================

INSERT INTO cliente (nome_cliente, endereco, email, telefone, cpf_cnpj) VALUES
('Metalúrgica Limeirense Ltda', 'Rua Boa Morte, 1200 - Limeira/SP', 'compras@metallimeirense.com', '(19) 3451-2001', '12.345.678/0001-90'),
('Têxtil Americana S.A.', 'Av. Brasil, 850 - Americana/SP', 'rh@textilamericana.com', '(19) 3462-3002', '23.456.789/0001-01'),
('Usina Açúcar Piracicaba Ltda', 'Rod. SP-308, Km 15 - Piracicaba/SP', 'refeitorio@usinapiracicaba.com', '(19) 3422-4003', '34.567.890/0001-12'),
('Autopeças Rio Claro Ltda', 'Av. Visconde do Rio Claro, 455 - Rio Claro/SP', 'adm@autopecasrc.com', '(19) 3533-5004', '45.678.901/0001-23'),
('Cerâmica Santa Gertrudes Ltda', 'Rua das Indústrias, 77 - Santa Gertrudes/SP', 'compras@ceramicasg.com', '(19) 3545-6005', '56.789.012/0001-34'),
('Ana Paula Ferreira', 'Rua Santa Cruz, 310 - Limeira/SP', 'anapaula@email.com', '(19) 99812-7006', '123.456.789-09'),
('Carlos Eduardo Lima', 'Rua Tiradentes, 98 - Americana/SP', 'carlosedu@email.com', '(19) 99745-8007', '234.567.890-10'),
('Logística Anhanguera Ltda', 'Rod. Anhanguera, Km 140 - Limeira/SP', 'operacao@logisticaanhanguera.com', '(19) 3404-9008', '67.890.123/0001-45'),
('Juliana Martins Souza', 'Av. Campinas, 1500 - Limeira/SP', 'juliana.souza@email.com', '(19) 99633-1009', '345.678.901-21'),
('Construtora Horizonte Ltda', 'Rua Barão de Campinas, 640 - Limeira/SP', 'contato@construtorahorizonte.com', '(19) 3441-2010', '78.901.234/0001-56');

INSERT INTO fornecedor (razao_social, cnpj_fornecedor, email_fornecedor, endereco_fornecedor, telefone_fornecedor) VALUES
('Cozinha Central Sabor de Casa Ltda', '11.111.111/0001-11', 'vendas@sabordecasa.com', 'Rua Carlos Gomes, 200 - Limeira/SP', '(19) 3451-1101'),
('Churrascaria Industrial Brasa Forte Ltda', '22.222.222/0001-22', 'pedidos@brasaforte.com', 'Av. Major José Levy Sobrinho, 900 - Limeira/SP', '(19) 3452-2202'),
('Verde Vida Alimentos Naturais Ltda', '33.333.333/0001-33', 'contato@verdevida.com', 'Rua Piracicaba, 55 - Americana/SP', '(19) 3461-3303'),
('Distribuidora Grãos do Campo Ltda', '44.444.444/0001-44', 'comercial@graosdocampo.com', 'Rod. Washington Luís, Km 155 - Rio Claro/SP', '(19) 3532-4404'),
('Cerealista Bom Grão Ltda', '55.555.555/0001-55', 'vendas@bomgrao.com', 'Rua do Comércio, 410 - Piracicaba/SP', '(19) 3421-5505'),
('Avícola Bom Frango Ltda', '66.666.666/0001-66', 'pedidos@bomfrango.com', 'Estrada Municipal LIM-040 - Limeira/SP', '(19) 3443-6606'),
('Sucos Pomar Paulista Ltda', '77.777.777/0001-77', 'comercial@pomarpaulista.com', 'Av. Laranjal, 1200 - Cordeirópolis/SP', '(19) 3546-7707'),
('Bebidas Rio Claro Distribuidora Ltda', '88.888.888/0001-88', 'vendas@bebidasrc.com', 'Av. 24-A, 1800 - Rio Claro/SP', '(19) 3534-8808'),
('Laticínios Serra Azul Ltda', '99.999.999/0001-99', 'sac@serraazul.com', 'Rua dos Laticínios, 33 - Araras/SP', '(19) 3541-9909'),
('Hortifruti Vale Verde Ltda', '10.101.010/0001-10', 'pedidos@valeverde.com', 'CEASA Campinas, Box 120 - Campinas/SP', '(19) 3746-1010');

INSERT INTO produto (nome_produto, descricao_produto, categoria_produto, unidade_medida, preco_unitario, quantidade_minima, id_fornecedor) VALUES
('Prato Executivo Frango Grelhado', 'Arroz, feijão, frango grelhado e salada', 'Refeição', 'UN', 24.90, 30, 1),
('Prato Executivo Carne Assada', 'Arroz, feijão, carne assada e farofa', 'Refeição', 'UN', 27.90, 30, 2),
('Prato Vegetariano', 'Arroz integral, grão-de-bico e legumes', 'Refeição', 'UN', 22.90, 20, 3),
('Arroz Branco Tipo 1', 'Arroz branco em saco', 'Ingrediente', 'KG', 6.50, 50, 4),
('Feijão Carioca', 'Feijão carioca em saco', 'Ingrediente', 'KG', 8.90, 40, 5),
('Peito de Frango', 'Peito de frango congelado', 'Ingrediente', 'KG', 18.90, 30, 6),
('Suco de Laranja 1L', 'Suco de laranja natural', 'Bebida', 'L', 9.90, 30, 7),
('Refrigerante Lata 350ml', 'Refrigerante sabor cola', 'Bebida', 'UN', 5.50, 48, 8),
('Pudim de Leite', 'Porção individual', 'Sobremesa', 'UN', 7.50, 20, 9),
('Salada de Frutas', 'Porção individual', 'Sobremesa', 'UN', 6.90, 20, 10);

INSERT INTO estoque (lote_estoque, quantidade_atual, data_validade, local_armazenamento, id_produto) VALUES
('L-ARZ-01', 30, '2027-05-10', 'Despensa', 4),
('L-ARZ-02', 40, '2027-06-15', 'Despensa', 4),
('L-FEJ-01', 25, '2027-03-20', 'Despensa', 5),
('L-FRG-01', 20, '2026-12-05', 'Freezer', 6),
('L-FRG-02', 18.5, '2026-12-12', 'Freezer', 6),
('L-SUC-01', 24, '2026-12-02', 'Geladeira', 7),
('L-REF-01', 120, '2027-04-30', 'Despensa', 8),
('L-PUD-01', 15, '2026-11-30', 'Geladeira', 9),
('L-SAL-01', 25, '2026-11-28', 'Geladeira', 10),
('L-PEF-01', 80, '2026-11-28', 'Câmara Fria', 1);

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, id_cliente) VALUES
('2026-11-03 10:15:00', '2026-11-03 12:00:00', 'ENTREGUE', 'PIX', 1),
('2026-11-05 09:30:00', '2026-11-05 11:45:00', 'ENTREGUE', 'BOLETO', 2),
('2026-11-07 08:50:00', '2026-11-07 11:30:00', 'ENTREGUE', 'CARTAO', 3),
('2026-11-10 10:00:00', '2026-11-10 12:00:00', 'ENTREGUE', 'PIX', 4),
('2026-11-12 11:20:00', '2026-11-12 12:30:00', 'ENTREGUE', 'CARTAO', 6),
('2026-11-14 09:10:00', '2026-11-14 11:30:00', 'CANCELADO', 'BOLETO', 5),
('2026-11-18 10:40:00', '2026-11-18 12:15:00', 'ENTREGUE', 'PIX', 8),
('2026-11-21 08:30:00', '2026-11-27 11:45:00', 'EM PREPARO', 'BOLETO', 1),
('2026-11-24 10:05:00', '2026-11-27 12:00:00', 'EM PREPARO', 'PIX', 7),
('2026-11-26 09:00:00', '2026-11-28 12:00:00', 'PENDENTE', 'CARTAO', 9);

-- TODO PEDIDO PRECISA DE PELO MENOS 1 ITEM, POR ISSO AQUI SÃO MAIS DE 10 LINHAS
INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario_pedido) VALUES
(1, 1, 40, 24.90), (1, 8, 40, 5.50),
(2, 2, 60, 27.90), (2, 7, 30, 9.90),
(3, 1, 25, 24.90), (3, 3, 10, 22.90),
(4, 2, 35, 27.90),
(5, 3, 2, 22.90), (5, 10, 2, 6.90),
(6, 1, 50, 24.90),
(7, 1, 30, 24.90), (7, 7, 20, 9.90),
(8, 2, 45, 27.90), (8, 9, 45, 7.50),
(9, 1, 1, 24.90),
(10, 3, 1, 22.90);


-- ============================================================
-- DML - UPDATE E DELETE (SEMPRE COM WHERE)
-- ============================================================

-- EX 1: UPDATE SIMPLES - PEDIDO 8 FOI ENTREGUE
UPDATE pedido
SET status_pedido = 'ENTREGUE'
WHERE id_pedido = 8;

-- EX 2: UPDATE COM CÁLCULO - REAJUSTE DE 5% NAS BEBIDAS
UPDATE produto
SET preco_unitario = preco_unitario * 1.05
WHERE categoria_produto = 'Bebida';

-- EX 3: UPDATE COM CASE - REAJUSTE DIFERENTE POR CATEGORIA
UPDATE produto
SET preco_unitario = CASE
    WHEN categoria_produto = 'Refeição' THEN preco_unitario * 1.03
    WHEN categoria_produto = 'Sobremesa' THEN preco_unitario * 1.10
END
WHERE categoria_produto IN ('Refeição', 'Sobremesa');

-- EX 4: DELETE - APAGAR O PEDIDO CANCELADO (OS ITENS SAEM JUNTO PELO ON DELETE CASCADE)
DELETE FROM pedido
WHERE id_pedido = 6;


-- ============================================================
-- DQL - CONSULTAS
-- ============================================================

-- EX 1: SELECT - TODAS AS COLUNAS
SELECT * FROM cliente;

-- EX 2: COLUNAS ESCOLHIDAS COM AS (APELIDO)
SELECT nome_cliente AS cliente, telefone AS contato FROM cliente;

-- EX 3: DISTINCT - CATEGORIAS SEM REPETIR
SELECT DISTINCT categoria_produto FROM produto;

-- EX 4: WHERE - PRODUTOS ACIMA DE R$ 20,00
SELECT nome_produto, preco_unitario FROM produto WHERE preco_unitario > 20.00;

-- EX 5: AND / OR
SELECT id_pedido, status_pedido, forma_pagamento FROM pedido WHERE status_pedido = 'ENTREGUE' AND forma_pagamento = 'PIX';
SELECT nome_produto, categoria_produto FROM produto WHERE categoria_produto = 'Bebida' OR categoria_produto = 'Sobremesa';

-- EX 6: BETWEEN - PEDIDOS DA PRIMEIRA QUINZENA DE NOVEMBRO
SELECT id_pedido, data_pedido FROM pedido WHERE data_pedido BETWEEN '2026-11-01' AND '2026-11-15 23:59:59';

-- EX 7: IN - PEDIDOS QUE AINDA NÃO FORAM ENTREGUES
SELECT id_pedido, status_pedido FROM pedido WHERE status_pedido IN ('PENDENTE', 'EM PREPARO');

-- EX 8: LIKE - CLIENTES QUE SÃO EMPRESAS (TERMINAM COM LTDA)
SELECT nome_cliente FROM cliente WHERE nome_cliente LIKE '%Ltda';

-- EX 9: ORDER BY + LIMIT - OS 3 PRODUTOS MAIS CAROS
SELECT nome_produto, preco_unitario FROM produto ORDER BY preco_unitario DESC LIMIT 3;

-- EX 10: FUNÇÕES DE AGRUPAMENTO
SELECT COUNT(*) AS total_produtos, MIN(preco_unitario) AS menor_preco, MAX(preco_unitario) AS maior_preco, ROUND(AVG(preco_unitario), 2) AS preco_medio FROM produto;

-- EX 11: GROUP BY - QUANTIDADE DE PEDIDOS POR STATUS
SELECT status_pedido, COUNT(*) AS quantidade FROM pedido GROUP BY status_pedido;

-- EX 12: HAVING - CLIENTES COM 2 OU MAIS PEDIDOS
SELECT id_cliente, COUNT(*) AS quantidade FROM pedido GROUP BY id_cliente HAVING COUNT(*) >= 2;

-- EX 13: INNER JOIN - PEDIDOS COM O NOME DO CLIENTE
SELECT P.id_pedido, P.data_pedido, C.nome_cliente AS cliente, P.status_pedido
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente;

-- EX 14: JOIN COM 3 TABELAS - ITENS DO PEDIDO COM SUBTOTAL
SELECT P.id_pedido, PR.nome_produto AS produto, IP.quantidade, IP.preco_unitario_pedido,
    IP.quantidade * IP.preco_unitario_pedido AS subtotal
FROM pedido AS P
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
INNER JOIN produto AS PR ON PR.id_produto = IP.id_produto
ORDER BY P.id_pedido;

-- EX 15: VALOR TOTAL DE CADA PEDIDO (NO LUGAR DA COLUNA VALOR_TOTAL)
SELECT P.id_pedido, C.nome_cliente AS cliente,
    ROUND(SUM(IP.quantidade * IP.preco_unitario_pedido), 2) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente
ORDER BY valor_total DESC;

-- EX 16: LEFT JOIN + IS NULL - CLIENTES QUE NUNCA FIZERAM PEDIDO
SELECT C.nome_cliente
FROM cliente AS C
LEFT JOIN pedido AS P ON P.id_cliente = C.id_cliente
WHERE P.id_pedido IS NULL;

-- EX 17: PRODUTOS COM ESTOQUE ABAIXO DO MÍNIMO
SELECT PR.nome_produto AS produto, COALESCE(SUM(E.quantidade_atual), 0) AS estoque_total, PR.quantidade_minima
FROM produto AS PR
LEFT JOIN estoque AS E ON E.id_produto = PR.id_produto
GROUP BY PR.id_produto, PR.nome_produto, PR.quantidade_minima
HAVING estoque_total < PR.quantidade_minima;


-- ============================================================
-- TCL - TRANSAÇÕES
-- ============================================================

-- EX 1: COMMIT - NOVO PEDIDO COMPLETO (SÓ GRAVA SE TUDO DER CERTO)
START TRANSACTION;

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, id_cliente) VALUES
('2026-11-26 10:30:00', '2026-11-27 12:00:00', 'PENDENTE', 'BOLETO', 10);

SET @novo_pedido = LAST_INSERT_ID();

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario_pedido) VALUES
(@novo_pedido, 1, 20, 25.65),
(@novo_pedido, 8, 20, 5.78);

UPDATE estoque
SET quantidade_atual = quantidade_atual - 20
WHERE lote_estoque = 'L-PEF-01';

COMMIT;

-- EX 2: ROLLBACK - ALTERAÇÃO ERRADA DESFEITA
START TRANSACTION;

UPDATE produto
SET preco_unitario = preco_unitario * 2
WHERE id_produto = 3;

ROLLBACK;

SELECT nome_produto, preco_unitario FROM produto WHERE id_produto = 3;

-- EX 3: SAVEPOINT - MANTÉM O QUE ESTAVA CERTO E DESFAZ O ERRADO
START TRANSACTION;

UPDATE estoque SET quantidade_atual = quantidade_atual + 10 WHERE lote_estoque = 'L-FEJ-01';

SAVEPOINT acerto_feijao;

UPDATE estoque SET quantidade_atual = 0 WHERE lote_estoque = 'L-REF-01';

ROLLBACK TO SAVEPOINT acerto_feijao;

COMMIT;

SELECT lote_estoque, quantidade_atual FROM estoque WHERE lote_estoque IN ('L-FEJ-01', 'L-REF-01');


-- ============================================================
-- INDEX E EXPLAIN
-- ============================================================

-- ANTES DO ÍNDICE
EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

CREATE INDEX idx_pedido_cliente_data ON pedido (id_cliente, data_pedido);

-- DEPOIS DO ÍNDICE (COMPARE AS COLUNAS KEY E ROWS)
EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

SHOW INDEX FROM pedido;


-- ============================================================
-- VIEW
-- ============================================================

-- GUARDA A CONSULTA DO VALOR TOTAL COM UM NOME, PARA USAR COMO SE FOSSE UMA TABELA
CREATE VIEW vw_total_pedidos AS
SELECT P.id_pedido, C.nome_cliente AS cliente, P.status_pedido,
    ROUND(SUM(IP.quantidade * IP.preco_unitario_pedido), 2) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente, P.status_pedido;

SELECT * FROM vw_total_pedidos ORDER BY valor_total DESC;

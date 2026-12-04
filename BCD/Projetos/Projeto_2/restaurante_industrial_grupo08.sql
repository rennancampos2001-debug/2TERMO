-- Active: 1795692916941@@127.0.0.1@3308@pindorama
-- PINDORAMA - CULINÁRIA INDUSTRIAL (grupo 08)
DROP DATABASE IF EXISTS pindorama;
CREATE DATABASE if NOT EXISTS pindorama;
USE pindorama;

-- exibir_no_site marca as 4 que aparecem no cardápio do site, e ordem_site é a ordem que elas aparecem lá (carnes, aves, peixes, massas)

CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(40) NOT NULL UNIQUE,
    exibir_no_site BOOLEAN NOT NULL DEFAULT FALSE,
    ordem_site INT
);

-- o parceiro_site é pra marcar quem aparece lá no site, na parte de parceiros

CREATE TABLE fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    nome_fantasia VARCHAR(100) NOT NULL,
    cnpj VARCHAR(18) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(15) NOT NULL,
    endereco VARCHAR(200) NOT NULL,
    parceiro_site BOOLEAN NOT NULL DEFAULT FALSE
);

-- cada um é de uma categoria e vem de um fornecedor (dois relacionamentos 1:N).
-- imagem é o arquivo da foto na pasta img do site, destaque marca os 4 pratos da página inicial,
-- ativo é pra exclusão e quantidade_minima avisa quando tem que comprar mais

CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL UNIQUE,
    descricao VARCHAR(255) NOT NULL,
    preco DECIMAL(10, 2) NOT NULL CHECK (preco >= 0),
    quantidade_minima INT NOT NULL DEFAULT 0 CHECK (quantidade_minima >= 0),
    imagem VARCHAR(255),
    destaque BOOLEAN NOT NULL DEFAULT FALSE,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    id_categoria INT NOT NULL,
    id_fornecedor INT NOT NULL,
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria),
    CONSTRAINT fk_produto_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor (id_fornecedor)
);

-- o estoque é por lote, cada lote é de um produto e tem a quantidade, a validade e onde tá guardado

CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    codigo_lote VARCHAR(20) NOT NULL UNIQUE,
    quantidade_atual INT NOT NULL CHECK (quantidade_atual >= 0),
    data_validade DATE NOT NULL,
    local_armazenamento VARCHAR(20) NOT NULL CHECK (local_armazenamento IN ('Despensa', 'Geladeira', 'Freezer', 'Câmara Fria')),
    id_produto INT NOT NULL,
    CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);

-- clientes, pode ser empresa (CNPJ) ou pessoa (CPF).

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome_cliente VARCHAR(100) NOT NULL,
    tipo_cliente VARCHAR(7) NOT NULL CHECK (tipo_cliente IN ('Empresa', 'Pessoa')),
    cpf_cnpj VARCHAR(18) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(15),
    endereco VARCHAR(200) NOT NULL,
    cidade VARCHAR(60) NOT NULL,
    pontos_fidelidade INT NOT NULL DEFAULT 0 CHECK (pontos_fidelidade >= 0),
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

-- o status é ENUM, só aceita as opções da lista.
-- data_pagamento vazia quer dizer que ainda não foi pago

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_pedido DATETIME NOT NULL,
    data_entrega DATETIME NOT NULL,
    status_pedido ENUM('PENDENTE', 'EM PREPARO', 'ENTREGUE', 'CANCELADO') NOT NULL DEFAULT 'PENDENTE',
    forma_pagamento VARCHAR(20) NOT NULL CHECK (forma_pagamento IN ('PIX', 'Boleto', 'Cartão de Crédito', 'Cartão de Débito', 'Dinheiro', 'Faturado 30 dias')),
    data_pagamento DATETIME,
    id_cliente INT NOT NULL,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
);

-- o preço fica salvo aqui pq se o preço do produto mudar depois, o pedido antigo não muda junto.

CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario >= 0),
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);

-- DML

INSERT INTO categoria (nome_categoria, exibir_no_site, ordem_site) VALUES
('Carnes', TRUE, 1),
('Aves', TRUE, 2),
('Peixes', TRUE, 3),
('Massas', TRUE, 4),
('Bebidas', FALSE, NULL),
('Sobremesas', FALSE, NULL),
('Saladas', FALSE, NULL),
('Sopas', FALSE, NULL),
('Lanches', FALSE, NULL),
('Coffee Break', FALSE, NULL);

INSERT INTO fornecedor (razao_social, nome_fantasia, cnpj, email, telefone, endereco, parceiro_site) VALUES
('Hortifruti Vale Verde Ltda', 'Hortifruti Vale Verde', '10.101.010/0001-10', 'pedidos@valeverde.com', '(19) 3746-1010', 'CEASA Campinas, Box 120 - Campinas/SP', TRUE),
('Verde Vida Alimentos Naturais Ltda', 'Verde Vida Alimentos', '33.333.333/0001-33', 'contato@verdevida.com', '(19) 3461-3303', 'Rua Piracicaba, 55 - Americana/SP', TRUE),
('Avícola Bom Frango Ltda', 'Avícola Bom Frango', '66.666.666/0001-66', 'pedidos@bomfrango.com', '(19) 3443-6606', 'Estrada Municipal LIM-040 - Limeira/SP', TRUE),
('Distribuidora Grãos do Campo Ltda', 'Grãos do Campo', '44.444.444/0001-44', 'comercial@graosdocampo.com', '(19) 3532-4404', 'Rod. Washington Luís, Km 155 - Rio Claro/SP', TRUE),
('Laticínios Serra Azul Ltda', 'Laticínios Serra Azul', '99.999.999/0001-99', 'sac@serraazul.com', '(19) 3541-9909', 'Rua dos Laticínios, 33 - Araras/SP', TRUE),
('Sucos Pomar Paulista Ltda', 'Pomar Paulista', '77.777.777/0001-77', 'comercial@pomarpaulista.com', '(19) 3546-7707', 'Av. Laranjal, 1200 - Cordeirópolis/SP', TRUE),
('Frigorífico Brasa Forte Ltda', 'Brasa Forte', '22.222.222/0001-22', 'pedidos@brasaforte.com', '(19) 3452-2202', 'Av. Major José Levy Sobrinho, 900 - Limeira/SP', FALSE),
('Pescados Rio Piracicaba Ltda', 'Pescados Piracicaba', '12.121.212/0001-12', 'vendas@pescadospiracicaba.com', '(19) 3422-1212', 'Rua do Porto, 45 - Piracicaba/SP', FALSE),
('Massas Nonna Rosa Ltda', 'Nonna Rosa', '13.131.313/0001-13', 'pedidos@nonnarosa.com', '(19) 3461-1313', 'Rua Treze de Maio, 780 - Americana/SP', FALSE),
('Bebidas Rio Claro Distribuidora Ltda', 'Bebidas Rio Claro', '88.888.888/0001-88', 'vendas@bebidasrc.com', '(19) 3534-8808', 'Av. 24-A, 1800 - Rio Claro/SP', FALSE);

INSERT INTO produto (nome_produto, descricao, preco, quantidade_minima, imagem, destaque, id_categoria, id_fornecedor) VALUES
('Carne Acebolada', 'Carne acebolada com arroz e batatas', 27.90, 30, '09_cardapio_carne_acebolada.png', TRUE, 1, 7),
('Bife à Parmegiana', 'Bife à parmegiana com arroz', 34.90, 30, '12_cardapio_bife_parmegiana.png', FALSE, 1, 7),
('Frango Grelhado', 'Frango grelhado com arroz e salada', 24.90, 30, '08_cardapio_frango_grelhado.png', TRUE, 2, 3),
('Risoto de Frango', 'Risoto de frango cremoso', 28.90, 30, '13_cardapio_risoto_frango.png', FALSE, 2, 3),
('Peixe Grelhado', 'Peixe grelhado com arroz e legumes', 32.90, 30, '11_cardapio_peixe_grelhado.png', TRUE, 3, 8),
('Lasanha Especial', 'Lasanha especial gratinada', 29.90, 30, '10_cardapio_lasanha.png', TRUE, 4, 9),
('Suco de Laranja 500ml', 'Suco natural de laranja', 8.90, 40, NULL, FALSE, 5, 6),
('Refrigerante Lata 350ml', 'Refrigerante sabor cola', 5.50, 40, NULL, FALSE, 5, 10),
('Água Mineral 500ml', 'Água mineral sem gás', 3.50, 40, NULL, FALSE, 5, 10),
('Pudim de Leite', 'Porção individual', 7.50, 20, NULL, FALSE, 6, 5),
('Salada de Frutas', 'Porção individual', 6.90, 20, NULL, FALSE, 6, 1),
('Mousse de Maracujá', 'Porção individual', 7.90, 20, NULL, FALSE, 6, 2);

INSERT INTO estoque (codigo_lote, quantidade_atual, data_validade, local_armazenamento, id_produto) VALUES
('L-CAR-01', 60, '2026-12-15', 'Freezer', 1),
('L-CAR-02', 40, '2026-12-22', 'Freezer', 1),
('L-BIF-01', 50, '2026-12-18', 'Freezer', 2),
('L-FRA-01', 80, '2026-12-10', 'Freezer', 3),
('L-FRA-02', 40, '2026-12-18', 'Freezer', 3),
('L-RIS-01', 45, '2026-12-12', 'Câmara Fria', 4),
('L-PEI-01', 15, '2026-12-20', 'Freezer', 5),
('L-LAS-01', 35, '2026-12-14', 'Câmara Fria', 6),
('L-SUC-01', 50, '2026-12-08', 'Geladeira', 7),
('L-REF-01', 200, '2027-05-10', 'Despensa', 8),
('L-REF-02', 100, '2027-06-15', 'Despensa', 8),
('L-AGU-01', 150, '2027-08-20', 'Despensa', 9),
('L-PUD-01', 25, '2026-12-09', 'Geladeira', 10),
('L-SAL-01', 12, '2026-12-06', 'Geladeira', 11);

INSERT INTO cliente (nome_cliente, tipo_cliente, cpf_cnpj, email, telefone, endereco, cidade, pontos_fidelidade) VALUES
('Metalúrgica Limeirense Ltda', 'Empresa', '12.345.678/0001-90', 'compras@metallimeirense.com', '(19) 3451-2001', 'Rua Boa Morte, 1200', 'Limeira', 820),
('Têxtil Americana S.A.', 'Empresa', '23.456.789/0001-01', 'rh@textilamericana.com', '(19) 3462-3002', 'Av. Brasil, 850', 'Americana', 560),
('Usina Açúcar Piracicaba Ltda', 'Empresa', '34.567.890/0001-12', 'refeitorio@usinapiracicaba.com', '(19) 3422-4003', 'Rod. SP-308, Km 15', 'Piracicaba', 310),
('Autopeças Rio Claro Ltda', 'Empresa', '45.678.901/0001-23', 'adm@autopecasrc.com', '(19) 3533-5004', 'Av. Visconde do Rio Claro, 455', 'Rio Claro', 240),
('Cerâmica Santa Gertrudes Ltda', 'Empresa', '56.789.012/0001-34', 'compras@ceramicasg.com', '(19) 3545-6005', 'Rua das Indústrias, 77', 'Santa Gertrudes', 90),
('Ana Paula Ferreira', 'Pessoa', '123.456.789-09', 'anapaula@email.com', '(19) 99812-7006', 'Rua Santa Cruz, 310', 'Limeira', 150),
('Carlos Eduardo Lima', 'Pessoa', '234.567.890-10', 'carlosedu@email.com', '(19) 99745-8007', 'Rua Tiradentes, 98', 'Americana', 60),
('Logística Anhanguera Ltda', 'Empresa', '67.890.123/0001-45', 'operacao@logisticaanhanguera.com', '(19) 3404-9008', 'Rod. Anhanguera, Km 140', 'Limeira', 410),
('Juliana Martins Souza', 'Pessoa', '345.678.901-21', 'juliana.souza@email.com', '(19) 99633-1009', 'Av. Campinas, 1500', 'Limeira', 30),
('Construtora Horizonte Ltda', 'Empresa', '78.901.234/0001-56', 'contato@construtorahorizonte.com', '(19) 3441-2010', 'Rua Barão de Campinas, 640', 'Limeira', 0),
('Fernanda Rocha', 'Pessoa', '456.789.012-32', 'fernanda.rocha@email.com', NULL, 'Rua Paulista, 220', 'Cordeirópolis', 0),
('Ricardo Nunes', 'Pessoa', '567.890.123-43', 'ricardo.nunes@email.com', NULL, 'Rua Sete de Setembro, 41', 'Limeira', 0);

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, data_pagamento, id_cliente) VALUES
('2026-11-03 10:15:00', '2026-11-03 12:00:00', 'ENTREGUE', 'PIX', '2026-11-03 12:00:00', 1),
('2026-11-05 09:30:00', '2026-11-05 11:45:00', 'ENTREGUE', 'Boleto', '2026-11-08 10:00:00', 2),
('2026-11-07 08:50:00', '2026-11-07 11:30:00', 'ENTREGUE', 'Cartão de Crédito', '2026-11-07 11:30:00', 3),
('2026-11-10 10:00:00', '2026-11-10 12:00:00', 'ENTREGUE', 'PIX', '2026-11-10 12:00:00', 4),
('2026-11-12 11:20:00', '2026-11-12 12:30:00', 'ENTREGUE', 'Cartão de Débito', '2026-11-12 12:30:00', 6),
('2026-11-14 09:10:00', '2026-11-14 11:30:00', 'CANCELADO', 'Boleto', NULL, 5),
('2026-11-18 10:40:00', '2026-11-18 12:15:00', 'ENTREGUE', 'PIX', '2026-11-18 12:15:00', 8),
('2026-11-21 08:30:00', '2026-11-27 11:45:00', 'EM PREPARO', 'Faturado 30 dias', NULL, 1),
('2026-11-24 10:05:00', '2026-11-27 12:00:00', 'EM PREPARO', 'PIX', '2026-11-24 10:05:00', 7),
('2026-11-26 09:00:00', '2026-11-28 12:00:00', 'PENDENTE', 'Cartão de Crédito', NULL, 9),
('2026-11-27 14:00:00', '2026-11-30 11:30:00', 'PENDENTE', 'PIX', NULL, 2),
('2026-11-28 08:15:00', '2026-12-01 12:00:00', 'PENDENTE', 'Dinheiro', NULL, 6);

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 3, 40, 24.90), (1, 8, 40, 5.50),
(2, 1, 60, 27.90), (2, 7, 30, 8.90),
(3, 3, 25, 24.90), (3, 6, 10, 29.90),
(4, 1, 35, 27.90), (4, 9, 35, 3.50),
(5, 4, 2, 28.90), (5, 11, 2, 6.90),
(6, 3, 50, 24.90),
(7, 5, 30, 32.90), (7, 9, 30, 3.50),
(8, 2, 45, 34.90), (8, 10, 45, 7.50),
(9, 3, 1, 24.90), (9, 11, 1, 6.90),
(10, 6, 1, 29.90),
(11, 5, 20, 32.90), (11, 4, 20, 28.90),
(12, 1, 2, 27.90), (12, 12, 2, 7.90);

-- LAST_INSERT_ID: cadastra um cliente novo e guarda o id dele numa variável, depois usa no pedido

INSERT INTO cliente (nome_cliente, tipo_cliente, cpf_cnpj, email, telefone, endereco, cidade) VALUES
('Carlos Silva', 'Pessoa', '789.012.345-65', 'carlos.silva@email.com', '(19) 99999-9999', 'Rua Santos Dumont, 15', 'Cordeirópolis');
SET @cliente_novo = LAST_INSERT_ID();

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, id_cliente) VALUES
('2026-11-29 11:00:00', '2026-11-30 12:00:00', 'PENDENTE', 'PIX', @cliente_novo);
SET @pedido_novo = LAST_INSERT_ID();

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(@pedido_novo, 6, 10, 29.90);

-- UPDATE: o pedido 8 foi entregue (NUNCA fazer UPDATE sem WHERE, senão muda de todo mundo)

SELECT *FROM pedido WHERE id_pedido = 8;

UPDATE pedido
SET status_pedido = 'ENTREGUE'
WHERE id_pedido = 8;

-- UPDATE com CASE: sobremesa mais barata que 7 reais sobe 10%, o resto sobe 5% (sobremesa não aparece no site)

UPDATE produto
SET preco = CASE
    WHEN preco < 7.00 THEN ROUND(preco * 1.10, 2)
    ELSE ROUND(preco * 1.05, 2)
END
WHERE id_categoria = 6;

-- exclusão lógica: a mousse saiu do cardápio, mas não apaga pq ela tá em pedido antigo, só desativa

UPDATE produto
SET ativo = FALSE
WHERE id_produto = 12;

-- DELETE: apaga o pedido que foi cancelado. primeiro os itens dele e depois o pedido, por causa da FOREIGN KEY

DELETE FROM item_pedido
WHERE id_pedido = 6;

DELETE FROM pedido
WHERE id_pedido = 6;

-- apagar um cliente que tem pedido não deixa, por causa da FOREIGN KEY. tira o -- pra ver o erro:
-- DELETE FROM cliente WHERE id_cliente = 1;

-- SELECT com AS pra dar apelido pras colunas

SELECT nome_cliente AS Cliente, telefone AS Contato FROM cliente;

-- DQL

-- DISTINCT mostra as cidades sem repetir

SELECT DISTINCT cidade FROM cliente;

-- WHERE filtra. só os produtos que custam mais de 20 reais

SELECT nome_produto, preco FROM produto WHERE preco > 20.00;

-- AND as duas coisas tem que ser verdade: pedidos entregues de novembro

SELECT id_pedido, status_pedido FROM pedido WHERE status_pedido = 'ENTREGUE' AND MONTH(data_pedido) = 11;

-- OR basta uma ser verdade: clientes de Limeira ou Americana

SELECT nome_cliente, cidade FROM cliente WHERE cidade = 'Limeira' OR cidade = 'Americana';

-- NOT é o contrário: clientes que não são de Limeira

SELECT nome_cliente, cidade FROM cliente WHERE NOT cidade = 'Limeira';

-- BETWEEN pega o intervalo: pedidos entre 01/11 e 15/11

SELECT id_pedido, data_pedido FROM pedido WHERE data_pedido BETWEEN '2026-11-01 00:00:00' AND '2026-11-15 23:59:59';

-- IN é tipo vários OR juntos: pedidos que ainda não saíram

SELECT id_pedido, status_pedido FROM pedido WHERE status_pedido IN ('PENDENTE', 'EM PREPARO');

-- LIKE pesquisa texto: o % é qualquer coisa e o _ é exatamente uma letra

SELECT nome_produto FROM produto WHERE nome_produto LIKE 'Pe_xe%';

-- IS NULL pega quem não tem telefone

SELECT nome_cliente, telefone FROM cliente WHERE telefone IS NULL;

-- COALESCE troca o NULL por um texto

SELECT nome_cliente, COALESCE(telefone, 'Não informado') AS telefone FROM cliente;

-- ORDER BY DESC do maior pro menor e LIMIT 3 pra mostrar só os 3 mais caros

SELECT nome_produto, preco FROM produto ORDER BY preco DESC LIMIT 3;

-- conta dentro da consulta: o preço com 10% de desconto, com ROUND pra 2 casas

SELECT nome_produto, preco, ROUND(preco * 0.90, 2) AS preco_com_desconto FROM produto;

-- funções de texto: UPPER deixa maiúsculo, LOWER minúsculo e CONCAT junta os textos

SELECT CONCAT(UPPER(nome_cliente), ' - ', LOWER(cidade)) AS cliente_cidade FROM cliente;

-- funções de data: DATE_FORMAT no formato daqui, DAY, MONTH e YEAR

SELECT id_pedido, DATE_FORMAT(data_pedido, '%d/%m/%Y %H:%i') AS data_do_pedido, DAY(data_pedido) AS dia, MONTH(data_pedido) AS mes, YEAR(data_pedido) AS ano FROM pedido;

-- funções de agrupamento: quantos produtos tem, o mais barato, o mais caro e a média

SELECT COUNT(*) AS total_produtos, MIN(preco) AS menor_preco, MAX(preco) AS maior_preco, ROUND(AVG(preco), 2) AS preco_medio FROM produto;

-- GROUP BY junta as linhas iguais: quantos clientes tem em cada cidade

SELECT cidade, COUNT(*) AS quantidade_clientes FROM cliente GROUP BY cidade;

-- HAVING filtra depois do GROUP BY (o WHERE filtra antes): clientes com 2 pedidos ou mais

SELECT id_cliente, COUNT(*) AS quantidade_pedidos FROM pedido GROUP BY id_cliente HAVING COUNT(*) >= 2;

-- INNER JOIN: os pedidos com o nome do cliente (P e C são apelidos pra ficar mais curto)

SELECT P.id_pedido, P.data_pedido, C.nome_cliente AS cliente, P.status_pedido
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente;

-- TCL
START TRANSACTION;

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, id_cliente) VALUES
('2026-11-29 09:20:00', '2026-12-01 12:00:00', 'PENDENTE', 'Boleto', 10);
SET @pedido_completo = LAST_INSERT_ID();

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(@pedido_completo, 3, 20, 24.90);

UPDATE estoque SET quantidade_atual = quantidade_atual - 20 WHERE codigo_lote = 'L-FRA-01';

COMMIT;

-- ROLLBACK: dobra o preço do frango sem querer e desfaz, continua R$ 24,90

START TRANSACTION;
UPDATE produto SET preco = preco * 2 WHERE id_produto = 3;
ROLLBACK;

SELECT nome_produto, preco FROM produto WHERE id_produto = 3;

-- o que tava errado na tabela PEDIDO_RESTAURANTE que a gente recebeu:
-- 1FN: produto1, produto2, produto3 eram colunas repetidas, agora cada produto é uma linha na item_pedido
-- 2FN: o nome do cliente depende só do pedido e o fornecedor só do produto, agora cada um tem a sua tabela
-- 3FN: o nome da categoria não se repete no produto, o produto guarda só o id_categoria
-- valor_total não é coluna, porque é só somar quantidade * preco_unitario dos itens

-- EXPLAIN mostra como o banco faz a busca ANTES e DEPOIS do índice, é só comparar a coluna key

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

CREATE INDEX idx_pedido_cliente_data ON pedido (id_cliente, data_pedido);

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';


-- O QUE CADA PÁGINA DO SITE USA

-- página cardápio: os pratos por categoria, na mesma ordem do site

SELECT C.nome_categoria AS categoria, P.nome_produto AS prato, P.preco, P.imagem
FROM produto AS P
INNER JOIN categoria AS C ON C.id_categoria = P.id_categoria
WHERE C.exibir_no_site = TRUE AND P.ativo = TRUE
ORDER BY C.ordem_site, P.nome_produto;

-- página inicial: os 4 pratos em destaque

SELECT nome_produto AS prato, preco, imagem FROM produto WHERE destaque = TRUE AND ativo = TRUE;

-- página sobre: os parceiros

SELECT nome_fantasia AS parceiro FROM fornecedor WHERE parceiro_site = TRUE;

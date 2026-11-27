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

CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade DECIMAL(10, 3) NOT NULL CHECK (quantidade > 0),
    preco_unitario_pedido DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);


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

-- Atualiza o pedido em status_pedido com o id 8 para entregue

UPDATE pedido
SET status_pedido = 'ENTREGUE'
WHERE id_pedido = 8;

-- Atualiza o produto em preco_unitario = preco_unitaria multiplicado por 1.05 nas categorias de Bebida

UPDATE produto
SET preco_unitario = preco_unitario * 1.05
WHERE categoria_produto = 'Bebida';

-- Atualiza o produto, onde se o produto for uma refeição o seu valor será vezes 1.03, e se for sobremesa sera vezes 1.10

UPDATE produto
SET preco_unitario = CASE
    WHEN categoria_produto = 'Refeição' THEN preco_unitario * 1.03
    WHEN categoria_produto = 'Sobremesa' THEN preco_unitario * 1.10
END
WHERE categoria_produto IN ('Refeição', 'Sobremesa');

-- Deleta o pedido com o id 6

DELETE FROM pedido
WHERE id_pedido = 6;

-- Mostra todos os atributos dentro da tabela

SELECT * FROM cliente;

-- Mostra os atributos com apelidos, vindo da tabela cliente

SELECT nome_cliente AS cliente, telefone AS contato FROM cliente;

-- Mostra todos os atributos da categoria_produto sem repetir eles

SELECT DISTINCT categoria_produto FROM produto;

-- Mostra o nome e o preço dos produtos que custam mais de 20 reais (WHERE filtra as linhas)

SELECT nome_produto, preco_unitario FROM produto WHERE preco_unitario > 20.00;

-- Mostra os pedidos que foram entregues E pagos no PIX (AND: as duas condições precisam ser verdadeiras)

SELECT id_pedido, status_pedido, forma_pagamento FROM pedido WHERE status_pedido = 'ENTREGUE' AND forma_pagamento = 'PIX';

-- Mostra os produtos que são Bebida OU Sobremesa (OR: basta uma condição ser verdadeira)

SELECT nome_produto, categoria_produto FROM produto WHERE categoria_produto = 'Bebida' OR categoria_produto = 'Sobremesa';

-- Mostra os pedidos feitos entre o dia 01/11 e o dia 15/11 (BETWEEN pega o intervalo entre dois valores)

SELECT id_pedido, data_pedido FROM pedido WHERE data_pedido BETWEEN '2026-11-01' AND '2026-11-15 23:59:59';

-- Mostra os pedidos que ainda não foram entregues, com status PENDENTE ou EM PREPARO (IN substitui vários OR)

SELECT id_pedido, status_pedido FROM pedido WHERE status_pedido IN ('PENDENTE', 'EM PREPARO');

-- Mostra os clientes que são empresas, ou seja, que o nome termina com Ltda (o % no LIKE significa qualquer texto antes)

SELECT nome_cliente FROM cliente WHERE nome_cliente LIKE '%Ltda';

-- Mostra os 3 produtos mais caros (ORDER BY DESC ordena do maior para o menor e LIMIT 3 mostra só 3 linhas)

SELECT nome_produto, preco_unitario FROM produto ORDER BY preco_unitario DESC LIMIT 3;

-- Mostra a quantidade de produtos, o menor preço, o maior preço e a média dos preços arredondada com 2 casas

SELECT COUNT(*) AS total_produtos, MIN(preco_unitario) AS menor_preco, MAX(preco_unitario) AS maior_preco, ROUND(AVG(preco_unitario), 2) AS preco_medio FROM produto;

-- Mostra quantos pedidos existem em cada status (GROUP BY junta as linhas que têm o mesmo status)

SELECT status_pedido, COUNT(*) AS quantidade FROM pedido GROUP BY status_pedido;

-- Mostra os clientes que fizeram 2 pedidos ou mais (HAVING filtra depois do GROUP BY)

SELECT id_cliente, COUNT(*) AS quantidade FROM pedido GROUP BY id_cliente HAVING COUNT(*) >= 2;

-- Mostra os pedidos junto com o nome do cliente (INNER JOIN liga a tabela pedido com a tabela cliente pelo id_cliente)

SELECT P.id_pedido, P.data_pedido, C.nome_cliente AS cliente, P.status_pedido
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente;

-- Mostra os itens de cada pedido com o nome do produto e o subtotal (quantidade vezes o preço), juntando 3 tabelas

SELECT P.id_pedido, PR.nome_produto AS produto, IP.quantidade, IP.preco_unitario_pedido,
    IP.quantidade * IP.preco_unitario_pedido AS subtotal
FROM pedido AS P
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
INNER JOIN produto AS PR ON PR.id_produto = IP.id_produto
ORDER BY P.id_pedido;

-- Mostra o valor total de cada pedido somando os itens (SUM), por isso não precisamos da coluna valor_total na tabela pedido

SELECT P.id_pedido, C.nome_cliente AS cliente,
    ROUND(SUM(IP.quantidade * IP.preco_unitario_pedido), 2) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente
ORDER BY valor_total DESC;

-- Mostra os clientes que nunca fizeram pedido (LEFT JOIN traz todos os clientes e IS NULL pega quem não tem pedido)

SELECT C.nome_cliente
FROM cliente AS C
LEFT JOIN pedido AS P ON P.id_cliente = C.id_cliente
WHERE P.id_pedido IS NULL;

-- Mostra os produtos com estoque abaixo da quantidade mínima (COALESCE troca o NULL por 0 quando o produto não tem lote)

SELECT PR.nome_produto AS produto, COALESCE(SUM(E.quantidade_atual), 0) AS estoque_total, PR.quantidade_minima
FROM produto AS PR
LEFT JOIN estoque AS E ON E.id_produto = PR.id_produto
GROUP BY PR.id_produto, PR.nome_produto, PR.quantidade_minima
HAVING estoque_total < PR.quantidade_minima;

-- Começa uma transação: daqui até o COMMIT, ou tudo é gravado junto ou nada é gravado

START TRANSACTION;

-- Cria um novo pedido para o cliente 10

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, forma_pagamento, id_cliente) VALUES
('2026-11-26 10:30:00', '2026-11-27 12:00:00', 'PENDENTE', 'BOLETO', 10);

-- Guarda na variável @novo_pedido o id do pedido que acabou de ser criado

SET @novo_pedido = LAST_INSERT_ID();

-- Coloca os itens dentro do novo pedido usando a variável @novo_pedido

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario_pedido) VALUES
(@novo_pedido, 1, 20, 25.65),
(@novo_pedido, 8, 20, 5.78);

-- Dá baixa de 20 unidades no estoque do prato executivo de frango

UPDATE estoque
SET quantidade_atual = quantidade_atual - 20
WHERE lote_estoque = 'L-PEF-01';

-- Confirma e grava tudo o que foi feito na transação

COMMIT;

-- Começa outra transação para testar o ROLLBACK

START TRANSACTION;

-- Dobra o preço do produto 3 por engano

UPDATE produto
SET preco_unitario = preco_unitario * 2
WHERE id_produto = 3;

-- Desfaz a alteração errada, o preço volta a ser o que era antes

ROLLBACK;

-- Mostra o preço do produto 3 para comprovar que ele não foi dobrado

SELECT nome_produto, preco_unitario FROM produto WHERE id_produto = 3;

-- Começa uma transação para testar o SAVEPOINT

START TRANSACTION;

-- Acerto certo: soma 10 kg no lote de feijão

UPDATE estoque SET quantidade_atual = quantidade_atual + 10 WHERE lote_estoque = 'L-FEJ-01';

-- Cria um ponto de retorno chamado acerto_feijao depois do acerto certo

SAVEPOINT acerto_feijao;

-- Acerto errado: zera o lote de refrigerante sem querer

UPDATE estoque SET quantidade_atual = 0 WHERE lote_estoque = 'L-REF-01';

-- Volta só até o ponto acerto_feijao, desfazendo o refrigerante e mantendo o feijão

ROLLBACK TO SAVEPOINT acerto_feijao;

-- Confirma a transação, ficando gravado só o acerto do feijão

COMMIT;

-- Mostra os dois lotes para comprovar: feijão com +10 e refrigerante com o valor de antes

SELECT lote_estoque, quantidade_atual FROM estoque WHERE lote_estoque IN ('L-FEJ-01', 'L-REF-01');

-- Mostra como o banco faz a busca ANTES de criar o índice (EXPLAIN)

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

-- Cria um índice nas colunas id_cliente e data_pedido para deixar essa busca mais rápida

CREATE INDEX idx_pedido_cliente_data ON pedido (id_cliente, data_pedido);

-- Mostra como o banco faz a busca DEPOIS do índice, compare as colunas key e rows com o EXPLAIN de antes

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

-- Mostra todos os índices que existem na tabela pedido

SHOW INDEX FROM pedido;

-- Cria uma VIEW, que guarda a consulta do valor total de cada pedido com um nome, para usar como se fosse uma tabela

CREATE VIEW vw_total_pedidos AS
SELECT P.id_pedido, C.nome_cliente AS cliente, P.status_pedido,
    ROUND(SUM(IP.quantidade * IP.preco_unitario_pedido), 2) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente, P.status_pedido;

-- Mostra o resultado da VIEW, do pedido de maior valor para o de menor

SELECT * FROM vw_total_pedidos ORDER BY valor_total DESC;

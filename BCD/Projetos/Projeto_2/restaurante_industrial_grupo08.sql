-- PINDORAMA - CULINÁRIA INDUSTRIAL (grupo 08)
-- banco do site da Pindorama, com um exemplo de cada tipo de comando que a gente viu nas aulas de BCD

-- apaga o banco se ele já existir e cria de novo do zero, assim dá pra rodar o arquivo quantas vezes quiser

DROP DATABASE IF EXISTS pindorama;
CREATE DATABASE pindorama;
USE pindorama;


-- AULAS 4 E 5 - DDL: CRIANDO AS TABELAS E OS RELACIONAMENTOS

-- as categorias do que a gente vende. exibir_no_site marca as 4 que aparecem no cardápio do site,
-- e ordem_site é a ordem que elas aparecem lá (carnes, aves, peixes, massas)

CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(40) NOT NULL UNIQUE,
    exibir_no_site BOOLEAN NOT NULL DEFAULT FALSE,
    ordem_site INT
);

-- tabela dos fornecedores. o parceiro_site é pra marcar quem aparece lá no site, na parte de parceiros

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

-- aqui ficam os ingredientes que a cozinha compra, tipo arroz, frango, queijo. cada um vem de um fornecedor (1:N)

CREATE TABLE insumo (
    id_insumo INT AUTO_INCREMENT PRIMARY KEY,
    nome_insumo VARCHAR(100) NOT NULL,
    unidade_medida VARCHAR(2) NOT NULL CHECK (unidade_medida IN ('KG', 'L', 'UN')),
    quantidade_minima DECIMAL(10, 3) NOT NULL DEFAULT 0 CHECK (quantidade_minima >= 0),
    id_fornecedor INT NOT NULL,
    CONSTRAINT fk_insumo_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor (id_fornecedor)
);

-- o estoque é por lote, cada lote tem a quantidade, a validade e onde tá guardado

CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    codigo_lote VARCHAR(20) NOT NULL UNIQUE,
    quantidade_atual DECIMAL(10, 3) NOT NULL CHECK (quantidade_atual >= 0),
    data_validade DATE NOT NULL,
    local_armazenamento VARCHAR(20) NOT NULL CHECK (local_armazenamento IN ('Despensa', 'Geladeira', 'Freezer', 'Câmara Fria')),
    id_insumo INT NOT NULL,
    CONSTRAINT fk_estoque_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo)
);

-- os produtos são o que a gente vende. imagem é o arquivo da foto na pasta img do site,
-- destaque marca os 4 pratos da página inicial e ativo é pra exclusão lógica (desativa sem apagar)

CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL UNIQUE,
    descricao VARCHAR(255) NOT NULL,
    preco DECIMAL(10, 2) NOT NULL CHECK (preco >= 0),
    imagem VARCHAR(255),
    destaque BOOLEAN NOT NULL DEFAULT FALSE,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    id_categoria INT NOT NULL,
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria (id_categoria)
);

-- a ficha técnica é tipo a receita: quanto de cada ingrediente vai em uma porção de cada prato.
-- é um relacionamento N:N entre produto e insumo, por isso a chave é composta (id_produto, id_insumo)

CREATE TABLE ficha_tecnica (
    id_produto INT NOT NULL,
    id_insumo INT NOT NULL,
    quantidade_por_porcao DECIMAL(10, 3) NOT NULL CHECK (quantidade_por_porcao > 0),
    PRIMARY KEY (id_produto, id_insumo),
    CONSTRAINT fk_ficha_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto),
    CONSTRAINT fk_ficha_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo)
);

-- clientes, pode ser empresa (CNPJ) ou pessoa (CPF). o telefone pode ficar vazio (NULL)
-- e os pontos de fidelidade são usados na function e na procedure de fidelidade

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

-- os pedidos. o status é ENUM, e botei um CHECK pra data de entrega não ficar antes da data do pedido

CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_pedido DATETIME NOT NULL,
    data_entrega DATETIME NOT NULL,
    status_pedido ENUM('PENDENTE', 'EM PREPARO', 'ENTREGUE', 'CANCELADO') NOT NULL DEFAULT 'PENDENTE',
    id_cliente INT NOT NULL,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente),
    CONSTRAINT ck_pedido_datas CHECK (data_entrega >= data_pedido)
);

-- o que tem dentro de cada pedido. o preço fica salvo aqui pq se o preço do produto mudar depois, o pedido antigo não muda junto.
-- o ON DELETE CASCADE faz os itens sumirem junto quando o pedido é apagado

CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario >= 0),
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);

-- as formas de pagamento ficam numa tabela separada

CREATE TABLE forma_pagamento (
    id_forma_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(40) NOT NULL UNIQUE
);

-- os pagamentos de cada pedido. data_pagamento vazia (NULL) quer dizer que ainda não foi pago

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_forma_pagamento INT NOT NULL,
    valor DECIMAL(10, 2) NOT NULL CHECK (valor > 0),
    data_pagamento DATETIME,
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_pagamento_forma FOREIGN KEY (id_forma_pagamento) REFERENCES forma_pagamento (id_forma_pagamento)
);

-- as mensagens que chegam pelo formulário da página de contato, os campos e os assuntos são os mesmos do site

CREATE TABLE mensagem_contato (
    id_mensagem INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(15),
    assunto VARCHAR(20) NOT NULL CHECK (assunto IN ('Fazer um pedido', 'Pedir um orçamento', 'Dúvidas', 'Outro assunto')),
    mensagem TEXT NOT NULL,
    data_envio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- AULA 6 - DML: INSERINDO DADOS (pelo menos 10 em cada tabela)

-- 10 categorias. as 4 primeiras são as do cardápio do site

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

-- 10 fornecedores, os 6 primeiros são os parceiros que aparecem no site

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

-- 12 ingredientes, cada um com o fornecedor dele

INSERT INTO insumo (nome_insumo, unidade_medida, quantidade_minima, id_fornecedor) VALUES
('Arroz branco tipo 1', 'KG', 50, 4),
('Feijão carioca', 'KG', 30, 4),
('Peito de frango', 'KG', 40, 3),
('Carne bovina (alcatra)', 'KG', 40, 7),
('Filé de tilápia', 'KG', 20, 8),
('Massa para lasanha', 'KG', 15, 9),
('Queijo muçarela', 'KG', 20, 5),
('Tomate', 'KG', 25, 1),
('Alface', 'UN', 30, 1),
('Batata', 'KG', 30, 2),
('Leite integral', 'L', 30, 5),
('Laranja', 'KG', 20, 6);

-- 14 lotes no estoque. deixei a tilápia e a alface abaixo do mínimo de propósito pra testar a consulta de estoque baixo

INSERT INTO estoque (codigo_lote, quantidade_atual, data_validade, local_armazenamento, id_insumo) VALUES
('L-ARR-01', 30, '2027-05-10', 'Despensa', 1),
('L-ARR-02', 40, '2027-06-15', 'Despensa', 1),
('L-FEI-01', 35, '2027-03-20', 'Despensa', 2),
('L-FRA-01', 25, '2026-12-10', 'Freezer', 3),
('L-FRA-02', 20, '2026-12-18', 'Freezer', 3),
('L-CAR-01', 45, '2026-12-15', 'Freezer', 4),
('L-TIL-01', 12, '2026-12-20', 'Freezer', 5),
('L-LAS-01', 18, '2027-02-01', 'Despensa', 6),
('L-QUE-01', 22, '2026-12-12', 'Geladeira', 7),
('L-TOM-01', 30, '2026-12-04', 'Geladeira', 8),
('L-ALF-01', 18, '2026-12-03', 'Geladeira', 9),
('L-BAT-01', 35, '2026-12-20', 'Despensa', 10),
('L-LEI-01', 40, '2026-12-08', 'Geladeira', 11),
('L-LAR-01', 25, '2026-12-06', 'Geladeira', 12);

-- 12 produtos. os 6 primeiros são os pratos do site, com o mesmo nome, preço e foto

INSERT INTO produto (nome_produto, descricao, preco, imagem, destaque, id_categoria) VALUES
('Carne Acebolada', 'Carne acebolada com arroz e batatas', 27.90, '09_cardapio_carne_acebolada.png', TRUE, 1),
('Bife à Parmegiana', 'Bife à parmegiana com arroz', 34.90, '12_cardapio_bife_parmegiana.png', FALSE, 1),
('Frango Grelhado', 'Frango grelhado com arroz e salada', 24.90, '08_cardapio_frango_grelhado.png', TRUE, 2),
('Risoto de Frango', 'Risoto de frango cremoso', 28.90, '13_cardapio_risoto_frango.png', FALSE, 2),
('Peixe Grelhado', 'Peixe grelhado com arroz e legumes', 32.90, '11_cardapio_peixe_grelhado.png', TRUE, 3),
('Lasanha Especial', 'Lasanha especial gratinada', 29.90, '10_cardapio_lasanha.png', TRUE, 4),
('Suco de Laranja 500ml', 'Suco natural de laranja', 8.90, NULL, FALSE, 5),
('Refrigerante Lata 350ml', 'Refrigerante sabor cola', 5.50, NULL, FALSE, 5),
('Água Mineral 500ml', 'Água mineral sem gás', 3.50, NULL, FALSE, 5),
('Pudim de Leite', 'Porção individual', 7.50, NULL, FALSE, 6),
('Salada de Frutas', 'Porção individual', 6.90, NULL, FALSE, 6),
('Mousse de Maracujá', 'Porção individual', 7.90, NULL, FALSE, 6);

-- a receita de cada prato, tipo o frango grelhado (3) leva 0,180 kg de frango, 0,120 kg de arroz e alface

INSERT INTO ficha_tecnica (id_produto, id_insumo, quantidade_por_porcao) VALUES
(1, 4, 0.180), (1, 1, 0.120), (1, 10, 0.100),
(2, 4, 0.180), (2, 7, 0.050), (2, 8, 0.050), (2, 1, 0.120),
(3, 3, 0.180), (3, 1, 0.120), (3, 9, 0.250),
(4, 3, 0.120), (4, 1, 0.150), (4, 7, 0.030),
(5, 5, 0.180), (5, 1, 0.120), (5, 8, 0.040),
(6, 6, 0.120), (6, 7, 0.080), (6, 8, 0.080), (6, 4, 0.100),
(7, 12, 0.600),
(10, 11, 0.150);

-- 12 clientes, umas empresas da região e umas pessoas. a Fernanda e o Ricardo tão sem telefone pra testar o NULL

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

-- 12 pedidos de novembro

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, id_cliente) VALUES
('2026-11-03 10:15:00', '2026-11-03 12:00:00', 'ENTREGUE', 1),
('2026-11-05 09:30:00', '2026-11-05 11:45:00', 'ENTREGUE', 2),
('2026-11-07 08:50:00', '2026-11-07 11:30:00', 'ENTREGUE', 3),
('2026-11-10 10:00:00', '2026-11-10 12:00:00', 'ENTREGUE', 4),
('2026-11-12 11:20:00', '2026-11-12 12:30:00', 'ENTREGUE', 6),
('2026-11-14 09:10:00', '2026-11-14 11:30:00', 'CANCELADO', 5),
('2026-11-18 10:40:00', '2026-11-18 12:15:00', 'ENTREGUE', 8),
('2026-11-21 08:30:00', '2026-11-27 11:45:00', 'EM PREPARO', 1),
('2026-11-24 10:05:00', '2026-11-27 12:00:00', 'EM PREPARO', 7),
('2026-11-26 09:00:00', '2026-11-28 12:00:00', 'PENDENTE', 9),
('2026-11-27 14:00:00', '2026-11-30 11:30:00', 'PENDENTE', 2),
('2026-11-28 08:15:00', '2026-12-01 12:00:00', 'PENDENTE', 6);

-- os itens de cada pedido: qual pedido, qual produto, quantos e por quanto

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

-- 10 formas de pagamento

INSERT INTO forma_pagamento (descricao) VALUES
('PIX'),
('Boleto'),
('Cartão de Crédito'),
('Cartão de Débito'),
('Dinheiro'),
('Vale-Refeição'),
('Vale-Alimentação'),
('Transferência Bancária'),
('Faturado 15 dias'),
('Faturado 30 dias');

-- 11 pagamentos, um pra cada pedido que não foi cancelado. o valor é a soma dos itens do pedido.
-- os que tão com data NULL ainda não foram pagos

INSERT INTO pagamento (id_pedido, id_forma_pagamento, valor, data_pagamento) VALUES
(1, 1, 1216.00, '2026-11-03 12:00:00'),
(2, 2, 1941.00, '2026-11-08 10:00:00'),
(3, 3, 921.50, '2026-11-07 11:30:00'),
(4, 1, 1099.00, '2026-11-10 12:00:00'),
(5, 4, 71.60, '2026-11-12 12:30:00'),
(7, 1, 1092.00, '2026-11-18 12:15:00'),
(8, 10, 1908.00, NULL),
(9, 1, 31.80, '2026-11-24 10:05:00'),
(10, 3, 29.90, NULL),
(11, 1, 1236.00, NULL),
(12, 5, 71.60, NULL);

-- 10 mensagens que chegaram pelo site

INSERT INTO mensagem_contato (nome, email, telefone, assunto, mensagem, data_envio) VALUES
('Metalúrgica Limeirense Ltda', 'compras@metallimeirense.com', '(19) 3451-2001', 'Fazer um pedido', 'Precisamos de 40 Carnes Aceboladas para sexta-feira.', '2026-11-18 08:40:00'),
('Têxtil Americana S.A.', 'rh@textilamericana.com', '(19) 3462-3002', 'Pedir um orçamento', 'Queremos um orçamento de coffee break para um treinamento de 30 pessoas.', '2026-11-19 11:15:00'),
('Carlos Eduardo Lima', 'carlosedu@email.com', '(19) 99745-8007', 'Fazer um pedido', 'Quero 1 Bife à Parmegiana e 1 Lasanha Especial para o almoço.', '2026-11-20 10:50:00'),
('Fernanda Rocha', 'fernanda.rocha@email.com', NULL, 'Dúvidas', 'Vocês entregam em Cordeirópolis?', '2026-11-21 16:20:00'),
('Usina Açúcar Piracicaba Ltda', 'refeitorio@usinapiracicaba.com', '(19) 3422-4003', 'Pedir um orçamento', 'Gostaríamos de uma proposta de restaurante industrial para 200 funcionários.', '2026-11-22 09:30:00'),
('Ricardo Nunes', 'ricardo.nunes@email.com', NULL, 'Outro assunto', 'Tenho interesse em trabalhar na cozinha de vocês.', '2026-11-23 14:05:00'),
('Logística Anhanguera Ltda', 'operacao@logisticaanhanguera.com', '(19) 3404-9008', 'Fazer um pedido', 'Pedido de 25 Peixes Grelhados e 25 Risotos de Frango para segunda.', '2026-11-24 07:55:00'),
('Ana Paula Ferreira', 'anapaula@email.com', '(19) 99812-7006', 'Fazer um pedido', 'Quero 2 Frangos Grelhados para amanhã ao meio-dia.', '2026-11-25 09:12:00'),
('Construtora Horizonte Ltda', 'contato@construtorahorizonte.com', '(19) 3441-2010', 'Pedir um orçamento', 'Gostaríamos de um orçamento de refeições para 80 funcionários.', '2026-11-26 14:30:00'),
('Marcos Oliveira', 'marcos.oliveira@email.com', NULL, 'Dúvidas', 'Vocês têm opções sem glúten?', '2026-11-27 10:05:00');


-- AULAS 6 E 7 - DML: ATUALIZANDO E APAGANDO

-- LAST_INSERT_ID: cadastra um cliente novo e guarda o id dele numa variável, depois usa no pedido

INSERT INTO cliente (nome_cliente, tipo_cliente, cpf_cnpj, email, telefone, endereco, cidade) VALUES
('Carlos Silva', 'Pessoa', '789.012.345-65', 'carlos.silva@email.com', '(19) 99999-9999', 'Rua Santos Dumont, 15', 'Cordeirópolis');
SET @cliente_novo = LAST_INSERT_ID();

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, id_cliente) VALUES
('2026-11-29 11:00:00', '2026-11-30 12:00:00', 'PENDENTE', @cliente_novo);
SET @pedido_novo = LAST_INSERT_ID();

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(@pedido_novo, 6, 10, 29.90);

-- UPDATE: o pedido 8 foi entregue (NUNCA fazer UPDATE sem WHERE, senão muda de todo mundo)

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

-- DELETE: apaga o pedido que foi cancelado, e por causa do ON DELETE CASCADE os itens dele somem junto

DELETE FROM pedido
WHERE id_pedido = 6;

-- apagar um cliente que tem pedido não deixa, por causa da FOREIGN KEY. tira o -- pra ver o erro:
-- DELETE FROM cliente WHERE id_cliente = 1;


-- AULA 8 - DQL: CONSULTAS

-- SELECT com AS pra dar apelido pras colunas

SELECT nome_cliente AS Cliente, telefone AS Contato FROM cliente;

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

-- NOW e DATEDIFF: quantos dias falta pra cada lote vencer

SELECT codigo_lote, data_validade, DATEDIFF(data_validade, NOW()) AS dias_para_vencer FROM estoque ORDER BY data_validade;

-- funções de agrupamento: quantos produtos tem, o mais barato, o mais caro e a média

SELECT COUNT(*) AS total_produtos, MIN(preco) AS menor_preco, MAX(preco) AS maior_preco, ROUND(AVG(preco), 2) AS preco_medio FROM produto;

-- GROUP BY junta as linhas iguais: quantos clientes tem em cada cidade

SELECT cidade, COUNT(*) AS quantidade_clientes FROM cliente GROUP BY cidade;

-- HAVING filtra depois do GROUP BY (o WHERE filtra antes): clientes com 2 pedidos ou mais

SELECT id_cliente, COUNT(*) AS quantidade_pedidos FROM pedido GROUP BY id_cliente HAVING COUNT(*) >= 2;

-- CASE separa os produtos em econômico, padrão e premium pelo preço

SELECT nome_produto, preco,
    CASE
        WHEN preco < 10 THEN 'Econômico'
        WHEN preco < 30 THEN 'Padrão'
        ELSE 'Premium'
    END AS faixa_de_preco
FROM produto
ORDER BY preco;

-- subconsulta: produtos mais caros que a média (o SELECT de dentro calcula a média primeiro)

SELECT nome_produto, preco FROM produto WHERE preco > (SELECT AVG(preco) FROM produto);

-- INNER JOIN: os pedidos com o nome do cliente (P e C são apelidos pra ficar mais curto)

SELECT P.id_pedido, P.data_pedido, C.nome_cliente AS cliente, P.status_pedido
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente;

-- LEFT JOIN traz todos os clientes, e o IS NULL pega quem nunca fez pedido

SELECT C.nome_cliente
FROM cliente AS C
LEFT JOIN pedido AS P ON P.id_cliente = C.id_cliente
WHERE P.id_pedido IS NULL;

-- RIGHT JOIN traz tudo da tabela da direita: ingredientes que não tão em nenhuma ficha técnica

SELECT I.nome_insumo
FROM ficha_tecnica AS FT
RIGHT JOIN insumo AS I ON I.id_insumo = FT.id_insumo
WHERE FT.id_produto IS NULL;

-- JOIN com 3 tabelas + SUM e GROUP BY: o valor total de cada pedido somando os itens

SELECT P.id_pedido, C.nome_cliente AS cliente, SUM(IP.quantidade * IP.preco_unitario) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente
ORDER BY valor_total DESC;


-- AULA 10 - TCL: TRANSAÇÕES

-- COMMIT: pedido completo (pedido + itens + pagamento + baixa no estoque), ou grava tudo ou não grava nada

START TRANSACTION;

INSERT INTO pedido (data_pedido, data_entrega, status_pedido, id_cliente) VALUES
('2026-11-29 09:20:00', '2026-12-01 12:00:00', 'PENDENTE', 10);
SET @pedido_completo = LAST_INSERT_ID();

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(@pedido_completo, 3, 20, 24.90),
(@pedido_completo, 8, 20, 5.50);

INSERT INTO pagamento (id_pedido, id_forma_pagamento, valor, data_pagamento) VALUES
(@pedido_completo, 2, 608.00, NULL);

-- tira do estoque o que os 20 frangos gastam: 20 x 0,180 kg de frango e 20 x 0,120 kg de arroz

UPDATE estoque SET quantidade_atual = quantidade_atual - 3.6 WHERE codigo_lote = 'L-FRA-01';
UPDATE estoque SET quantidade_atual = quantidade_atual - 2.4 WHERE codigo_lote = 'L-ARR-01';

COMMIT;

-- ROLLBACK desfaz: dobra o preço do frango grelhado sem querer e volta

START TRANSACTION;
UPDATE produto SET preco = preco * 2 WHERE id_produto = 3;
ROLLBACK;

-- confere que o frango continua R$ 24,90, igual no site

SELECT nome_produto, preco FROM produto WHERE id_produto = 3;

-- SAVEPOINT: soma 10 kg no feijão, cria um ponto de volta, zera o leite sem querer e volta só até o ponto.
-- o RELEASE apaga o ponto de volta depois que não precisa mais

START TRANSACTION;
UPDATE estoque SET quantidade_atual = quantidade_atual + 10 WHERE codigo_lote = 'L-FEI-01';
SAVEPOINT acerto_feijao;
UPDATE estoque SET quantidade_atual = 0 WHERE codigo_lote = 'L-LEI-01';
ROLLBACK TO SAVEPOINT acerto_feijao;
RELEASE SAVEPOINT acerto_feijao;
COMMIT;

-- confere: feijão com +10 e o leite do jeito que tava

SELECT codigo_lote, quantidade_atual FROM estoque WHERE codigo_lote IN ('L-FEI-01', 'L-LEI-01');

-- AUTOCOMMIT: mostra se tá ligado (1 = grava na hora), desliga, erra um preço, desfaz e liga de novo

SELECT @@autocommit;
SET autocommit = 0;
UPDATE produto SET preco = preco + 100 WHERE id_produto = 1;
ROLLBACK;
SET autocommit = 1;

-- confere que a carne acebolada continua R$ 27,90, igual no site

SELECT nome_produto, preco FROM produto WHERE id_produto = 1;


-- SOMATIVAS - ALTER TABLE

-- ADD: cria uma coluna de observação no pedido e preenche num pedido

ALTER TABLE pedido ADD COLUMN observacao VARCHAR(255);
UPDATE pedido SET observacao = 'Entregar na portaria 2' WHERE id_pedido = 10;

-- RENAME COLUMN: renomeia a coluna pra um nome mais claro

ALTER TABLE pedido RENAME COLUMN observacao TO observacao_entrega;

-- MODIFY: muda o tipo da coluna, aqui coloca uma opção nova no ENUM do status

ALTER TABLE pedido MODIFY status_pedido ENUM('PENDENTE', 'EM PREPARO', 'SAIU PARA ENTREGA', 'ENTREGUE', 'CANCELADO') NOT NULL DEFAULT 'PENDENTE';

-- DROP COLUMN: cria uma coluna de fax e apaga, pq ninguém usa mais fax

ALTER TABLE cliente ADD COLUMN fax VARCHAR(15);
ALTER TABLE cliente DROP COLUMN fax;

-- RENAME TABLE: troca o nome da tabela e depois volta, pq o site usa o nome mensagem_contato

RENAME TABLE mensagem_contato TO mensagens_site;
RENAME TABLE mensagens_site TO mensagem_contato;

-- DESCRIBE mostra como ficou a tabela pedido

DESCRIBE pedido;


-- AULA 11 - NORMALIZAÇÃO E ÍNDICES

-- 1FN: o pedido não tem produto1, produto2, produto3... cada item fica numa linha da item_pedido
-- 2FN: na item_pedido a chave é (id_pedido, id_produto) e a quantidade depende das duas juntas
-- 3FN: o nome da categoria não fica repetido no produto, fica só na tabela categoria
-- redundância que fica de propósito: o preco_unitario no item_pedido, pq o pedido antigo tem que continuar com o preço da época

-- EXPLAIN mostra como o banco faz a busca ANTES do índice

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

-- cria um índice no id_cliente e na data_pedido pra essa busca ficar mais rápida

CREATE INDEX idx_pedido_cliente_data ON pedido (id_cliente, data_pedido);

-- a mesma busca DEPOIS do índice, dá pra comparar as colunas key e rows com o de antes

EXPLAIN SELECT * FROM pedido WHERE id_cliente = 1 AND data_pedido >= '2026-11-01';

-- mostra os índices da tabela pedido

SHOW INDEX FROM pedido;


-- AULA 12 - VIEWS

-- VIEW simples: só os pratos do cardápio do site (categorias com exibir_no_site e produto ativo)

CREATE VIEW vw_cardapio AS
SELECT C.nome_categoria AS categoria, C.ordem_site, P.nome_produto AS prato, P.descricao, P.preco, P.imagem, P.destaque
FROM produto AS P
INNER JOIN categoria AS C ON C.id_categoria = P.id_categoria
WHERE C.exibir_no_site = TRUE AND P.ativo = TRUE;

-- usa a view como se fosse uma tabela, com WHERE e ORDER BY

SELECT prato, preco FROM vw_cardapio WHERE preco > 25.00 ORDER BY preco DESC;

-- VIEW com JOIN e GROUP BY: o total de cada pedido

CREATE VIEW vw_total_pedidos AS
SELECT P.id_pedido, C.nome_cliente AS cliente, P.status_pedido, SUM(IP.quantidade * IP.preco_unitario) AS valor_total
FROM pedido AS P
INNER JOIN cliente AS C ON C.id_cliente = P.id_cliente
INNER JOIN item_pedido AS IP ON IP.id_pedido = P.id_pedido
GROUP BY P.id_pedido, C.nome_cliente, P.status_pedido;

SELECT * FROM vw_total_pedidos ORDER BY valor_total DESC;

-- VIEW dos produtos ativos

CREATE VIEW vw_produtos_ativos AS
SELECT id_produto, nome_produto, preco
FROM produto
WHERE ativo = TRUE;

-- CREATE OR REPLACE troca a view que já existe. o WITH CHECK OPTION não deixa mudar pela view um produto pra fora dela

CREATE OR REPLACE VIEW vw_produtos_ativos AS
SELECT id_produto, nome_produto, preco, ativo
FROM produto
WHERE ativo = TRUE
WITH CHECK OPTION;

-- view atualizável: um UPDATE na view muda a tabela produto de verdade (a água passa a custar 4 reais)

UPDATE vw_produtos_ativos SET preco = 4.00 WHERE id_produto = 9;

-- tira o -- pra ver o erro do CHECK OPTION (desativar pela view faria o produto sair dela):
-- UPDATE vw_produtos_ativos SET ativo = FALSE WHERE id_produto = 1;

-- mostra as views do banco e como uma delas foi criada

SHOW FULL TABLES WHERE TABLE_TYPE = 'VIEW';
SHOW CREATE VIEW vw_cardapio;

-- DROP VIEW apaga uma view de teste

CREATE VIEW vw_teste AS SELECT nome_categoria FROM categoria;
DROP VIEW IF EXISTS vw_teste;


-- AULA 13 - STORED PROCEDURES

-- procedure sem parâmetro: lista os clientes ativos

DELIMITER $$
CREATE PROCEDURE listar_clientes_ativos()
BEGIN
    SELECT nome_cliente, cidade
    FROM cliente
    WHERE ativo = TRUE
    ORDER BY nome_cliente;
END $$
DELIMITER ;

CALL listar_clientes_ativos();

-- parâmetro IN (recebe um valor): lista os pratos de uma categoria do cardápio do site

DELIMITER $$
CREATE PROCEDURE listar_cardapio(IN p_categoria VARCHAR(40))
BEGIN
    SELECT prato, descricao, preco
    FROM vw_cardapio
    WHERE categoria = p_categoria
    ORDER BY preco;
END $$
DELIMITER ;

CALL listar_cardapio('Aves');

-- parâmetro OUT (devolve um valor numa variável): conta os produtos ativos

DELIMITER $$
CREATE PROCEDURE contar_produtos_ativos(OUT p_total INT)
BEGIN
    SELECT COUNT(*)
    INTO p_total
    FROM produto
    WHERE ativo = TRUE;
END $$
DELIMITER ;

CALL contar_produtos_ativos(@total);
SELECT @total;

-- parâmetro INOUT (recebe e devolve mudado): dá 25 pontos de bônus pra Juliana (cliente 9)

DELIMITER $$
CREATE PROCEDURE aplicar_bonus_fidelidade(INOUT p_pontos INT, IN p_bonus INT)
BEGIN
    SET p_pontos = p_pontos + p_bonus;
END $$
DELIMITER ;

SET @pontos = (SELECT pontos_fidelidade FROM cliente WHERE id_cliente = 9);
CALL aplicar_bonus_fidelidade(@pontos, 25);
UPDATE cliente SET pontos_fidelidade = @pontos WHERE id_cliente = 9;
SELECT @pontos;

-- DECLARE (variável local) + IF, ELSEIF e ELSE: classifica o estoque de um ingrediente comparando com o mínimo

DELIMITER $$
CREATE PROCEDURE classificar_estoque(IN p_id_insumo INT)
BEGIN
    DECLARE v_quantidade DECIMAL(10, 3);
    DECLARE v_minimo DECIMAL(10, 3);

    SELECT COALESCE(SUM(quantidade_atual), 0) INTO v_quantidade
    FROM estoque
    WHERE id_insumo = p_id_insumo;

    SELECT quantidade_minima INTO v_minimo
    FROM insumo
    WHERE id_insumo = p_id_insumo;

    IF v_quantidade = 0 THEN
        SELECT 'SEM ESTOQUE' AS situacao;
    ELSEIF v_quantidade < v_minimo THEN
        SELECT 'ESTOQUE BAIXO' AS situacao;
    ELSE
        SELECT 'ESTOQUE NORMAL' AS situacao;
    END IF;
END $$
DELIMITER ;

-- a tilápia (5) tá baixa

CALL classificar_estoque(5);

-- procedure de negócio com IN, OUT, DECLARE, IF, SIGNAL e transação:
-- faz o pedido completo de um prato (pedido + item + pagamento) e devolve o número do pedido

DELIMITER $$
CREATE PROCEDURE fazer_pedido_completo(
    IN p_id_cliente INT,
    IN p_id_produto INT,
    IN p_quantidade INT,
    IN p_id_forma_pagamento INT,
    OUT p_id_pedido INT
)
BEGIN
    DECLARE v_preco DECIMAL(10, 2);

    IF p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A quantidade precisa ser maior que zero';
    END IF;

    SELECT preco INTO v_preco
    FROM produto
    WHERE id_produto = p_id_produto
      AND ativo = TRUE;

    START TRANSACTION;

    INSERT INTO pedido (data_pedido, data_entrega, status_pedido, id_cliente)
    VALUES (NOW(), DATE_ADD(NOW(), INTERVAL 1 DAY), 'PENDENTE', p_id_cliente);

    SET p_id_pedido = LAST_INSERT_ID();

    INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario)
    VALUES (p_id_pedido, p_id_produto, p_quantidade, v_preco);

    INSERT INTO pagamento (id_pedido, id_forma_pagamento, valor, data_pagamento)
    VALUES (p_id_pedido, p_id_forma_pagamento, p_quantidade * v_preco, NULL);

    COMMIT;
END $$
DELIMITER ;

-- a usina (3) pede 10 peixes grelhados, faturado em 30 dias (forma 10)

CALL fazer_pedido_completo(3, 5, 10, 10, @pedido_usina);
SELECT * FROM vw_total_pedidos WHERE id_pedido = @pedido_usina;

-- tira o -- pra ver o SIGNAL da procedure barrando quantidade zero:
-- CALL fazer_pedido_completo(3, 5, 0, 10, @pedido_erro);

-- mostra as procedures do banco, como uma foi criada, e apaga com DROP PROCEDURE IF EXISTS

SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW CREATE PROCEDURE listar_cardapio;

DELIMITER $$
CREATE PROCEDURE procedure_teste()
BEGIN
    SELECT 'OLÁ, PINDORAMA!';
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS procedure_teste;


-- AULA 14 - FUNCTIONS E TRIGGERS

-- function simples: calcula o total de um item (preço x quantidade)

DELIMITER $$
CREATE FUNCTION calcular_total_item(p_preco DECIMAL(10, 2), p_quantidade INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$
DELIMITER ;

SELECT nome_produto, preco, calcular_total_item(preco, 3) AS total_3_unidades FROM produto;

-- function com IF: classifica o cliente pelos pontos de fidelidade

DELIMITER $$
CREATE FUNCTION classificar_fidelidade(p_pontos INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 500 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 200 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'BRONZE';
    END IF;
END $$
DELIMITER ;

SELECT nome_cliente, pontos_fidelidade, classificar_fidelidade(pontos_fidelidade) AS nivel FROM cliente;

-- function com variável local (DECLARE): devolve o total de um pedido somando os itens

DELIMITER $$
CREATE FUNCTION total_pedido(p_id_pedido INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(10, 2);

    SELECT COALESCE(SUM(quantidade * preco_unitario), 0) INTO v_total
    FROM item_pedido
    WHERE id_pedido = p_id_pedido;

    RETURN v_total;
END $$
DELIMITER ;

SELECT id_pedido, status_pedido, total_pedido(id_pedido) AS total FROM pedido;

-- TRIGGER BEFORE (roda antes de gravar, bom pra validar). usa o NEW, que é o valor que tá chegando,
-- e o SIGNAL barra o comando: não deixa cadastrar produto com preço zero ou negativo

DELIMITER $$
CREATE TRIGGER trg_produto_before_insert
BEFORE INSERT ON produto
FOR EACH ROW
BEGIN
    IF NEW.preco <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PREÇO DEVE SER MAIOR QUE ZERO';
    END IF;
END $$
DELIMITER ;

-- testando: o café coado tem preço certo, então entra

INSERT INTO produto (nome_produto, descricao, preco, id_categoria) VALUES
('Café Coado', 'Garrafa de 1 litro para o coffee break', 12.00, 10);

-- tira o -- pra ver o trigger barrando o preço negativo:
-- INSERT INTO produto (nome_produto, descricao, preco, id_categoria) VALUES ('Café Americano', 'Teste', -2.00, 10);

-- tabela da auditoria: guarda o preço antigo e o novo sempre que um produto muda de preço (quem preenche é o trigger aqui embaixo)

CREATE TABLE auditoria_preco (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    preco_anterior DECIMAL(10, 2),
    preco_novo DECIMAL(10, 2),
    alterado_em DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_auditoria_produto FOREIGN KEY (id_produto) REFERENCES produto (id_produto)
);

-- 10 mudanças de preço que já aconteceram (o histórico de antes do trigger existir)

INSERT INTO auditoria_preco (id_produto, preco_anterior, preco_novo, alterado_em) VALUES
(1, 25.90, 27.90, '2026-10-01 08:00:00'),
(2, 32.90, 34.90, '2026-10-01 08:00:00'),
(3, 22.90, 24.90, '2026-10-01 08:00:00'),
(4, 26.90, 28.90, '2026-10-01 08:00:00'),
(5, 30.90, 32.90, '2026-10-01 08:00:00'),
(6, 27.90, 29.90, '2026-10-01 08:00:00'),
(7, 7.90, 8.90, '2026-10-15 08:00:00'),
(8, 4.90, 5.50, '2026-10-15 08:00:00'),
(9, 2.90, 3.50, '2026-10-15 08:00:00'),
(10, 6.90, 7.50, '2026-10-15 08:00:00');

-- TRIGGER AFTER (roda depois de gravar, bom pra histórico). no UPDATE tem o OLD (como tava) e o NEW (como ficou):
-- toda vez que um preço muda, guarda o antigo e o novo na auditoria

DELIMITER $$
CREATE TRIGGER trg_produto_preco_update
AFTER UPDATE ON produto
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO auditoria_preco (id_produto, preco_anterior, preco_novo)
        VALUES (NEW.id_produto, OLD.preco, NEW.preco);
    END IF;
END $$
DELIMITER ;

-- testando: muda o preço do suco e olha a auditoria depois

UPDATE produto SET preco = 9.90 WHERE id_produto = 7;

SELECT * FROM auditoria_preco ORDER BY id_auditoria DESC;

-- mostra os triggers do banco

SHOW TRIGGERS;


-- O QUE CADA PÁGINA DO SITE USA

-- página cardápio: os pratos por categoria, na mesma ordem do site

SELECT categoria, prato, preco, imagem FROM vw_cardapio ORDER BY ordem_site, prato;

-- página inicial: os 4 pratos em destaque

SELECT prato, preco, imagem FROM vw_cardapio WHERE destaque = TRUE;

-- página sobre: os parceiros

SELECT nome_fantasia AS parceiro FROM fornecedor WHERE parceiro_site = TRUE;

-- página contato: quando alguém manda mensagem pelo formulário (a data fica a de agora sozinha)

INSERT INTO mensagem_contato (nome, email, telefone, assunto, mensagem) VALUES
('Juliana Martins Souza', 'juliana.souza@email.com', '(19) 99633-1009', 'Fazer um pedido', 'Quero 1 Risoto de Frango para hoje.');

SELECT nome, assunto, mensagem, data_envio FROM mensagem_contato ORDER BY data_envio DESC;

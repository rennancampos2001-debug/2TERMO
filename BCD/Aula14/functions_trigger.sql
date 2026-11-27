-- Active: 1795692916941@@127.0.0.1@3308@smartcoffee_procedures_rennan

-- Function: Armazena uma rotina criada dentro do MYSQL que recebe parâmetros, executa uma lógica e devolve um valor com RETURN
-- Exemplo de utilização:
-- Calculo de frete (valor do frete)
-- Escola (classificar médias com aprovado e reprovado)
-- Financeiro (calcular juros - valor corrigido)
-- Estoque (situação estoque - opções de checagem)

-- EX 0: Estrutura básica (modelo)
CREATE FUNCTION nome_funcao (parametro TIPO)
RETURNS TIPO_DE_RETORNO
DETERMINISTIC
BEGIN
    -- PROCESSAMENTO
    RETURN VALOR;
END $$
DELIMITER ;
-- obs: RETURNS: informa qual tipo será devlvido. RETURN informa o resultado devolvido

-- EX 1: Total de itens
DELIMITER $$

CREATE FUNCTION calcular_total_item
(p_preco DECIMAL(10,2), p_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$

DELIMITER ;

-- OBS: Agora a função pode ser usada como se fosse uma funçao nativa
SELECT nome, preco, calcular_total_item(preco, 3) AS total_3_Unidades
FROM produto;

-- EX 2: com decisão - base de fidelidade
CREATE FUNCTION classificar_fidelidade
(p_pontos INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 500 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 200 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'BRONZE';
    END IF;
END 
DELIMITER ;


SELECT nome, pontos_fidelidade, classificar_fidelidade(pontos_fidelidade) AS Nível
FROM cliente;

-- EX 3: EXEMPLO COM VARIAVEL LOCAL
DELIMITER $$
CREATE FUNCTION calcular_desconto 
(
    p_valor DECIMAL(10,2),
    p_pontos INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL (5,2);
    IF p_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSEIF p_pontos >= 200 THEN
        SET v_percentual = 0.05;
    ELSE
        SET v_percentual = 0.00;
    END IF;
    RETURN p_valor * v_percentual;
END $$
DELIMITER ;
-- OBS: DETERMINISTIC?
-- Uma função marcada como DETERMINISTIC declara que, para os mesmos valores de entrada, o resultado será o mesmo.

-- Comparação entre FUNCTION X PROCEDURE X VIEW
-- VIEW: SELECT ... FROM view - comsulta reutilizavel - vw_pedidos_abertos
-- PROCEDURE: CALL ... - processo com várias etapas - registrar_pedido
-- FUNCTION: dentro da expressão / SELECT - calculo ou classificação - calcular-desconto

-- ATIVIDADE AMPLIADA - AULAS 14 E 15

-- 1. Function calcular_total_item

DELIMITER $$

CREATE FUNCTION calcular_total_item2
(v_preco DECIMAL(10,2), v_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN v_preco * v_quantidade;
END $$

DELIMITER ;

-- 2. Function classificar_fidelidade

DELIMITER $$

CREATE FUNCTION classificar_fidelidade2
(p_pontos INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 1000 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 500 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'BRONZE';
    END IF;
END $$

DELIMITER ;

-- 3. Function calcular_desconto

DELIMITER $$
CREATE FUNCTION calcular_desconto2
(
    v_valor DECIMAL(10,2),
    v_pontos INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL (5,2);
    IF v_pontos >= 1000 THEN
        SET v_percentual = 0.20;
    ELSEIF v_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSE
        SET v_percentual = 0.05;
    END IF;
    RETURN v_valor * v_percentual;
END $$
DELIMITER ;

-- 4. Function situacao_estoque

DELIMITER $$
CREATE FUNCTION situacao_estoque
(
    P_quantidade INT
)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF P_quantidade > 50 THEN
        RETURN 'EM ESTOQUE';
    ELSEIF P_quantidade > 10 THEN
        RETURN 'POUCO ESTOQUE';
    ELSE
        RETURN 'SEM ESTOQUE';
    END IF;
END $$
DELIMITER ;


-- 5. Testar todas em SELECT

SELECT calcular_total_item2(50.00, 4) AS total_item;

SELECT 
    classificar_fidelidade2(1200) AS nivel_ouro,
    classificar_fidelidade2(750)  AS nivel_prata,
    classificar_fidelidade2(200)  AS nivel_bronze;

    SELECT calcular_desconto2(200.00, 1200) AS valor_desconto;

    SELECT 
    situacao_estoque(60) AS estoque_alto,
    situacao_estoque(25) AS estoque_baixo,
    situacao_estoque(5)  AS estoque_critico;
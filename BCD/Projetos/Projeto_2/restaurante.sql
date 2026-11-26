-- Active: 1795692916941@@127.0.0.1@3308@pindorama
create DATABASE pindorama;

use pindorama;

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    cpf_cnpj VARCHAR(18) UNIQUE NOT NULL,
    telefone VARCHAR(15) UNIQUE NOT NULL ,
    email VARCHAR(100) UNIQUE NOT NULL ,
    endereço VARCHAR(200) NOT NULL,
    nome_cliente VARCHAR(100) UNIQUE NOT NULL 
)
-- Cria a base de dados do projeto, caso ainda não exista.
CREATE DATABASE IF NOT EXISTS felixubershop;


-- Seleciona a base de dados para executar os comandos seguintes.
USE felixubershop;

-- Remove a tabela para permitir recriação limpa do esquema.
DROP TABLE IF EXISTS utilizadores;

-- Cria a tabela de utilizadores da aplicação.
CREATE TABLE utilizadores (
    -- Identificador interno único de cada utilizador.
    id INT AUTO_INCREMENT PRIMARY KEY,
    -- Nome visível do utilizador.
    nome VARCHAR(100) NOT NULL,
    -- Nome de utilizador usado no login.
    username VARCHAR(50) NOT NULL UNIQUE,
    -- Palavra-passe (versão atual sem hash para simplificação).
    password VARCHAR(100) NOT NULL,
    -- Perfil de acesso (CLIENTE, FUNCIONARIO, ADMIN).
    perfil VARCHAR(20) NOT NULL
);

-- Insere os utilizadores obrigatórios para testes e validação.
INSERT INTO utilizadores (nome, username, password, perfil) VALUES
('Cliente', 'cliente', 'cliente', 'CLIENTE'),
('Funcionario', 'funcionario', 'funcionario', 'FUNCIONARIO'),
('Administrador', 'admin', 'admin', 'ADMIN');
-- Cria a base de dados do projeto, caso ainda não exista.
CREATE DATABASE IF NOT EXISTS felixubershop DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Seleciona a base de dados
USE felixubershop;

-- Remove tabelas 
DROP TABLE IF EXISTS encomenda_linhas;
DROP TABLE IF EXISTS encomendas;
DROP TABLE IF EXISTS auditoria_carteira;
DROP TABLE IF EXISTS carteiras;
DROP TABLE IF EXISTS promocoes;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS utilizadores;

-- Guarda os utilizadores e o respetivo perfil de acesso.
CREATE TABLE utilizadores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash CHAR(64) NOT NULL,
    perfil ENUM('CLIENTE', 'FUNCIONARIO', 'ADMIN') NOT NULL DEFAULT 'CLIENTE',
    email VARCHAR(120),
    telefone VARCHAR(30),
    morada VARCHAR(180),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Carteiras individuais e carteira especial da FelixUberShop.
CREATE TABLE carteiras (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilizador_id INT NULL,
    nome VARCHAR(100) NOT NULL,
    saldo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tipo ENUM('CLIENTE', 'LOJA') NOT NULL DEFAULT 'CLIENTE',
    ativa BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (utilizador_id) REFERENCES utilizadores(id)
);

-- Produtos disponíveis para encomenda.
CREATE TABLE produtos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    categoria VARCHAR(60) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

-- Informações e promoções dinâmicas geridas por administradores.
CREATE TABLE promocoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilizador_id INT NOT NULL,
    titulo VARCHAR(100) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    destaque VARCHAR(30) NOT NULL,
    data_fim DATE NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (utilizador_id) REFERENCES utilizadores(id)
);

-- Cabeçalho de cada encomenda.
CREATE TABLE encomendas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(40) NOT NULL UNIQUE,
    cliente_id INT NOT NULL,
    criado_por_id INT NOT NULL,
    data_encomenda DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('PENDENTE', 'PAGA', 'CANCELADA') NOT NULL DEFAULT 'PAGA',
    total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    observacoes VARCHAR(255),
    FOREIGN KEY (cliente_id) REFERENCES utilizadores(id),
    FOREIGN KEY (criado_por_id) REFERENCES utilizadores(id)
);

-- Linhas de produto associadas a cada encomenda.
CREATE TABLE encomenda_linhas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    encomenda_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (encomenda_id) REFERENCES encomendas(id),
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

-- Auditoria das operações efetuadas sobre carteiras.
CREATE TABLE auditoria_carteira (
    id INT AUTO_INCREMENT PRIMARY KEY,
    data_operacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacao VARCHAR(30) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    carteira_origem_id INT NULL,
    carteira_destino_id INT NULL,
    utilizador_id INT NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    FOREIGN KEY (carteira_origem_id) REFERENCES carteiras(id),
    FOREIGN KEY (carteira_destino_id) REFERENCES carteiras(id),
    FOREIGN KEY (utilizador_id) REFERENCES utilizadores(id)
);

-- Utilizadores obrigatórios: password é o SHA-256 da password indicada no enunciado.
-- Username e password iguais para testes
INSERT INTO utilizadores (id, nome, username, password_hash, perfil, email, telefone, morada) VALUES
(1, 'Cliente', 'cliente', 'a60b85d409a01d46023f90741e01b79543a3cb1ba048eaefbe5d7a63638043bf', 'CLIENTE', 'cliente@felixubershop.pt', '910000001', 'Rua do Cliente 1'),
(2, 'Funcionario', 'funcionario', '24d96a103e8552cb162117e5b94b1ead596b9c0a94f73bc47f7d244d279cacf2', 'FUNCIONARIO', 'funcionario@felixubershop.pt', '910000002', 'Rua do Funcionario 2'),
(3, 'Administrador', 'admin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 'ADMIN', 'admin@felixubershop.pt', '910000003', 'Rua do Admin 3');

INSERT INTO carteiras (id, utilizador_id, nome, saldo, tipo) VALUES
(1, 1, 'Carteira Cliente', 75.00, 'CLIENTE'),
(2, 2, 'Carteira Funcionario', 0.00, 'CLIENTE'),
(3, 3, 'Carteira Administrador', 0.00, 'CLIENTE'),
(4, NULL, 'Carteira FelixUberShop', 0.00, 'LOJA');

INSERT INTO produtos (nome, categoria, descricao, preco, stock) VALUES
('Maçã Fuji 1kg', 'Fruta', 'Maçã nacional embalada em saco de 1kg.', 2.39, 45),
('Banana Madeira 1kg', 'Fruta', 'Banana da Madeira madura e selecionada.', 1.89, 60),
('Tomate Cacho 1kg', 'Legumes', 'Tomate fresco para saladas e confeção.', 2.15, 35),
('Leite Meio Gordo 1L', 'Laticínios', 'Leite UHT meio gordo em embalagem familiar.', 0.95, 120),
('Queijo Flamengo 200g', 'Laticínios', 'Queijo fatiado para sandes e refeições rápidas.', 1.79, 80),
('Arroz Agulha 1kg', 'Mercearia', 'Arroz agulha branco de cozedura solta.', 1.29, 95),
('Massa Esparguete 500g', 'Mercearia', 'Massa seca de trigo duro.', 0.89, 100),
('Peito de Frango 1kg', 'Talho', 'Peito de frango fresco embalado.', 6.49, 25),
('Salmão Posta 500g', 'Peixaria', 'Postas de salmão fresco para grelhar.', 7.95, 18),
('Detergente Roupa 40 doses', 'Casa', 'Detergente líquido para roupa.', 8.90, 30);

INSERT INTO promocoes (utilizador_id, titulo, descricao, destaque, data_fim, ativo) VALUES
(3, 'Fresh Week', 'Desconto imediato em frutas e legumes selecionados.', '-20%', '2026-06-15', TRUE),
(3, 'Snacks e Bebidas', 'Leva 2 e paga 1 em artigos de conveniência selecionados.', '2x1', '2026-06-20', TRUE),
(3, 'Higiene e Casa', 'Campanha especial em detergentes e produtos de limpeza.', '-25%', '2026-06-30', TRUE);

INSERT INTO auditoria_carteira (operacao, valor, carteira_origem_id, carteira_destino_id, utilizador_id, descricao) VALUES
('CARREGAMENTO', 75.00, NULL, 1, 1, 'Saldo inicial do cliente de demonstração.');

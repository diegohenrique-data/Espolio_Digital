-- 1. Criação do Banco (se não existir)
CREATE DATABASE IF NOT EXISTS espoliodigital;
USE espoliodigital;

-- Limpeza de tabelas antigas para recriar do zero (Cuidado: apaga dados existentes!)
DROP TABLE IF EXISTS solicitacao_liberacao;
DROP TABLE IF EXISTS ativodigital;
DROP TABLE IF EXISTS herdeiro;
DROP TABLE IF EXISTS usuario;

-- --------------------------------------------------------

-- 2. Tabela de USUÁRIOS (Quem acessa o sistema)
CREATE TABLE usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) NOT NULL UNIQUE, -- Apenas números (11 dígitos)
    senha_hash VARCHAR(255) NOT NULL,
    palavra_chave_hash VARCHAR(255) NOT NULL,
    foto_perfil MEDIUMBLOB NULL -- Foto em bytes
);

-- --------------------------------------------------------

-- 3. Tabela de HERDEIROS (Lista de contatos que o usuário cadastrou)
CREATE TABLE herdeiro (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_titular INT NOT NULL, -- Quem cadastrou
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL, -- CPF do herdeiro (pode ter pontuação ou não, deixei 14 por segurança)
    parentesco VARCHAR(50),
    FOREIGN KEY (id_usuario_titular) REFERENCES usuario(id) ON DELETE CASCADE
);

-- --------------------------------------------------------

-- 4. Tabela de ATIVOS DIGITAIS (As heranças: contas, cripto, mensagens)
CREATE TABLE ativodigital (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_titular INT NOT NULL, -- Dono da conta
    id_herdeiro INT NOT NULL,        -- Quem vai receber
    tipo_ativodigital VARCHAR(50) NOT NULL, -- ex: facebook, instagram, crypto, mensagem
    
    -- Campos de dados (Criptografados no Java antes de salvar)
    login VARCHAR(255),       -- Login geralmente fica visível
    senha VARCHAR(255),       -- Criptografado
    frase_recuperacao TEXT,   -- Criptografado
    mensagem TEXT,            -- Criptografado
    
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (id_usuario_titular) REFERENCES usuario(id) ON DELETE CASCADE,
    FOREIGN KEY (id_herdeiro) REFERENCES herdeiro(id) ON DELETE CASCADE
);

-- --------------------------------------------------------

-- 5. Tabela de SOLICITAÇÕES (O processo de liberar a herança)
CREATE TABLE solicitacao_liberacao (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_ativo INT NOT NULL,
    id_usuario_solicitante INT NOT NULL, -- O herdeiro (usuário logado) que pediu
    data_solicitacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'PENDENTE', -- PENDENTE, APROVADO, REJEITADO
    caminho_documento VARCHAR(255), -- Nome do arquivo PDF enviado
    
    FOREIGN KEY (id_ativo) REFERENCES ativodigital(id) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario_solicitante) REFERENCES usuario(id) ON DELETE CASCADE
);
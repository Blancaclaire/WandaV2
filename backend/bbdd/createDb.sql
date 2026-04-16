-- Eliminar tablas si existen (orden inverso por FKs)
DROP TABLE IF EXISTS TRANSACTION_SPLITS;
DROP TABLE IF EXISTS TRANSACTIONS;
DROP TABLE IF EXISTS OBJECTIVES;
DROP TABLE IF EXISTS ACCOUNT_USERS;
DROP TABLE IF EXISTS ACCOUNTS;
DROP TABLE IF EXISTS USERS;

-- 1. TABLA DE USUARIOS
CREATE TABLE USERS (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'User'
);

-- 2. TABLA DE CUENTAS
CREATE TABLE ACCOUNTS (
    account_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    account_type VARCHAR(20) NOT NULL CHECK (account_type IN ('personal', 'joint')),
    amount DECIMAL(18, 2) DEFAULT 0.00,
    weekly_budget DECIMAL(18, 2),
    monthly_budget DECIMAL(18, 2),
    account_picture_url VARCHAR(255),
    creation_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. TABLA INTERMEDIA USUARIOS-CUENTAS
CREATE TABLE ACCOUNT_USERS (
    user_id INT NOT NULL REFERENCES USERS(user_id) ON DELETE CASCADE,
    account_id INT NOT NULL REFERENCES ACCOUNTS(account_id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, account_id)
);

-- 4. TABLA DE OBJETIVOS
CREATE TABLE OBJECTIVES (
    objective_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES ACCOUNTS(account_id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    target_amount DECIMAL(18, 2) NOT NULL,
    current_save DECIMAL(18, 2) DEFAULT 0.00,
    deadline DATE,
    is_completed BOOLEAN DEFAULT FALSE,
    is_archived BOOLEAN DEFAULT FALSE
);

-- 5. TABLA DE TRANSACCIONES
CREATE TABLE TRANSACTIONS (
    transaction_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES ACCOUNTS(account_id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES USERS(user_id),
    category VARCHAR(50) NOT NULL, 
    objective_id INT REFERENCES OBJECTIVES(objective_id) ON DELETE SET NULL, 
    amount DECIMAL(18, 2) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL CHECK (transaction_type IN ('income', 'expense', 'saving')),
    concept VARCHAR(255),
    transaction_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    is_recurring BOOLEAN DEFAULT FALSE,
    frequency VARCHAR(20) CHECK (frequency IN ('monthly', 'weekly', 'annual')),
    end_date DATE,
    split_type VARCHAR(20) NOT NULL CHECK (split_type IN ('individual', 'contribution', 'divided')),
    last_execution_date TIMESTAMPTZ
);

-- 6. TABLA DE REPARTO (SPLITS)
CREATE TABLE TRANSACTION_SPLITS (
    split_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES USERS(user_id),
    transaction_id INT NOT NULL REFERENCES TRANSACTIONS(transaction_id) ON DELETE CASCADE,
    amount_assigned DECIMAL(18, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'settled')),
    paid_at TIMESTAMPTZ
);

-- Datos iniciales
INSERT INTO USERS (name, email, password, role) 
VALUES ('Admin', 'admin@gmail.com', '$2a$11$FPiUn.1ESFq4b7TcsiUVAuZipE0RS7rIHj9SuZwVltLzqpqeeRseO', 'Admin');
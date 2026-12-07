-- =====================================================
-- BASE DE DATOS: CYBER_DB
-- Proxecto ASIR - Cyber multidisciplinar
-- SGBD: MariaDB
-- =====================================================

CREATE DATABASE IF NOT EXISTS cyber_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE cyber_db;

-- =====================================================
-- 1. TÁBOA: USUARIO
-- =====================================================

CREATE TABLE usuario (
	id_usuario INT AUTO_INCREMENT PRIMARY KEY,
	nome VARCHAR(60) NOT NULL,
	apelidos VARCHAR(100) NOT NULL,
	email VARCHAR(150) NOT NULL UNIQUE,
	telefono VARCHAR(20),
	password_hash VARCHAR(255) NOT NULL,
	tipo_usuario ENUM('CLIENTE', 'EMPREGADO') NOT NULL DEFAULT 'CLIENTE',
	activo BOOLEAN NOT NULL DEFAULT TRUE,
	data_rexistro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================
-- 2. TÁBOA: PLAN
-- =====================================================

CREATE TABLE plan (
	id_plan INT AUTO_INCREMENT PRIMARY KEY,
	nome VARCHAR(60) NOT NULL UNIQUE,
	descricion TEXT,
	cota_gb INT NOT NULL,
	activo BOOLEAN NOT NULL DEFAULT TRUE,

	CONSTRAINT chk_cota CHECK (cota_gb >= 0)
) ENGINE=InnoDB;

-- =====================================================
-- 3. TÁBOA: SUBSCRICION
-- =====================================================

CREATE TABLE subscricion (
	id_subscricion INT AUTO_INCREMENT PRIMARY KEY,
	id_usuario INT NOT NULL,
	id_plan INT NOT NULL,
	data_inicio DATE NOT NULL,
	data_fin DATE,
	estado ENUM('ACTIVA', 'CADUCADA', 'CANCELADA') NOT NULL DEFAULT 'ACTIVA',

	CONSTRAINT fk_subscricion_usuario
		FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CONSTRAINT fk_subscricion_plan
		FOREIGN KEY (id_plan) REFERENCES plan(id_plan)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CONSTRAINT chk_datas_subscricion
		CHECK (data_fin IS NULL OR data_fin >= data_inicio),

	INDEX idx_subscricion_usuario (id_usuario),
	INDEX idx_subscricion_plan (id_plan)
) ENGINE=InnoDB;

-- =====================================================
-- 4. TÁBOA: POSTO
-- =====================================================

CREATE TABLE posto (
	id_posto INT AUTO_INCREMENT PRIMARY KEY,
	codigo VARCHAR(20) NOT NULL UNIQUE,
	tipo_posto ENUM ('VDI','PRO_STREAMER','PRO_COMPETITIVO','BYOD') NOT NULL,
	zona VARCHAR(60),
	direccion_ip VARCHAR(45) UNIQUE,
	activo BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- =====================================================
-- 5. TÁBOA: SESION
-- =====================================================

CREATE TABLE sesion (
	id_sesion INT AUTO_INCREMENT PRIMARY KEY,
	id_usuario INT NOT NULL,
	id_posto INT NOT NULL,
	data_inicio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	data_fin DATETIME,
	estado ENUM('ACTIVA', 'FINALIZADA', 'INTERROMPIDA') NOT NULL DEFAULT 'ACTIVA',

	CONSTRAINT fk_sesion_usuario
		FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CONSTRAINT fk_sesion_posto
		FOREIGN KEY (id_posto) REFERENCES posto(id_posto)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,
	CONSTRAINT chk_datas_sesion CHECK (data_fin IS NULL OR data_fin >= data_inicio),

	INDEX idx_sesion_usuario (id_usuario),
	INDEX idx_sesion_posto (id_posto),
	INDEX idx_sesion_data (data_inicio)
) ENGINE=InnoDB;

-- =====================================================
-- 6. TÁBOA: TARIFA
-- =====================================================

CREATE TABLE tarifa (
	id_tarifa INT AUTO_INCREMENT PRIMARY KEY,
	nome VARCHAR(60) NOT NULL,
	tipo_posto ENUM('VDI','PRO_STREAMER','PRO_COMPETITIVO','BYOD') NOT NULL,
	prezo_hora DECIMAL(10,2) NOT NULL,
	unidade_cobro ENUM('POSTO', 'PERSOA') NOT NULL DEFAULT 'POSTO',
	min_persoas INT NOT NULL DEFAULT 1,
	descricion TEXT,
	activa BOOLEAN NOT NULL DEFAULT TRUE,

	CONSTRAINT chk_prezo_hora CHECK (prezo_hora >= 0),
	CONSTRAINT chk_min_persoas CHECK (min_persoas >= 1),

	UNIQUE (nome, tipo_posto)
) ENGINE=InnoDB;

-- =====================================================
-- 7. TÁBOA: RESERVA
-- =====================================================

CREATE TABLE reserva (
	id_reserva INT AUTO_INCREMENT PRIMARY KEY,
	id_usuario INT NOT NULL,
	id_posto INT NOT NULL,
	id_tarifa INT NOT NULL,
	data_inicio DATETIME NOT NULL,
	data_fin DATETIME NOT NULL,
	numero_persoas INT NOT NULL DEFAULT 1,
	prezo_hora_aplicado DECIMAL(10,2) NOT NULL,
	unidade_cobro_aplicada ENUM('POSTO', 'PERSOA') NOT NULL DEFAULT 'POSTO',
	estado ENUM('PENDENTE','CONFIRMADA','CANCELADA','COMPLETADA')
		NOT NULL DEFAULT 'PENDENTE',
	data_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

	CONSTRAINT fk_reserva_usuario
		FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,

	CONSTRAINT fk_reserva_posto
		FOREIGN KEY (id_posto) REFERENCES posto(id_posto)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,

	CONSTRAINT fk_reserva_tarifa
		FOREIGN KEY (id_tarifa) REFERENCES tarifa(id_tarifa)
		ON DELETE RESTRICT
		ON UPDATE CASCADE,

	CONSTRAINT chk_datas_reserva CHECK (data_fin > data_inicio),

	CONSTRAINT chk_persoas_reserva CHECK (numero_persoas >= 1),

	CONSTRAINT chk_prezo_reserva CHECK (prezo_hora_aplicado >= 0),

	INDEX idx_reserva_usuario (id_usuario),
	INDEX idx_reserva_posto (id_posto),
	INDEX idx_reserva_tarifa (id_tarifa),
	INDEX idx_reserva_datas (data_inicio, data_fin)
) ENGINE=InnoDB;

-- =====================================================
-- DATOS INICIAIS:	PLANS DE SUBSCRICION E
-- 			TARIFAS POR TIPO DE POSTO
-- =====================================================

INSERT INTO plan (nome, descricion, cota_gb)
VALUES
(
	'Estándar','Perfil volátil local con borrado ao pechar sesión',0
),
(
	'Básico','Almacenamento persoal para configuracións e proxectos.',10
),
(
	'Pro','Almacenamento para partidas, clips e configuracións.',50
),
(
	'Premium','Almacenamento avanzado para edición e renderizado.',100
);

-- =====================================================
-- DATOS INICIAIS: TARIFAS POR TIPO DE POSTO
-- =====================================================

INSERT INTO tarifa
(nome, tipo_posto, prezo_hora, unidade_cobro,min_persoas, descricion)
VALUES
(
	'Tarifa VDI','VDI',2.50,'POSTO',1,'Aluguer por hora dun posto VDI.'
),
(
	'Tarifa PRO Streamer','PRO_STREAMER',5.00,'POSTO',1,'Aluguer por hora dunha sala PRO-Streamer.'
),
(
	'Tarifa PRO Competitivo','PRO_COMPETITIVO',3.50,'PERSOA',3,'Prezo por persoa e hora. Reserva mínima de tres persoas.'
),
(
	'Tarifa BYOD','BYOD',2.50,'POSTO',1,'Aluguer por hora dun posto da zona BYOD.'
);

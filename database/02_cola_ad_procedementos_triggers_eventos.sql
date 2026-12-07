-- =====================================================
-- Cola de peticións cara á Active Directory
-- =====================================================
CREATE TABLE cola_ad (
	id_cola INT AUTO_INCREMENT PRIMARY KEY,
	id_usuario INT NOT NULL,
	accion ENUM('CREAR','DESACTIVAR','CAMBIAR_PLAN') NOT NULL,
	estado ENUM('PENDENTE','PROCESADO','ERRO') NOT NULL DEFAULT 'PENDENTE',
	data_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	data_proceso DATETIME NULL,
	mensaxe VARCHAR(255) NULL,

	CONSTRAINT fk_cola_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
		ON DELETE CASCADE,

	INDEX idx_cola_estado (estado)
) ENGINE=InnoDB;

DELIMITER //

-- =====================================================
-- Alta de cliente: usuario + subscrición nunha transacción
-- =====================================================
CREATE PROCEDURE sp_alta_cliente(
	IN p_nome VARCHAR(60), IN p_apelidos VARCHAR(100),
	IN p_email VARCHAR(150), IN p_telefono VARCHAR(20),
	IN p_password_hash VARCHAR(255), IN p_id_plan INT)
BEGIN
	DECLARE v_id INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;
	START TRANSACTION;
		INSERT INTO usuario (nome, apelidos, email, telefono, password_hash)
		VALUES (p_nome, p_apelidos, p_email, p_telefono, p_password_hash);
		SET v_id = LAST_INSERT_ID();
		INSERT INTO subscricion (id_usuario, id_plan, data_inicio)
		VALUES (v_id, p_id_plan, CURDATE());
	COMMIT;
END//

-- =====================================================
-- Disparadores que alimentan a cola de Active Directory
-- =====================================================
CREATE TRIGGER trg_usuario_alta AFTER INSERT ON usuario
FOR EACH ROW
BEGIN
	IF NEW.tipo_usuario = 'CLIENTE' THEN
		INSERT INTO cola_ad (id_usuario, accion) VALUES (NEW.id_usuario, 'CREAR');
	END IF;
END//

CREATE TRIGGER trg_usuario_baixa AFTER UPDATE ON usuario
FOR EACH ROW
BEGIN
	IF OLD.activo = TRUE AND NEW.activo = FALSE THEN
		INSERT INTO cola_ad (id_usuario, accion) VALUES (NEW.id_usuario, 'DESACTIVAR');
	END IF;
END//

CREATE TRIGGER trg_subscricion_plan AFTER UPDATE ON subscricion
FOR EACH ROW
BEGIN
	IF NEW.id_plan <> OLD.id_plan AND NEW.estado = 'ACTIVA' THEN
		INSERT INTO cola_ad (id_usuario, accion) VALUES (NEW.id_usuario, 'CAMBIAR_PLAN');
	END IF;
END//

DELIMITER ;

-- =====================================================
-- Caducidade diaria de subscricións (precisa event_scheduler=ON)
-- =====================================================
CREATE EVENT ev_caducar_subscricions
ON SCHEDULE EVERY 1 DAY STARTS (CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 3 HOUR)
DO UPDATE subscricion SET estado = 'CADUCADA'
	WHERE estado = 'ACTIVA' AND data_fin IS NOT NULL AND data_fin < CURDATE();

-- =====================================================
-- Contas con privilexios mínimos
-- =====================================================
CREATE USER 'app_alta'@'192.168.10.20' IDENTIFIED BY '<contrasinal>';
GRANT EXECUTE ON PROCEDURE cyber_db.sp_alta_cliente TO 'app_alta'@'192.168.10.20';
CREATE USER 'svc_ad'@'192.168.10.12' IDENTIFIED BY '<contrasinal>';
GRANT SELECT ON cyber_db.* TO 'svc_ad'@'192.168.10.12';
GRANT UPDATE ON cyber_db.cola_ad TO 'svc_ad'@'192.168.10.12';

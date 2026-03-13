DELIMITER $$

DROP PROCEDURE IF EXISTS sp_AuditLog_Actualizar $$
CREATE PROCEDURE sp_AuditLog_Actualizar(
    IN p_id_audit BIGINT,
    IN p_evento VARCHAR(60),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45),
    IN p_entidad VARCHAR(60),
    IN p_entidad_id VARCHAR(60),
    IN p_detalle JSON
)
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Operacion no permitida: audit_log es inmutable por politicas de auditoria.';
END $$

DELIMITER ;
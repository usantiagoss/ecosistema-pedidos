DELIMITER $$

DROP PROCEDURE IF EXISTS sp_AuditLog_Eliminar $$
CREATE PROCEDURE sp_AuditLog_Eliminar(
    IN p_id_audit BIGINT
)
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Operacion no permitida: no se pueden eliminar registros de audit_log.';
END $$

DELIMITER ;
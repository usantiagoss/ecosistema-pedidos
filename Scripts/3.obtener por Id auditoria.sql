DELIMITER $$

DROP PROCEDURE IF EXISTS sp_AuditLog_ObtenerPorId $$
CREATE PROCEDURE sp_AuditLog_ObtenerPorId(
    IN p_id_audit BIGINT
)
BEGIN
    IF p_id_audit IS NULL OR p_id_audit <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_audit es inválido.';
    END IF;

    SELECT
        id_audit,
        evento,
        actor_email,
        ip_origen,
        entidad,
        entidad_id,
        detalle,
        DATE_FORMAT(creado_en, '%Y-%m-%dT%H:%i:%s') AS creado_en
    FROM audit_log
    WHERE id_audit = p_id_audit;
END $$

DELIMITER ;
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_AuditLog_Listar $$
CREATE PROCEDURE sp_AuditLog_Listar(
    IN p_evento VARCHAR(60),
    IN p_actor_email VARCHAR(150),
    IN p_entidad VARCHAR(60),
    IN p_entidad_id VARCHAR(60),
    IN p_fecha_inicio DATETIME,
    IN p_fecha_fin DATETIME
)
BEGIN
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
    WHERE
        (p_evento IS NULL OR p_evento = '' OR evento = p_evento)
        AND (p_actor_email IS NULL OR p_actor_email = '' OR actor_email = p_actor_email)
        AND (p_entidad IS NULL OR p_entidad = '' OR entidad = p_entidad)
        AND (p_entidad_id IS NULL OR p_entidad_id = '' OR entidad_id = p_entidad_id)
        AND (p_fecha_inicio IS NULL OR creado_en >= p_fecha_inicio)
        AND (p_fecha_fin IS NULL OR creado_en <= p_fecha_fin)
    ORDER BY id_audit DESC;
END $$

DELIMITER ;
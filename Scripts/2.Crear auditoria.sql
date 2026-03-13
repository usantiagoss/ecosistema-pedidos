CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_AuditLog_Crear`(
    IN p_evento VARCHAR(60),
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45),
    IN p_entidad VARCHAR(60),
    IN p_entidad_id VARCHAR(60),
    IN p_detalle JSON
)
BEGIN
    IF p_evento IS NULL OR TRIM(p_evento) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El evento es obligatorio.';
    END IF;

    INSERT INTO audit_log (
        evento,
        actor_email,
        ip_origen,
        entidad,
        entidad_id,
        detalle
    )
    VALUES (
        TRIM(p_evento),
        NULLIF(TRIM(p_actor_email), ''),
        NULLIF(TRIM(p_ip_origen), ''),
        NULLIF(TRIM(p_entidad), ''),
        NULLIF(TRIM(p_entidad_id), ''),
        p_detalle
    );


END
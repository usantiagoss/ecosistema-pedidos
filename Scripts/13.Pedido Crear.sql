DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Pedidos_Crear $$
CREATE PROCEDURE sp_Pedidos_Crear(
    IN p_id_usuario BIGINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_usuario_existe INT DEFAULT 0;
    DECLARE v_usuario_activo TINYINT DEFAULT 0;
    DECLARE v_id_pedido BIGINT;

    IF p_id_usuario IS NULL OR p_id_usuario <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_usuario es invalido.';
    END IF;

    SELECT COUNT(*), IFNULL(MAX(activo), 0)
      INTO v_usuario_existe, v_usuario_activo
    FROM usuarios
    WHERE id_usuario = p_id_usuario;

    IF v_usuario_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El usuario no existe.';
    END IF;

    IF v_usuario_activo <> 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El usuario no esta activo.';
    END IF;

    INSERT INTO pedidos (
        id_usuario,
        estado,
        total
    )
    VALUES (
        p_id_usuario,
        'CREADO',
        0.00
    );

    SET v_id_pedido = LAST_INSERT_ID();

    CALL sp_AuditLog_Crear(
        'PEDIDO_CREAR',
        p_actor_email,
        p_ip_origen,
        'pedidos',
        CAST(v_id_pedido AS CHAR),
        JSON_OBJECT(
            'id_usuario', p_id_usuario,
            'estado', 'CREADO',
            'total', 0.00
        )
    );

    SELECT
        1 AS resultado,
        'Pedido creado correctamente.' AS mensaje,
        v_id_pedido AS id_pedido;
END $$

DELIMITER ;
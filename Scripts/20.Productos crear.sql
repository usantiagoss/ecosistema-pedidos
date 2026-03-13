DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_Crear $$
CREATE PROCEDURE sp_Productos_Crear(
    IN p_sku VARCHAR(60),
    IN p_nombre VARCHAR(150),
    IN p_descripcion TEXT,
    IN p_precio DECIMAL(12,2),
    IN p_stock INT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_id_producto BIGINT;

    IF p_sku IS NULL OR TRIM(p_sku) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El SKU es obligatorio.';
    END IF;

    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre es obligatorio.';
    END IF;

    IF p_precio IS NULL OR p_precio < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El precio es invalido.';
    END IF;

    IF p_stock IS NULL OR p_stock < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El stock es invalido.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM productos
        WHERE UPPER(TRIM(sku)) = UPPER(TRIM(p_sku))
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe un producto con ese SKU.';
    END IF;

    INSERT INTO productos (
        sku,
        nombre,
        descripcion,
        precio,
        stock,
        activo
    )
    VALUES (
        UPPER(TRIM(p_sku)),
        TRIM(p_nombre),
        NULLIF(TRIM(p_descripcion), ''),
        p_precio,
        p_stock,
        1
    );

    SET v_id_producto = LAST_INSERT_ID();

    CALL sp_AuditLog_Crear(
        'PRODUCTO_CREAR',
        p_actor_email,
        p_ip_origen,
        'productos',
        CAST(v_id_producto AS CHAR),
        JSON_OBJECT(
            'sku', UPPER(TRIM(p_sku)),
            'nombre', TRIM(p_nombre),
            'precio', p_precio,
            'stock', p_stock,
            'activo', 1
        )
    );

    SELECT
        1 AS resultado,
        'Producto creado correctamente.' AS mensaje,
        v_id_producto AS id_producto;
END $$

DELIMITER ;
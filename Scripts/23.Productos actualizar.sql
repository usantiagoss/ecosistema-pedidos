DELIMITER $$

DROP PROCEDURE IF EXISTS sp_Productos_Actualizar $$
CREATE PROCEDURE sp_Productos_Actualizar(
    IN p_id_producto BIGINT,
    IN p_sku VARCHAR(60),
    IN p_nombre VARCHAR(150),
    IN p_descripcion TEXT,
    IN p_precio DECIMAL(12,2),
    IN p_stock INT,
    IN p_activo TINYINT,
    IN p_actor_email VARCHAR(150),
    IN p_ip_origen VARCHAR(45)
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;

    IF p_id_producto IS NULL OR p_id_producto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El id_producto es invalido.';
    END IF;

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

    IF p_activo IS NULL OR p_activo NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El valor de activo es invalido.';
    END IF;

    SELECT COUNT(*)
      INTO v_existe
    FROM productos
    WHERE id_producto = p_id_producto;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM productos
        WHERE UPPER(TRIM(sku)) = UPPER(TRIM(p_sku))
          AND id_producto <> p_id_producto
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ya existe otro producto con ese SKU.';
    END IF;

    UPDATE productos
    SET
        sku = UPPER(TRIM(p_sku)),
        nombre = TRIM(p_nombre),
        descripcion = NULLIF(TRIM(p_descripcion), ''),
        precio = p_precio,
        stock = p_stock,
        activo = p_activo
    WHERE id_producto = p_id_producto;

    CALL sp_AuditLog_Crear(
        'PRODUCTO_ACTUALIZAR',
        p_actor_email,
        p_ip_origen,
        'productos',
        CAST(p_id_producto AS CHAR),
        JSON_OBJECT(
            'sku', UPPER(TRIM(p_sku)),
            'nombre', TRIM(p_nombre),
            'precio', p_precio,
            'stock', p_stock,
            'activo', p_activo
        )
    );

    SELECT
        1 AS resultado,
        'Producto actualizado correctamente.' AS mensaje,
        p_id_producto AS id_producto;
END $$

DELIMITER ;
SELECT * FROM roles;

CALL sp_Usuarios_Crear(
'admin@empresa.com',
SHA2('123456',256),
'admin',
1,
'system',
'127.0.0.1'
);

select * from usuarios

CALL sp_LoginUsuario(
'Admin',
'123456',
'127.0.0.1'
);

SELECT * FROM audit_log;


CALL sp_Usuarios_Desbloquear(     --mandar id, correo e IP
1,
'admin@empresa.com',
'127.0.0.1'
);
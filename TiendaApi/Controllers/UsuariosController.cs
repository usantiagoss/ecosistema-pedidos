using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/usuarios")]
    public class UsuariosController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public UsuariosController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpGet("listar")]
        public async Task<IActionResult> Listar(
            [FromQuery] string? busqueda,
            [FromQuery] int? activo,
            [FromQuery] int? idRole)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_busqueda", busqueda, DbType.String);
                parameters.Add("p_activo", activo, DbType.Int32);
                parameters.Add("p_id_role", idRole, DbType.Int32);

                var result = await connection.QueryAsync<UsuarioResponse>(
                    "sp_Usuarios_Listar",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpGet("obtener/{id}")]
        public async Task<IActionResult> ObtenerPorId(long id)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", id, DbType.Int64);

                var result = await connection.QueryFirstOrDefaultAsync<UsuarioResponse>(
                    "sp_Usuarios_ObtenerPorId",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Usuario no encontrado."
                    });
                }

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpPost("crear")]
        public async Task<IActionResult> Crear([FromBody] UsuarioCrearRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_email", request.Email, DbType.String);
                parameters.Add("p_pass_hash", request.PassHash, DbType.String);
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_id_role", request.IdRole, DbType.Int32);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionUsuarioResponse>(
                    "sp_Usuarios_Crear",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpPut("actualizar")]
        public async Task<IActionResult> Actualizar([FromBody] UsuarioActualizarRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", request.IdUsuario, DbType.Int64);
                parameters.Add("p_email", request.Email, DbType.String);
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_id_role", request.IdRole, DbType.Int32);
                parameters.Add("p_activo", request.Activo, DbType.Int32);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Usuarios_Actualizar",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpPut("desactivar/{id}")]
        public async Task<IActionResult> Desactivar(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Usuarios_Desactivar",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpPut("cambiar-password")]
        public async Task<IActionResult> CambiarPassword([FromBody] UsuarioCambiarPasswordRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", request.IdUsuario, DbType.Int64);
                parameters.Add("p_pass_hash", request.PassHash, DbType.String);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Usuarios_CambiarPassword",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }

        [HttpPut("desbloquear/{id}")]
        public async Task<IActionResult> Desbloquear(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Usuarios_Desbloquear",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                return Ok(result);
            }
            catch (Exception ex)
            {
                return BadRequest(new ApiResponse
                {
                    Resultado = 0,
                    Mensaje = ex.Message
                });
            }
        }
    }
}
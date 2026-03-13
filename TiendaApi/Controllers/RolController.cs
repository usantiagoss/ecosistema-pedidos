using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/roles")]
    public class RolesController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public RolesController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpGet("listar")]
        public async Task<IActionResult> Listar([FromQuery] string? nombre)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_nombre", nombre, DbType.String);

                var result = await connection.QueryAsync<RolResponse>(
                    "sp_Roles_Listar",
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
        public async Task<IActionResult> ObtenerPorId(int id)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_role", id, DbType.Int32);

                var result = await connection.QueryFirstOrDefaultAsync<RolResponse>(
                    "sp_Roles_ObtenerPorId",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Rol no encontrado."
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

        [HttpGet("obtener-por-nombre/{nombre}")]
        public async Task<IActionResult> ObtenerPorNombre(string nombre)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_nombre", nombre, DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<RolResponse>(
                    "sp_Roles_ObtenerPorNombre",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Rol no encontrado."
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
        public async Task<IActionResult> Crear([FromBody] RolCrearRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionRolResponse>(
                    "sp_Roles_Crear",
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
        public async Task<IActionResult> Actualizar([FromBody] RolActualizarRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_role", request.IdRole, DbType.Int32);
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionRolResponse>(
                    "sp_Roles_Actualizar",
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

        [HttpDelete("eliminar/{id}")]
        public async Task<IActionResult> Eliminar(int id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_role", id, DbType.Int32);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionRolResponse>(
                    "sp_Roles_Eliminar",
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
using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/auth")]
    public class AuthController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public AuthController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_password", request.Password, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<LoginResponse>(
                    "sp_LoginUsuario",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return Unauthorized(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Credenciales inválidas."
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
    }
}
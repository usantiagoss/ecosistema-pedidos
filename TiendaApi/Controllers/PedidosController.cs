using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/pedidos")]
    public class PedidosController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public PedidosController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpGet("listar")]
        public async Task<IActionResult> Listar(
            [FromQuery] long? idUsuario,
            [FromQuery] string? estado,
            [FromQuery] DateTime? fechaInicio,
            [FromQuery] DateTime? fechaFin)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", idUsuario, DbType.Int64);
                parameters.Add("p_estado", estado, DbType.String);
                parameters.Add("p_fecha_inicio", fechaInicio, DbType.DateTime);
                parameters.Add("p_fecha_fin", fechaFin, DbType.DateTime);

                var result = await connection.QueryAsync<PedidoResponse>(
                    "sp_Pedidos_Listar",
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
                parameters.Add("p_id_pedido", id, DbType.Int64);

                var result = await connection.QueryFirstOrDefaultAsync<PedidoResponse>(
                    "sp_Pedidos_ObtenerPorId",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Pedido no encontrado."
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
        public async Task<IActionResult> Crear([FromBody] PedidoCrearRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_usuario", request.IdUsuario, DbType.Int64);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionPedidoResponse>(
                    "sp_Pedidos_Crear",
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

        [HttpPut("actualizar-estado")]
        public async Task<IActionResult> ActualizarEstado([FromBody] PedidoActualizarEstadoRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", request.IdPedido, DbType.Int64);
                parameters.Add("p_nuevo_estado", request.NuevoEstado, DbType.String);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionPedidoResponse>(
                    "sp_Pedidos_ActualizarEstado",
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

        [HttpPut("confirmar/{id}")]
        public async Task<IActionResult> Confirmar(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Pedidos_Confirmar",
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

        [HttpPut("confirmar-transaccion/{id}")]
        public async Task<IActionResult> ConfirmarTransaccion(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Pedidos_ConfirmarTransaccion",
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

        [HttpPut("cancelar/{id}")]
        public async Task<IActionResult> Cancelar(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_Pedidos_Cancelar",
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
        public async Task<IActionResult> Eliminar(long id, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionPedidoResponse>(
                    "sp_Pedidos_Eliminar",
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
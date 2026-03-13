using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/pedido-detalle")]
    public class PedidoDetalleController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public PedidoDetalleController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpGet("listar/{idPedido}")]
        public async Task<IActionResult> Listar(long idPedido)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", idPedido, DbType.Int64);

                var result = await connection.QueryAsync<PedidoDetalleResponse>(
                    "sp_PedidoDetalle_Listar",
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

        [HttpPost("agregar")]
        public async Task<IActionResult> Agregar([FromBody] PedidoDetalleCrearRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_pedido", request.IdPedido);
                parameters.Add("p_id_producto", request.IdProducto);
                parameters.Add("p_cantidad", request.Cantidad);
                parameters.Add("p_actor_email", request.ActorEmail);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1");

                var result = await connection.QueryFirstOrDefaultAsync<OperacionDetalleResponse>(
                    "sp_PedidoDetalle_Agregar",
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
        public async Task<IActionResult> Actualizar([FromBody] PedidoDetalleActualizarRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_detalle", request.IdDetalle);
                parameters.Add("p_cantidad", request.Cantidad);
                parameters.Add("p_actor_email", request.ActorEmail);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1");

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_PedidoDetalle_ActualizarCantidad",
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

        [HttpDelete("eliminar/{idDetalle}")]
        public async Task<IActionResult> Eliminar(long idDetalle, [FromQuery] string actorEmail)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_detalle", idDetalle);
                parameters.Add("p_actor_email", actorEmail);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1");

                var result = await connection.QueryFirstOrDefaultAsync<ApiResponse>(
                    "sp_PedidoDetalle_Eliminar",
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
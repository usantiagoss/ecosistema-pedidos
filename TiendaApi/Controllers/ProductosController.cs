using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using TiendaApi.Data;
using TiendaApi.Models.Request;
using TiendaApi.Models.Response;

namespace TiendaApi.Controllers
{
    [ApiController]
    [Route("api/productos")]
    public class ProductosController : ControllerBase
    {
        private readonly DbConnectionFactory _db;

        public ProductosController(DbConnectionFactory db)
        {
            _db = db;
        }

        [HttpGet("listar")]
        public async Task<IActionResult> Listar(
            [FromQuery] string? busqueda,
            [FromQuery] int? activo,
            [FromQuery] int? stockMin,
            [FromQuery] int? stockMax)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_busqueda", busqueda, DbType.String);
                parameters.Add("p_activo", activo, DbType.Int32);
                parameters.Add("p_stock_min", stockMin, DbType.Int32);
                parameters.Add("p_stock_max", stockMax, DbType.Int32);

                var result = await connection.QueryAsync<ProductoResponse>(
                    "sp_Productos_Listar",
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
                parameters.Add("p_id_producto", id, DbType.Int64);

                var result = await connection.QueryFirstOrDefaultAsync<ProductoResponse>(
                    "sp_Productos_ObtenerPorId",
                    parameters,
                    commandType: CommandType.StoredProcedure
                );

                if (result == null)
                {
                    return NotFound(new ApiResponse
                    {
                        Resultado = 0,
                        Mensaje = "Producto no encontrado."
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
        public async Task<IActionResult> Crear([FromBody] ProductoCrearRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_sku", request.Sku, DbType.String);
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_descripcion", request.Descripcion, DbType.String);
                parameters.Add("p_precio", request.Precio, DbType.Decimal);
                parameters.Add("p_stock", request.Stock, DbType.Int32);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionResponse>(
                    "sp_Productos_Crear",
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
        public async Task<IActionResult> Actualizar([FromBody] ProductoActualizarRequest request)
        {
            try
            {
                using var connection = _db.CreateConnection();

                var parameters = new DynamicParameters();
                parameters.Add("p_id_producto", request.IdProducto, DbType.Int64);
                parameters.Add("p_sku", request.Sku, DbType.String);
                parameters.Add("p_nombre", request.Nombre, DbType.String);
                parameters.Add("p_descripcion", request.Descripcion, DbType.String);
                parameters.Add("p_precio", request.Precio, DbType.Decimal);
                parameters.Add("p_stock", request.Stock, DbType.Int32);
                parameters.Add("p_activo", request.Activo, DbType.Int32);
                parameters.Add("p_actor_email", request.ActorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionResponse>(
                    "sp_Productos_Actualizar",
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
                parameters.Add("p_id_producto", id, DbType.Int64);
                parameters.Add("p_actor_email", actorEmail, DbType.String);
                parameters.Add("p_ip_origen", HttpContext.Connection.RemoteIpAddress?.ToString() ?? "127.0.0.1", DbType.String);

                var result = await connection.QueryFirstOrDefaultAsync<OperacionResponse>(
                    "sp_Productos_Eliminar",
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
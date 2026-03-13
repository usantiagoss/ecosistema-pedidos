namespace TiendaApi.Models.Response
{
    public class OperacionPedidoResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public long Id_Pedido { get; set; }
    }
}
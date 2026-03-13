namespace TiendaApi.Models.Response
{
    public class PedidoDetalleResponse
    {
        public long Id_Detalle { get; set; }
        public long Id_Pedido { get; set; }
        public long Id_Producto { get; set; }
        public string Producto { get; set; } = string.Empty;
        public decimal Precio { get; set; }
        public int Cantidad { get; set; }
        public decimal Subtotal { get; set; }
    }
}
namespace TiendaApi.Models.Response
{
    public class OperacionDetalleResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public long Id_Detalle { get; set; }
    }
}
namespace TiendaApi.Models.Response
{
    public class OperacionResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public long Id_Producto { get; set; }
    }
}
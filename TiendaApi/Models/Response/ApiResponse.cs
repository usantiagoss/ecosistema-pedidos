namespace TiendaApi.Models.Response
{
    public class ApiResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public object? Data { get; set; }
    }
}
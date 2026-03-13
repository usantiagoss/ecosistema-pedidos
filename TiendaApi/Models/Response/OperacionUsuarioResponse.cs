namespace TiendaApi.Models.Response
{
    public class OperacionUsuarioResponse
    {
        public int Resultado { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public long Id_Usuario { get; set; }
    }
}
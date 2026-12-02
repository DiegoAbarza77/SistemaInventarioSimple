
using Inventario.Domain;
using Microsoft.EntityFrameworkCore;

namespace Inventario.Data
{
    public class InventarioDbContext : DbContext
    {

        public InventarioDbContext(DbContextOptions<InventarioDbContext> options)
        : base(options)
        {
        }
        public DbSet<Categoria> Categorias { get; set; }
    }
}

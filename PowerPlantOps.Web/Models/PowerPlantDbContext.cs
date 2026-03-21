using System.Data.Entity;

namespace PowerPlantOps.Web.Models
{
    // EF6 DbContext - no repository pattern, controllers use this directly
    // TODO: Should probably add a repository layer at some point - Mike 2016
    public class PowerPlantDbContext : DbContext
    {
        // Hardcoded connection string name - classic legacy pattern
        public PowerPlantDbContext() : base("PowerPlantOpsDb")
        {
            // Disable lazy loading for perf - added after that incident in 2018
            this.Configuration.LazyLoadingEnabled = false;
            Database.SetInitializer<PowerPlantDbContext>(null);
        }

        public DbSet<Plant> Plants { get; set; }
        public DbSet<Equipment> Equipment { get; set; }
        public DbSet<MaintenanceOrder> MaintenanceOrders { get; set; }
        public DbSet<GenerationLog> GenerationLogs { get; set; }
        public DbSet<EmissionsRecord> EmissionsRecords { get; set; }
        public DbSet<User> Users { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Plant>()
                .HasMany(p => p.Equipment)
                .WithRequired(e => e.Plant)
                .HasForeignKey(e => e.PlantId);

            modelBuilder.Entity<Plant>()
                .HasMany(p => p.GenerationLogs)
                .WithRequired(g => g.Plant)
                .HasForeignKey(g => g.PlantId);

            modelBuilder.Entity<Plant>()
                .HasMany(p => p.EmissionsRecords)
                .WithRequired(e => e.Plant)
                .HasForeignKey(e => e.PlantId);

            modelBuilder.Entity<Equipment>()
                .HasMany(e => e.MaintenanceOrders)
                .WithRequired(m => m.Equipment)
                .HasForeignKey(m => m.EquipmentId);

            base.OnModelCreating(modelBuilder);
        }
    }
}

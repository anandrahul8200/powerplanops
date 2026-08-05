using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.Services.Interfaces;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Services.Implementations
{
    /// <summary>
    /// Service implementation for EmployeeCertification business logic.
    /// Handles data access, validation, and business rules for the EmployeeCertification domain.
    /// </summary>
    public class EmployeeCertificationService : IEmployeeCertificationService
    {
        private readonly PowerPlantDbContext _db;
        private bool _disposed = false;

        /// <summary>
        /// Initializes a new instance of the EmployeeCertificationService with a database context.
        /// </summary>
        public EmployeeCertificationService()
        {
            _db = new PowerPlantDbContext();
        }

        /// <summary>
        /// Initializes a new instance with an existing database context (for unit testing).
        /// </summary>
        /// <param name="context">The database context to use</param>
        public EmployeeCertificationService(PowerPlantDbContext context)
        {
            _db = context ?? throw new ArgumentNullException(nameof(context));
        }

        /// <inheritdoc/>
        public IEnumerable<EmployeeCertification> GetAll(int? plantId = null, string status = null)
        {
            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            if (!string.IsNullOrEmpty(status))
            {
                query = query.Where(e => EF.Property<string>(e, "Status") == status);
            }

            return query.ToList();
        }

        /// <inheritdoc/>
        public EmployeeCertification GetById(int id)
        {
            return _db.Set<EmployeeCertification>().Find(id);
        }

        /// <inheritdoc/>
        public EmployeeCertification Create(EmployeeCertification entity)
        {
            if (entity == null)
                throw new ArgumentNullException(nameof(entity));

            var validationErrors = Validate(entity);
            if (validationErrors.Any())
            {
                throw new InvalidOperationException(
                    string.Format("Validation failed for EmployeeCertification: {0}",
                    string.Join("; ", validationErrors)));
            }

            _db.Set<EmployeeCertification>().Add(entity);
            _db.SaveChanges();
            return entity;
        }

        /// <inheritdoc/>
        public EmployeeCertification Update(EmployeeCertification entity)
        {
            if (entity == null)
                throw new ArgumentNullException(nameof(entity));

            var validationErrors = Validate(entity);
            if (validationErrors.Any())
            {
                throw new InvalidOperationException(
                    string.Format("Validation failed for EmployeeCertification: {0}",
                    string.Join("; ", validationErrors)));
            }

            _db.Entry(entity).State = EntityState.Modified;
            _db.SaveChanges();
            return entity;
        }

        /// <inheritdoc/>
        public bool Delete(int id)
        {
            var entity = _db.Set<EmployeeCertification>().Find(id);
            if (entity == null)
                return false;

            _db.Set<EmployeeCertification>().Remove(entity);
            _db.SaveChanges();
            return true;
        }

        /// <inheritdoc/>
        public int GetCount(int? plantId = null, string status = null)
        {
            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            if (!string.IsNullOrEmpty(status))
            {
                query = query.Where(e => EF.Property<string>(e, "Status") == status);
            }

            return query.Count();
        }

        /// <inheritdoc/>
        public IEnumerable<EmployeeCertification> Search(string searchTerm, int? plantId = null)
        {
            if (string.IsNullOrWhiteSpace(searchTerm))
                return GetAll(plantId);

            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            // Generic search - implementations should override with specific logic
            return query.ToList();
        }

        /// <inheritdoc/>
        public IEnumerable<EmployeeCertification> GetByDateRange(DateTime startDate, DateTime endDate, int? plantId = null)
        {
            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            query = query.Where(e => EF.Property<DateTime>(e, "CreatedDate") >= startDate
                                  && EF.Property<DateTime>(e, "CreatedDate") <= endDate);

            return query.ToList();
        }

        /// <inheritdoc/>
        public IList<string> Validate(EmployeeCertification entity)
        {
            var errors = new List<string>();

            if (entity == null)
            {
                errors.Add("EmployeeCertification cannot be null.");
                return errors;
            }

            // Add business-specific validation rules here
            // Example: Check required fields, validate ranges, check dependencies

            return errors;
        }

        /// <inheritdoc/>
        public PagedResult<EmployeeCertification> GetPaged(int page, int pageSize, string sortBy = null, string sortDirection = "asc", int? plantId = null)
        {
            if (page < 1) page = 1;
            if (pageSize < 1) pageSize = 10;
            if (pageSize > 100) pageSize = 100;

            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            var totalCount = query.Count();
            var totalPages = (int)Math.Ceiling((double)totalCount / pageSize);

            var items = query
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToList();

            return new PagedResult<EmployeeCertification>
            {
                Items = items,
                TotalCount = totalCount,
                PageNumber = page,
                PageSize = pageSize,
                TotalPages = totalPages
            };
        }

        /// <inheritdoc/>
        public IEnumerable<EmployeeCertification> GetForExport(int? plantId = null, DateTime? startDate = null, DateTime? endDate = null)
        {
            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            if (startDate.HasValue)
            {
                query = query.Where(e => EF.Property<DateTime>(e, "CreatedDate") >= startDate.Value);
            }

            if (endDate.HasValue)
            {
                query = query.Where(e => EF.Property<DateTime>(e, "CreatedDate") <= endDate.Value);
            }

            return query.ToList();
        }

        /// <inheritdoc/>
        public bool Exists(int id)
        {
            return _db.Set<EmployeeCertification>().Find(id) != null;
        }

        /// <inheritdoc/>
        public Dictionary<string, object> GetSummaryStatistics(int? plantId = null)
        {
            var stats = new Dictionary<string, object>();
            
            IQueryable<EmployeeCertification> query = _db.Set<EmployeeCertification>();

            if (plantId.HasValue)
            {
                query = query.Where(e => EF.Property<int>(e, "PlantId") == plantId.Value);
            }

            stats["TotalCount"] = query.Count();
            stats["LastUpdated"] = DateTime.Now;
            stats["EntityType"] = "EmployeeCertification";

            return stats;
        }

        /// <summary>
        /// Disposes the database context and releases resources.
        /// </summary>
        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }

        /// <summary>
        /// Protected dispose pattern implementation.
        /// </summary>
        protected virtual void Dispose(bool disposing)
        {
            if (!_disposed)
            {
                if (disposing)
                {
                    _db.Dispose();
                }
                _disposed = true;
            }
        }
    }
}

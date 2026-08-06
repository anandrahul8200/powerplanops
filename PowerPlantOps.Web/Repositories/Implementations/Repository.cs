using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Linq.Expressions;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Repositories.Interfaces;

namespace PowerPlantOps.Web.Repositories.Implementations
{
    /// <summary>
    /// Generic repository implementation using Entity Framework.
    /// Provides common data access operations for all entities.
    /// </summary>
    /// <typeparam name="TEntity">The entity type</typeparam>
    public class Repository<TEntity> : IRepository<TEntity> where TEntity : class
    {
        protected readonly PowerPlantDbContext Context;
        protected readonly DbSet<TEntity> DbSet;

        /// <summary>
        /// Initializes a new repository with the given database context.
        /// </summary>
        /// <param name="context">The Entity Framework database context</param>
        public Repository(PowerPlantDbContext context)
        {
            Context = context ?? throw new ArgumentNullException(nameof(context));
            DbSet = context.Set<TEntity>();
        }

        /// <inheritdoc/>
        public TEntity GetById(int id)
        {
            return DbSet.Find(id);
        }

        /// <inheritdoc/>
        public IEnumerable<TEntity> GetAll()
        {
            return DbSet.ToList();
        }

        /// <inheritdoc/>
        public IEnumerable<TEntity> Find(Expression<Func<TEntity, bool>> predicate)
        {
            return DbSet.Where(predicate).ToList();
        }

        /// <inheritdoc/>
        public TEntity SingleOrDefault(Expression<Func<TEntity, bool>> predicate)
        {
            return DbSet.SingleOrDefault(predicate);
        }

        /// <inheritdoc/>
        public void Add(TEntity entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));
            DbSet.Add(entity);
        }

        /// <inheritdoc/>
        public void AddRange(IEnumerable<TEntity> entities)
        {
            if (entities == null) throw new ArgumentNullException(nameof(entities));
            DbSet.AddRange(entities);
        }

        /// <inheritdoc/>
        public void Remove(TEntity entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));
            DbSet.Remove(entity);
        }

        /// <inheritdoc/>
        public void RemoveRange(IEnumerable<TEntity> entities)
        {
            if (entities == null) throw new ArgumentNullException(nameof(entities));
            DbSet.RemoveRange(entities);
        }

        /// <inheritdoc/>
        public void Update(TEntity entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));
            Context.Entry(entity).State = EntityState.Modified;
        }

        /// <inheritdoc/>
        public int Count(Expression<Func<TEntity, bool>> predicate = null)
        {
            return predicate == null ? DbSet.Count() : DbSet.Count(predicate);
        }

        /// <inheritdoc/>
        public bool Any(Expression<Func<TEntity, bool>> predicate)
        {
            return DbSet.Any(predicate);
        }

        /// <inheritdoc/>
        public IQueryable<TEntity> Query()
        {
            return DbSet.AsQueryable();
        }
    }
}

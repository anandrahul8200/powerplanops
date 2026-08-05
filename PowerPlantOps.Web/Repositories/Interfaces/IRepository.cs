using System;
using System.Collections.Generic;
using System.Linq;
using System.Linq.Expressions;

namespace PowerPlantOps.Web.Repositories.Interfaces
{
    /// <summary>
    /// Generic repository interface providing common data access operations.
    /// </summary>
    /// <typeparam name="TEntity">The entity type</typeparam>
    public interface IRepository<TEntity> where TEntity : class
    {
        /// <summary>
        /// Gets an entity by its primary key.
        /// </summary>
        TEntity GetById(int id);

        /// <summary>
        /// Gets all entities.
        /// </summary>
        IEnumerable<TEntity> GetAll();

        /// <summary>
        /// Finds entities matching a predicate.
        /// </summary>
        IEnumerable<TEntity> Find(Expression<Func<TEntity, bool>> predicate);

        /// <summary>
        /// Gets a single entity matching a predicate.
        /// </summary>
        TEntity SingleOrDefault(Expression<Func<TEntity, bool>> predicate);

        /// <summary>
        /// Adds a new entity.
        /// </summary>
        void Add(TEntity entity);

        /// <summary>
        /// Adds a range of entities.
        /// </summary>
        void AddRange(IEnumerable<TEntity> entities);

        /// <summary>
        /// Removes an entity.
        /// </summary>
        void Remove(TEntity entity);

        /// <summary>
        /// Removes a range of entities.
        /// </summary>
        void RemoveRange(IEnumerable<TEntity> entities);

        /// <summary>
        /// Updates an entity.
        /// </summary>
        void Update(TEntity entity);

        /// <summary>
        /// Gets count of entities matching optional predicate.
        /// </summary>
        int Count(Expression<Func<TEntity, bool>> predicate = null);

        /// <summary>
        /// Checks if any entity matches the predicate.
        /// </summary>
        bool Any(Expression<Func<TEntity, bool>> predicate);

        /// <summary>
        /// Gets a queryable for custom queries.
        /// </summary>
        IQueryable<TEntity> Query();
    }
}

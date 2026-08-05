using System;
using System.Collections.Generic;
using System.Linq;
using PowerPlantOps.Web.Models.Documents;
using PowerPlantOps.Web.ViewModels.Documents;

namespace PowerPlantOps.Web.Mapping
{
    /// <summary>
    /// Mapping profile for Documents domain entities.
    /// Provides methods to convert between entity models and view models.
    /// </summary>
    public static class DocumentsMappingProfile
    {

        #region Document Mappings

        /// <summary>
        /// Maps a Document entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of Document entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated DocumentIndexViewModel</returns>
        public static DocumentIndexViewModel ToIndexViewModel(
            IEnumerable<Document> entities, int page, int pageSize, int totalCount)
        {
            return new DocumentIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a Document entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New DocumentCreateViewModel with defaults</returns>
        public static DocumentCreateViewModel ToCreateViewModel()
        {
            return new DocumentCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a DocumentCreateViewModel back to a Document entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New Document entity</returns>
        public static Document ToEntity(DocumentCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new Document();
            
            // Map common properties
            var statusProp = entity.GetType().GetProperty("Status");
            if (statusProp != null && !string.IsNullOrEmpty(viewModel.Status))
                statusProp.SetValue(entity, viewModel.Status);

            var plantIdProp = entity.GetType().GetProperty("PlantId");
            if (plantIdProp != null && viewModel.PlantId > 0)
                plantIdProp.SetValue(entity, viewModel.PlantId);

            var titleProp = entity.GetType().GetProperty("Title");
            if (titleProp != null && !string.IsNullOrEmpty(viewModel.Title))
                titleProp.SetValue(entity, viewModel.Title);

            var descProp = entity.GetType().GetProperty("Description");
            if (descProp != null && !string.IsNullOrEmpty(viewModel.Description))
                descProp.SetValue(entity, viewModel.Description);

            var notesProp = entity.GetType().GetProperty("Notes");
            if (notesProp != null && !string.IsNullOrEmpty(viewModel.Notes))
                notesProp.SetValue(entity, viewModel.Notes);

            return entity;
        }

        /// <summary>
        /// Maps a Document entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated DocumentEditViewModel</returns>
        public static DocumentEditViewModel ToEditViewModel(Document entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new DocumentEditViewModel();

            // Map properties using reflection for flexibility
            var entityType = entity.GetType();
            var vmType = viewModel.GetType();

            // Map ID
            var pkProp = entityType.GetProperties()
                .FirstOrDefault(p => p.GetCustomAttributes(typeof(System.ComponentModel.DataAnnotations.KeyAttribute), false).Any());
            if (pkProp != null)
                viewModel.Id = (int)pkProp.GetValue(entity);

            // Map Status
            var statusProp = entityType.GetProperty("Status");
            if (statusProp != null)
                viewModel.Status = statusProp.GetValue(entity) as string;

            // Map PlantId
            var plantIdProp = entityType.GetProperty("PlantId");
            if (plantIdProp != null)
            {
                var val = plantIdProp.GetValue(entity);
                if (val != null) viewModel.PlantId = (int)val;
            }

            // Map Title
            var titleProp = entityType.GetProperty("Title");
            if (titleProp != null)
                viewModel.Title = titleProp.GetValue(entity) as string;

            // Map Description
            var descProp = entityType.GetProperty("Description");
            if (descProp != null)
                viewModel.Description = descProp.GetValue(entity) as string;

            // Map dates
            var createdProp = entityType.GetProperty("CreatedDate");
            if (createdProp != null)
            {
                var val = createdProp.GetValue(entity);
                if (val != null) viewModel.CreatedDate = (DateTime)val;
            }

            var modifiedProp = entityType.GetProperty("ModifiedDate");
            if (modifiedProp != null)
                viewModel.ModifiedDate = modifiedProp.GetValue(entity) as DateTime?;

            return viewModel;
        }

        /// <summary>
        /// Updates a Document entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(Document entity, DocumentEditViewModel viewModel)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entityType = entity.GetType();

            // Update Status
            var statusProp = entityType.GetProperty("Status");
            if (statusProp != null && !string.IsNullOrEmpty(viewModel.Status))
                statusProp.SetValue(entity, viewModel.Status);

            // Update Title
            var titleProp = entityType.GetProperty("Title");
            if (titleProp != null && viewModel.Title != null)
                titleProp.SetValue(entity, viewModel.Title);

            // Update Description
            var descProp = entityType.GetProperty("Description");
            if (descProp != null && viewModel.Description != null)
                descProp.SetValue(entity, viewModel.Description);

            // Update Notes
            var notesProp = entityType.GetProperty("Notes");
            if (notesProp != null && viewModel.Notes != null)
                notesProp.SetValue(entity, viewModel.Notes);

            // Set ModifiedDate
            var modifiedProp = entityType.GetProperty("ModifiedDate");
            if (modifiedProp != null)
                modifiedProp.SetValue(entity, DateTime.Now);
        }

        /// <summary>
        /// Maps a Document entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated DocumentDetailsViewModel</returns>
        public static DocumentDetailsViewModel ToDetailsViewModel(
            Document entity, string plantName = null, int relatedCount = 0)
        {
            return new DocumentDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region DocumentRevision Mappings

        /// <summary>
        /// Maps a DocumentRevision entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of DocumentRevision entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated DocumentRevisionIndexViewModel</returns>
        public static DocumentRevisionIndexViewModel ToIndexViewModel(
            IEnumerable<DocumentRevision> entities, int page, int pageSize, int totalCount)
        {
            return new DocumentRevisionIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a DocumentRevision entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New DocumentRevisionCreateViewModel with defaults</returns>
        public static DocumentRevisionCreateViewModel ToCreateViewModel()
        {
            return new DocumentRevisionCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a DocumentRevisionCreateViewModel back to a DocumentRevision entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New DocumentRevision entity</returns>
        public static DocumentRevision ToEntity(DocumentRevisionCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new DocumentRevision();
            
            // Map common properties
            var statusProp = entity.GetType().GetProperty("Status");
            if (statusProp != null && !string.IsNullOrEmpty(viewModel.Status))
                statusProp.SetValue(entity, viewModel.Status);

            var plantIdProp = entity.GetType().GetProperty("PlantId");
            if (plantIdProp != null && viewModel.PlantId > 0)
                plantIdProp.SetValue(entity, viewModel.PlantId);

            var titleProp = entity.GetType().GetProperty("Title");
            if (titleProp != null && !string.IsNullOrEmpty(viewModel.Title))
                titleProp.SetValue(entity, viewModel.Title);

            var descProp = entity.GetType().GetProperty("Description");
            if (descProp != null && !string.IsNullOrEmpty(viewModel.Description))
                descProp.SetValue(entity, viewModel.Description);

            var notesProp = entity.GetType().GetProperty("Notes");
            if (notesProp != null && !string.IsNullOrEmpty(viewModel.Notes))
                notesProp.SetValue(entity, viewModel.Notes);

            return entity;
        }

        /// <summary>
        /// Maps a DocumentRevision entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated DocumentRevisionEditViewModel</returns>
        public static DocumentRevisionEditViewModel ToEditViewModel(DocumentRevision entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new DocumentRevisionEditViewModel();

            // Map properties using reflection for flexibility
            var entityType = entity.GetType();
            var vmType = viewModel.GetType();

            // Map ID
            var pkProp = entityType.GetProperties()
                .FirstOrDefault(p => p.GetCustomAttributes(typeof(System.ComponentModel.DataAnnotations.KeyAttribute), false).Any());
            if (pkProp != null)
                viewModel.Id = (int)pkProp.GetValue(entity);

            // Map Status
            var statusProp = entityType.GetProperty("Status");
            if (statusProp != null)
                viewModel.Status = statusProp.GetValue(entity) as string;

            // Map PlantId
            var plantIdProp = entityType.GetProperty("PlantId");
            if (plantIdProp != null)
            {
                var val = plantIdProp.GetValue(entity);
                if (val != null) viewModel.PlantId = (int)val;
            }

            // Map Title
            var titleProp = entityType.GetProperty("Title");
            if (titleProp != null)
                viewModel.Title = titleProp.GetValue(entity) as string;

            // Map Description
            var descProp = entityType.GetProperty("Description");
            if (descProp != null)
                viewModel.Description = descProp.GetValue(entity) as string;

            // Map dates
            var createdProp = entityType.GetProperty("CreatedDate");
            if (createdProp != null)
            {
                var val = createdProp.GetValue(entity);
                if (val != null) viewModel.CreatedDate = (DateTime)val;
            }

            var modifiedProp = entityType.GetProperty("ModifiedDate");
            if (modifiedProp != null)
                viewModel.ModifiedDate = modifiedProp.GetValue(entity) as DateTime?;

            return viewModel;
        }

        /// <summary>
        /// Updates a DocumentRevision entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(DocumentRevision entity, DocumentRevisionEditViewModel viewModel)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entityType = entity.GetType();

            // Update Status
            var statusProp = entityType.GetProperty("Status");
            if (statusProp != null && !string.IsNullOrEmpty(viewModel.Status))
                statusProp.SetValue(entity, viewModel.Status);

            // Update Title
            var titleProp = entityType.GetProperty("Title");
            if (titleProp != null && viewModel.Title != null)
                titleProp.SetValue(entity, viewModel.Title);

            // Update Description
            var descProp = entityType.GetProperty("Description");
            if (descProp != null && viewModel.Description != null)
                descProp.SetValue(entity, viewModel.Description);

            // Update Notes
            var notesProp = entityType.GetProperty("Notes");
            if (notesProp != null && viewModel.Notes != null)
                notesProp.SetValue(entity, viewModel.Notes);

            // Set ModifiedDate
            var modifiedProp = entityType.GetProperty("ModifiedDate");
            if (modifiedProp != null)
                modifiedProp.SetValue(entity, DateTime.Now);
        }

        /// <summary>
        /// Maps a DocumentRevision entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated DocumentRevisionDetailsViewModel</returns>
        public static DocumentRevisionDetailsViewModel ToDetailsViewModel(
            DocumentRevision entity, string plantName = null, int relatedCount = 0)
        {
            return new DocumentRevisionDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion

    }
}

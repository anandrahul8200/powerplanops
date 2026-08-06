using System;
using System.Collections.Generic;
using System.Linq;
using PowerPlantOps.Web.Models.QualityControl;
using PowerPlantOps.Web.ViewModels.QualityControl;

namespace PowerPlantOps.Web.Mapping
{
    /// <summary>
    /// Mapping profile for QualityControl domain entities.
    /// Provides methods to convert between entity models and view models.
    /// </summary>
    public static class QualityControlMappingProfile
    {

        #region QualityInspection Mappings

        /// <summary>
        /// Maps a QualityInspection entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of QualityInspection entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated QualityInspectionIndexViewModel</returns>
        public static QualityInspectionIndexViewModel ToIndexViewModel(
            IEnumerable<QualityInspection> entities, int page, int pageSize, int totalCount)
        {
            return new QualityInspectionIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a QualityInspection entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New QualityInspectionCreateViewModel with defaults</returns>
        public static QualityInspectionCreateViewModel ToCreateViewModel()
        {
            return new QualityInspectionCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a QualityInspectionCreateViewModel back to a QualityInspection entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New QualityInspection entity</returns>
        public static QualityInspection ToEntity(QualityInspectionCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new QualityInspection();
            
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
        /// Maps a QualityInspection entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated QualityInspectionEditViewModel</returns>
        public static QualityInspectionEditViewModel ToEditViewModel(QualityInspection entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new QualityInspectionEditViewModel();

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
        /// Updates a QualityInspection entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(QualityInspection entity, QualityInspectionEditViewModel viewModel)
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
        /// Maps a QualityInspection entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated QualityInspectionDetailsViewModel</returns>
        public static QualityInspectionDetailsViewModel ToDetailsViewModel(
            QualityInspection entity, string plantName = null, int relatedCount = 0)
        {
            return new QualityInspectionDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region QualityTestResult Mappings

        /// <summary>
        /// Maps a QualityTestResult entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of QualityTestResult entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated QualityTestResultIndexViewModel</returns>
        public static QualityTestResultIndexViewModel ToIndexViewModel(
            IEnumerable<QualityTestResult> entities, int page, int pageSize, int totalCount)
        {
            return new QualityTestResultIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a QualityTestResult entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New QualityTestResultCreateViewModel with defaults</returns>
        public static QualityTestResultCreateViewModel ToCreateViewModel()
        {
            return new QualityTestResultCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a QualityTestResultCreateViewModel back to a QualityTestResult entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New QualityTestResult entity</returns>
        public static QualityTestResult ToEntity(QualityTestResultCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new QualityTestResult();
            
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
        /// Maps a QualityTestResult entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated QualityTestResultEditViewModel</returns>
        public static QualityTestResultEditViewModel ToEditViewModel(QualityTestResult entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new QualityTestResultEditViewModel();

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
        /// Updates a QualityTestResult entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(QualityTestResult entity, QualityTestResultEditViewModel viewModel)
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
        /// Maps a QualityTestResult entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated QualityTestResultDetailsViewModel</returns>
        public static QualityTestResultDetailsViewModel ToDetailsViewModel(
            QualityTestResult entity, string plantName = null, int relatedCount = 0)
        {
            return new QualityTestResultDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion

    }
}

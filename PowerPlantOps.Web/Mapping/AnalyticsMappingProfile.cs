using System;
using System.Collections.Generic;
using System.Linq;
using PowerPlantOps.Web.Models.Analytics;
using PowerPlantOps.Web.ViewModels.Analytics;

namespace PowerPlantOps.Web.Mapping
{
    /// <summary>
    /// Mapping profile for Analytics domain entities.
    /// Provides methods to convert between entity models and view models.
    /// </summary>
    public static class AnalyticsMappingProfile
    {

        #region PerformanceMetric Mappings

        /// <summary>
        /// Maps a PerformanceMetric entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of PerformanceMetric entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated PerformanceMetricIndexViewModel</returns>
        public static PerformanceMetricIndexViewModel ToIndexViewModel(
            IEnumerable<PerformanceMetric> entities, int page, int pageSize, int totalCount)
        {
            return new PerformanceMetricIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a PerformanceMetric entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New PerformanceMetricCreateViewModel with defaults</returns>
        public static PerformanceMetricCreateViewModel ToCreateViewModel()
        {
            return new PerformanceMetricCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a PerformanceMetricCreateViewModel back to a PerformanceMetric entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New PerformanceMetric entity</returns>
        public static PerformanceMetric ToEntity(PerformanceMetricCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new PerformanceMetric();
            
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
        /// Maps a PerformanceMetric entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated PerformanceMetricEditViewModel</returns>
        public static PerformanceMetricEditViewModel ToEditViewModel(PerformanceMetric entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new PerformanceMetricEditViewModel();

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
        /// Updates a PerformanceMetric entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(PerformanceMetric entity, PerformanceMetricEditViewModel viewModel)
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
        /// Maps a PerformanceMetric entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated PerformanceMetricDetailsViewModel</returns>
        public static PerformanceMetricDetailsViewModel ToDetailsViewModel(
            PerformanceMetric entity, string plantName = null, int relatedCount = 0)
        {
            return new PerformanceMetricDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region KPIDashboard Mappings

        /// <summary>
        /// Maps a KPIDashboard entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of KPIDashboard entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated KPIDashboardIndexViewModel</returns>
        public static KPIDashboardIndexViewModel ToIndexViewModel(
            IEnumerable<KPIDashboard> entities, int page, int pageSize, int totalCount)
        {
            return new KPIDashboardIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a KPIDashboard entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New KPIDashboardCreateViewModel with defaults</returns>
        public static KPIDashboardCreateViewModel ToCreateViewModel()
        {
            return new KPIDashboardCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a KPIDashboardCreateViewModel back to a KPIDashboard entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New KPIDashboard entity</returns>
        public static KPIDashboard ToEntity(KPIDashboardCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new KPIDashboard();
            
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
        /// Maps a KPIDashboard entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated KPIDashboardEditViewModel</returns>
        public static KPIDashboardEditViewModel ToEditViewModel(KPIDashboard entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new KPIDashboardEditViewModel();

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
        /// Updates a KPIDashboard entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(KPIDashboard entity, KPIDashboardEditViewModel viewModel)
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
        /// Maps a KPIDashboard entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated KPIDashboardDetailsViewModel</returns>
        public static KPIDashboardDetailsViewModel ToDetailsViewModel(
            KPIDashboard entity, string plantName = null, int relatedCount = 0)
        {
            return new KPIDashboardDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region KPIWidget Mappings

        /// <summary>
        /// Maps a KPIWidget entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of KPIWidget entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated KPIWidgetIndexViewModel</returns>
        public static KPIWidgetIndexViewModel ToIndexViewModel(
            IEnumerable<KPIWidget> entities, int page, int pageSize, int totalCount)
        {
            return new KPIWidgetIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a KPIWidget entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New KPIWidgetCreateViewModel with defaults</returns>
        public static KPIWidgetCreateViewModel ToCreateViewModel()
        {
            return new KPIWidgetCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a KPIWidgetCreateViewModel back to a KPIWidget entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New KPIWidget entity</returns>
        public static KPIWidget ToEntity(KPIWidgetCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new KPIWidget();
            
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
        /// Maps a KPIWidget entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated KPIWidgetEditViewModel</returns>
        public static KPIWidgetEditViewModel ToEditViewModel(KPIWidget entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new KPIWidgetEditViewModel();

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
        /// Updates a KPIWidget entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(KPIWidget entity, KPIWidgetEditViewModel viewModel)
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
        /// Maps a KPIWidget entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated KPIWidgetDetailsViewModel</returns>
        public static KPIWidgetDetailsViewModel ToDetailsViewModel(
            KPIWidget entity, string plantName = null, int relatedCount = 0)
        {
            return new KPIWidgetDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion

    }
}

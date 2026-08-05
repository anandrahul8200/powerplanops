using System;
using System.Collections.Generic;
using System.Linq;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Mapping
{
    /// <summary>
    /// Mapping profile for Safety domain entities.
    /// Provides methods to convert between entity models and view models.
    /// </summary>
    public static class SafetyMappingProfile
    {

        #region Incident Mappings

        /// <summary>
        /// Maps a Incident entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of Incident entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated IncidentIndexViewModel</returns>
        public static IncidentIndexViewModel ToIndexViewModel(
            IEnumerable<Incident> entities, int page, int pageSize, int totalCount)
        {
            return new IncidentIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a Incident entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New IncidentCreateViewModel with defaults</returns>
        public static IncidentCreateViewModel ToCreateViewModel()
        {
            return new IncidentCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a IncidentCreateViewModel back to a Incident entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New Incident entity</returns>
        public static Incident ToEntity(IncidentCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new Incident();
            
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
        /// Maps a Incident entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated IncidentEditViewModel</returns>
        public static IncidentEditViewModel ToEditViewModel(Incident entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new IncidentEditViewModel();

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
        /// Updates a Incident entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(Incident entity, IncidentEditViewModel viewModel)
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
        /// Maps a Incident entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated IncidentDetailsViewModel</returns>
        public static IncidentDetailsViewModel ToDetailsViewModel(
            Incident entity, string plantName = null, int relatedCount = 0)
        {
            return new IncidentDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region SafetyInspection Mappings

        /// <summary>
        /// Maps a SafetyInspection entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of SafetyInspection entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated SafetyInspectionIndexViewModel</returns>
        public static SafetyInspectionIndexViewModel ToIndexViewModel(
            IEnumerable<SafetyInspection> entities, int page, int pageSize, int totalCount)
        {
            return new SafetyInspectionIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a SafetyInspection entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New SafetyInspectionCreateViewModel with defaults</returns>
        public static SafetyInspectionCreateViewModel ToCreateViewModel()
        {
            return new SafetyInspectionCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a SafetyInspectionCreateViewModel back to a SafetyInspection entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New SafetyInspection entity</returns>
        public static SafetyInspection ToEntity(SafetyInspectionCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new SafetyInspection();
            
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
        /// Maps a SafetyInspection entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated SafetyInspectionEditViewModel</returns>
        public static SafetyInspectionEditViewModel ToEditViewModel(SafetyInspection entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new SafetyInspectionEditViewModel();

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
        /// Updates a SafetyInspection entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(SafetyInspection entity, SafetyInspectionEditViewModel viewModel)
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
        /// Maps a SafetyInspection entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated SafetyInspectionDetailsViewModel</returns>
        public static SafetyInspectionDetailsViewModel ToDetailsViewModel(
            SafetyInspection entity, string plantName = null, int relatedCount = 0)
        {
            return new SafetyInspectionDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region SafetyPermit Mappings

        /// <summary>
        /// Maps a SafetyPermit entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of SafetyPermit entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated SafetyPermitIndexViewModel</returns>
        public static SafetyPermitIndexViewModel ToIndexViewModel(
            IEnumerable<SafetyPermit> entities, int page, int pageSize, int totalCount)
        {
            return new SafetyPermitIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a SafetyPermit entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New SafetyPermitCreateViewModel with defaults</returns>
        public static SafetyPermitCreateViewModel ToCreateViewModel()
        {
            return new SafetyPermitCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a SafetyPermitCreateViewModel back to a SafetyPermit entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New SafetyPermit entity</returns>
        public static SafetyPermit ToEntity(SafetyPermitCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new SafetyPermit();
            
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
        /// Maps a SafetyPermit entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated SafetyPermitEditViewModel</returns>
        public static SafetyPermitEditViewModel ToEditViewModel(SafetyPermit entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new SafetyPermitEditViewModel();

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
        /// Updates a SafetyPermit entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(SafetyPermit entity, SafetyPermitEditViewModel viewModel)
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
        /// Maps a SafetyPermit entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated SafetyPermitDetailsViewModel</returns>
        public static SafetyPermitDetailsViewModel ToDetailsViewModel(
            SafetyPermit entity, string plantName = null, int relatedCount = 0)
        {
            return new SafetyPermitDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region SafetyAction Mappings

        /// <summary>
        /// Maps a SafetyAction entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of SafetyAction entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated SafetyActionIndexViewModel</returns>
        public static SafetyActionIndexViewModel ToIndexViewModel(
            IEnumerable<SafetyAction> entities, int page, int pageSize, int totalCount)
        {
            return new SafetyActionIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a SafetyAction entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New SafetyActionCreateViewModel with defaults</returns>
        public static SafetyActionCreateViewModel ToCreateViewModel()
        {
            return new SafetyActionCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a SafetyActionCreateViewModel back to a SafetyAction entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New SafetyAction entity</returns>
        public static SafetyAction ToEntity(SafetyActionCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new SafetyAction();
            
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
        /// Maps a SafetyAction entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated SafetyActionEditViewModel</returns>
        public static SafetyActionEditViewModel ToEditViewModel(SafetyAction entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new SafetyActionEditViewModel();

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
        /// Updates a SafetyAction entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(SafetyAction entity, SafetyActionEditViewModel viewModel)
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
        /// Maps a SafetyAction entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated SafetyActionDetailsViewModel</returns>
        public static SafetyActionDetailsViewModel ToDetailsViewModel(
            SafetyAction entity, string plantName = null, int relatedCount = 0)
        {
            return new SafetyActionDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region IncidentInvestigation Mappings

        /// <summary>
        /// Maps a IncidentInvestigation entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of IncidentInvestigation entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated IncidentInvestigationIndexViewModel</returns>
        public static IncidentInvestigationIndexViewModel ToIndexViewModel(
            IEnumerable<IncidentInvestigation> entities, int page, int pageSize, int totalCount)
        {
            return new IncidentInvestigationIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a IncidentInvestigation entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New IncidentInvestigationCreateViewModel with defaults</returns>
        public static IncidentInvestigationCreateViewModel ToCreateViewModel()
        {
            return new IncidentInvestigationCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a IncidentInvestigationCreateViewModel back to a IncidentInvestigation entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New IncidentInvestigation entity</returns>
        public static IncidentInvestigation ToEntity(IncidentInvestigationCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new IncidentInvestigation();
            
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
        /// Maps a IncidentInvestigation entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated IncidentInvestigationEditViewModel</returns>
        public static IncidentInvestigationEditViewModel ToEditViewModel(IncidentInvestigation entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new IncidentInvestigationEditViewModel();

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
        /// Updates a IncidentInvestigation entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(IncidentInvestigation entity, IncidentInvestigationEditViewModel viewModel)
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
        /// Maps a IncidentInvestigation entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated IncidentInvestigationDetailsViewModel</returns>
        public static IncidentInvestigationDetailsViewModel ToDetailsViewModel(
            IncidentInvestigation entity, string plantName = null, int relatedCount = 0)
        {
            return new IncidentInvestigationDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion

    }
}

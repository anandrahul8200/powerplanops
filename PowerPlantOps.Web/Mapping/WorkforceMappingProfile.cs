using System;
using System.Collections.Generic;
using System.Linq;
using PowerPlantOps.Web.Models.Workforce;
using PowerPlantOps.Web.ViewModels.Workforce;

namespace PowerPlantOps.Web.Mapping
{
    /// <summary>
    /// Mapping profile for Workforce domain entities.
    /// Provides methods to convert between entity models and view models.
    /// </summary>
    public static class WorkforceMappingProfile
    {

        #region Employee Mappings

        /// <summary>
        /// Maps a Employee entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of Employee entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated EmployeeIndexViewModel</returns>
        public static EmployeeIndexViewModel ToIndexViewModel(
            IEnumerable<Employee> entities, int page, int pageSize, int totalCount)
        {
            return new EmployeeIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a Employee entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New EmployeeCreateViewModel with defaults</returns>
        public static EmployeeCreateViewModel ToCreateViewModel()
        {
            return new EmployeeCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a EmployeeCreateViewModel back to a Employee entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New Employee entity</returns>
        public static Employee ToEntity(EmployeeCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new Employee();
            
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
        /// Maps a Employee entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated EmployeeEditViewModel</returns>
        public static EmployeeEditViewModel ToEditViewModel(Employee entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new EmployeeEditViewModel();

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
        /// Updates a Employee entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(Employee entity, EmployeeEditViewModel viewModel)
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
        /// Maps a Employee entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated EmployeeDetailsViewModel</returns>
        public static EmployeeDetailsViewModel ToDetailsViewModel(
            Employee entity, string plantName = null, int relatedCount = 0)
        {
            return new EmployeeDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region Department Mappings

        /// <summary>
        /// Maps a Department entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of Department entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated DepartmentIndexViewModel</returns>
        public static DepartmentIndexViewModel ToIndexViewModel(
            IEnumerable<Department> entities, int page, int pageSize, int totalCount)
        {
            return new DepartmentIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a Department entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New DepartmentCreateViewModel with defaults</returns>
        public static DepartmentCreateViewModel ToCreateViewModel()
        {
            return new DepartmentCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a DepartmentCreateViewModel back to a Department entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New Department entity</returns>
        public static Department ToEntity(DepartmentCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new Department();
            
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
        /// Maps a Department entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated DepartmentEditViewModel</returns>
        public static DepartmentEditViewModel ToEditViewModel(Department entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new DepartmentEditViewModel();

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
        /// Updates a Department entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(Department entity, DepartmentEditViewModel viewModel)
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
        /// Maps a Department entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated DepartmentDetailsViewModel</returns>
        public static DepartmentDetailsViewModel ToDetailsViewModel(
            Department entity, string plantName = null, int relatedCount = 0)
        {
            return new DepartmentDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region EmployeeShift Mappings

        /// <summary>
        /// Maps a EmployeeShift entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of EmployeeShift entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated EmployeeShiftIndexViewModel</returns>
        public static EmployeeShiftIndexViewModel ToIndexViewModel(
            IEnumerable<EmployeeShift> entities, int page, int pageSize, int totalCount)
        {
            return new EmployeeShiftIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a EmployeeShift entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New EmployeeShiftCreateViewModel with defaults</returns>
        public static EmployeeShiftCreateViewModel ToCreateViewModel()
        {
            return new EmployeeShiftCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a EmployeeShiftCreateViewModel back to a EmployeeShift entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New EmployeeShift entity</returns>
        public static EmployeeShift ToEntity(EmployeeShiftCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new EmployeeShift();
            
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
        /// Maps a EmployeeShift entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated EmployeeShiftEditViewModel</returns>
        public static EmployeeShiftEditViewModel ToEditViewModel(EmployeeShift entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new EmployeeShiftEditViewModel();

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
        /// Updates a EmployeeShift entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(EmployeeShift entity, EmployeeShiftEditViewModel viewModel)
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
        /// Maps a EmployeeShift entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated EmployeeShiftDetailsViewModel</returns>
        public static EmployeeShiftDetailsViewModel ToDetailsViewModel(
            EmployeeShift entity, string plantName = null, int relatedCount = 0)
        {
            return new EmployeeShiftDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region TimeEntry Mappings

        /// <summary>
        /// Maps a TimeEntry entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of TimeEntry entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated TimeEntryIndexViewModel</returns>
        public static TimeEntryIndexViewModel ToIndexViewModel(
            IEnumerable<TimeEntry> entities, int page, int pageSize, int totalCount)
        {
            return new TimeEntryIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a TimeEntry entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New TimeEntryCreateViewModel with defaults</returns>
        public static TimeEntryCreateViewModel ToCreateViewModel()
        {
            return new TimeEntryCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a TimeEntryCreateViewModel back to a TimeEntry entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New TimeEntry entity</returns>
        public static TimeEntry ToEntity(TimeEntryCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new TimeEntry();
            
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
        /// Maps a TimeEntry entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated TimeEntryEditViewModel</returns>
        public static TimeEntryEditViewModel ToEditViewModel(TimeEntry entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new TimeEntryEditViewModel();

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
        /// Updates a TimeEntry entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(TimeEntry entity, TimeEntryEditViewModel viewModel)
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
        /// Maps a TimeEntry entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated TimeEntryDetailsViewModel</returns>
        public static TimeEntryDetailsViewModel ToDetailsViewModel(
            TimeEntry entity, string plantName = null, int relatedCount = 0)
        {
            return new TimeEntryDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region LeaveRequest Mappings

        /// <summary>
        /// Maps a LeaveRequest entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of LeaveRequest entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated LeaveRequestIndexViewModel</returns>
        public static LeaveRequestIndexViewModel ToIndexViewModel(
            IEnumerable<LeaveRequest> entities, int page, int pageSize, int totalCount)
        {
            return new LeaveRequestIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a LeaveRequest entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New LeaveRequestCreateViewModel with defaults</returns>
        public static LeaveRequestCreateViewModel ToCreateViewModel()
        {
            return new LeaveRequestCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a LeaveRequestCreateViewModel back to a LeaveRequest entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New LeaveRequest entity</returns>
        public static LeaveRequest ToEntity(LeaveRequestCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new LeaveRequest();
            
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
        /// Maps a LeaveRequest entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated LeaveRequestEditViewModel</returns>
        public static LeaveRequestEditViewModel ToEditViewModel(LeaveRequest entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new LeaveRequestEditViewModel();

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
        /// Updates a LeaveRequest entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(LeaveRequest entity, LeaveRequestEditViewModel viewModel)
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
        /// Maps a LeaveRequest entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated LeaveRequestDetailsViewModel</returns>
        public static LeaveRequestDetailsViewModel ToDetailsViewModel(
            LeaveRequest entity, string plantName = null, int relatedCount = 0)
        {
            return new LeaveRequestDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion


        #region EmployeeCertification Mappings

        /// <summary>
        /// Maps a EmployeeCertification entity to its IndexViewModel representation.
        /// </summary>
        /// <param name="entities">Collection of EmployeeCertification entities</param>
        /// <param name="page">Current page number</param>
        /// <param name="pageSize">Page size</param>
        /// <param name="totalCount">Total record count</param>
        /// <returns>Populated EmployeeCertificationIndexViewModel</returns>
        public static EmployeeCertificationIndexViewModel ToIndexViewModel(
            IEnumerable<EmployeeCertification> entities, int page, int pageSize, int totalCount)
        {
            return new EmployeeCertificationIndexViewModel
            {
                Items = entities,
                PageNumber = page,
                PageSize = pageSize,
                TotalCount = totalCount,
                TotalPages = (int)Math.Ceiling((double)totalCount / pageSize)
            };
        }

        /// <summary>
        /// Maps a EmployeeCertification entity to its CreateViewModel representation.
        /// </summary>
        /// <returns>New EmployeeCertificationCreateViewModel with defaults</returns>
        public static EmployeeCertificationCreateViewModel ToCreateViewModel()
        {
            return new EmployeeCertificationCreateViewModel
            {
                Status = "Active",
                Priority = "Medium"
            };
        }

        /// <summary>
        /// Maps a EmployeeCertificationCreateViewModel back to a EmployeeCertification entity.
        /// </summary>
        /// <param name="viewModel">The create view model</param>
        /// <returns>New EmployeeCertification entity</returns>
        public static EmployeeCertification ToEntity(EmployeeCertificationCreateViewModel viewModel)
        {
            if (viewModel == null) throw new ArgumentNullException(nameof(viewModel));

            var entity = new EmployeeCertification();
            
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
        /// Maps a EmployeeCertification entity to its EditViewModel representation.
        /// </summary>
        /// <param name="entity">The entity to map</param>
        /// <returns>Populated EmployeeCertificationEditViewModel</returns>
        public static EmployeeCertificationEditViewModel ToEditViewModel(EmployeeCertification entity)
        {
            if (entity == null) throw new ArgumentNullException(nameof(entity));

            var viewModel = new EmployeeCertificationEditViewModel();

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
        /// Updates a EmployeeCertification entity from an EditViewModel.
        /// </summary>
        /// <param name="entity">The entity to update</param>
        /// <param name="viewModel">The view model with updated values</param>
        public static void UpdateFromViewModel(EmployeeCertification entity, EmployeeCertificationEditViewModel viewModel)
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
        /// Maps a EmployeeCertification entity to its DetailsViewModel.
        /// </summary>
        /// <param name="entity">The entity</param>
        /// <param name="plantName">The plant name</param>
        /// <param name="relatedCount">Count of related records</param>
        /// <returns>Populated EmployeeCertificationDetailsViewModel</returns>
        public static EmployeeCertificationDetailsViewModel ToDetailsViewModel(
            EmployeeCertification entity, string plantName = null, int relatedCount = 0)
        {
            return new EmployeeCertificationDetailsViewModel
            {
                Entity = entity,
                PlantName = plantName ?? "Unknown",
                RelatedRecordCount = relatedCount
            };
        }

        #endregion

    }
}

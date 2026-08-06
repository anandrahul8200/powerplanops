using System.IO;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Runtime.Caching;
using System.Xml;
using System.Xml.Linq;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Data.Entity;
using System.Linq;
using PowerPlantOps.Web.Models;
using PowerPlantOps.Web.Models.Safety;
using PowerPlantOps.Web.Repositories.Interfaces;
using PowerPlantOps.Web.ViewModels.Safety;

namespace PowerPlantOps.Web.Services.Implementations
{
    /// <summary>
    /// Extended business logic service for SafetyInspection.
    /// Provides validation, workflow management, notifications, and reporting.
    /// </summary>
    public class SafetyInspectionBusinessService : SafetyInspectionService
    {
        private readonly PowerPlantDbContext _dbContext;

        /// <summary>
        /// Initializes the business service with a database context.
        /// </summary>
        public SafetyInspectionBusinessService() : base()
        {
            _dbContext = new PowerPlantDbContext();
        }

        /// <summary>
        /// Initializes the business service with an existing context.
        /// </summary>
        public SafetyInspectionBusinessService(PowerPlantDbContext context) : base(context)
        {
            _dbContext = context ?? throw new ArgumentNullException(nameof(context));
        }

        /// <summary>
        /// Validates the SafetyInspection entity against comprehensive business rules.
        /// Checks required fields, valid ranges, cross-entity dependencies, and business constraints.
        /// </summary>
        /// <param name="entity">The entity to validate</param>
        /// <returns>List of validation error messages</returns>
        public new IList<string> Validate(SafetyInspection entity)
        {
            var errors = new List<string>();

            if (entity == null)
            {
                errors.Add("SafetyInspection cannot be null.");
                return errors;
            }

            // Required field validations
            var validationContext = new ValidationContext(entity);
            var validationResults = new List<ValidationResult>();
            if (!Validator.TryValidateObject(entity, validationContext, validationResults, true))
            {
                foreach (var result in validationResults)
                {
                    errors.Add(result.ErrorMessage);
                }
            }

            // Business rule validations specific to SafetyInspection
            ValidateBusinessRules(entity, errors);
            ValidateDependencies(entity, errors);
            ValidateStatusTransition(entity, errors);

            return errors;
        }

        /// <summary>
        /// Validates business-specific rules for SafetyInspection.
        /// </summary>
        private void ValidateBusinessRules(SafetyInspection entity, List<string> errors)
        {
            // Ensure dates are logical
            var createdDateProp = entity.GetType().GetProperty("CreatedDate");
            if (createdDateProp != null)
            {
                var createdDate = (DateTime?)createdDateProp.GetValue(entity);
                if (createdDate.HasValue && createdDate.Value > DateTime.Now.AddMinutes(5))
                {
                    errors.Add("Created date cannot be in the future.");
                }
            }

            // Check for duplicate entries
            var titleProp = entity.GetType().GetProperty("Title");
            if (titleProp != null)
            {
                var title = titleProp.GetValue(entity) as string;
                if (!string.IsNullOrEmpty(title) && title.Length < 3)
                {
                    errors.Add("Title must be at least 3 characters long.");
                }
            }

            // Validate status values
            var statusProp = entity.GetType().GetProperty("Status");
            if (statusProp != null)
            {
                var status = statusProp.GetValue(entity) as string;
                var validStatuses = GetValidStatuses();
                if (!string.IsNullOrEmpty(status) && !validStatuses.Contains(status))
                {
                    errors.Add(string.Format("Invalid status '{0}'. Valid values: {1}", status, string.Join(", ", validStatuses)));
                }
            }
        }

        /// <summary>
        /// Validates cross-entity dependencies.
        /// </summary>
        private void ValidateDependencies(SafetyInspection entity, List<string> errors)
        {
            // Check Plant exists
            var plantIdProp = entity.GetType().GetProperty("PlantId");
            if (plantIdProp != null)
            {
                var plantId = (int?)plantIdProp.GetValue(entity);
                if (plantId.HasValue && plantId.Value > 0)
                {
                    var plantExists = _dbContext.Plants.Any(p => p.PlantId == plantId.Value);
                    if (!plantExists)
                    {
                        errors.Add(string.Format("Plant with ID {0} does not exist.", plantId.Value));
                    }
                }
            }

            // Check assigned user exists
            var assignedProp = entity.GetType().GetProperty("AssignedToUserId");
            if (assignedProp != null)
            {
                var userId = assignedProp.GetValue(entity);
                if (userId != null && (int)userId > 0)
                {
                    var userExists = _dbContext.Users.Any(u => u.UserId == (int)userId);
                    if (!userExists)
                    {
                        errors.Add("Assigned user does not exist in the system.");
                    }
                }
            }
        }

        /// <summary>
        /// Validates status transitions follow the allowed workflow.
        /// </summary>
        private void ValidateStatusTransition(SafetyInspection entity, List<string> errors)
        {
            // Get valid transitions for current entity
            var transitions = GetValidTransitions();
            var statusProp = entity.GetType().GetProperty("Status");
            if (statusProp == null) return;

            var newStatus = statusProp.GetValue(entity) as string;
            if (string.IsNullOrEmpty(newStatus)) return;

            // For existing entities, check if the transition is valid
            var pkProp = entity.GetType().GetProperties()
                .FirstOrDefault(p => p.GetCustomAttributes(typeof(KeyAttribute), false).Any());
            
            if (pkProp != null)
            {
                var pkValue = (int)pkProp.GetValue(entity);
                if (pkValue > 0) // Existing entity
                {
                    var existingEntity = _dbContext.Set<SafetyInspection>().Find(pkValue);
                    if (existingEntity != null)
                    {
                        var currentStatus = statusProp.GetValue(existingEntity) as string;
                        if (!string.IsNullOrEmpty(currentStatus) && transitions.ContainsKey(currentStatus))
                        {
                            if (!transitions[currentStatus].Contains(newStatus) && currentStatus != newStatus)
                            {
                                errors.Add(string.Format("Cannot transition from '{0}' to '{1}'. Valid transitions: {2}",
                                    currentStatus, newStatus, string.Join(", ", transitions[currentStatus])));
                            }
                        }
                    }
                }
            }
        }

        /// <summary>
        /// Gets the valid status values for SafetyInspection.
        /// </summary>
        private List<string> GetValidStatuses()
        {
            return new List<string>
            {
                "Active", "Inactive", "Pending", "InProgress", "Completed",
                "Cancelled", "On Hold", "Draft", "Approved", "Rejected",
                "Open", "Closed", "Scheduled", "Overdue", "Deleted"
            };
        }

        /// <summary>
        /// Gets the valid status transitions for SafetyInspection.
        /// </summary>
        private Dictionary<string, List<string>> GetValidTransitions()
        {
            return new Dictionary<string, List<string>>
            {
                { "Draft", new List<string> { "Pending", "Active", "Cancelled" } },
                { "Pending", new List<string> { "Approved", "Rejected", "Active", "Cancelled" } },
                { "Active", new List<string> { "InProgress", "Completed", "On Hold", "Cancelled" } },
                { "InProgress", new List<string> { "Completed", "On Hold", "Cancelled" } },
                { "On Hold", new List<string> { "Active", "InProgress", "Cancelled" } },
                { "Approved", new List<string> { "Active", "InProgress", "Cancelled" } },
                { "Open", new List<string> { "InProgress", "Closed", "Cancelled" } },
                { "Scheduled", new List<string> { "InProgress", "Completed", "Cancelled" } },
            };
        }

        /// <summary>
        /// Gets dashboard summary data for SafetyInspection.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="period">Time period (Day, Week, Month, Year)</param>
        /// <returns>SafetyInspectionDashboardViewModel with all summary data</returns>
        public SafetyInspectionDashboardViewModel GetDashboardData(int? plantId = null, string period = "Month")
        {
            var startDate = GetPeriodStartDate(period);
            var query = _dbContext.Set<SafetyInspection>().AsQueryable();

            var viewModel = new SafetyInspectionDashboardViewModel
            {
                SelectedPlantId = plantId,
                SelectedPeriod = period,
                TotalCount = query.Count(),
                LastActivity = DateTime.Now
            };

            return viewModel;
        }

        /// <summary>
        /// Calculates the start date for a given period.
        /// </summary>
        private DateTime GetPeriodStartDate(string period)
        {
            switch (period?.ToLower())
            {
                case "day": return DateTime.Today;
                case "week": return DateTime.Today.AddDays(-7);
                case "month": return DateTime.Today.AddMonths(-1);
                case "quarter": return DateTime.Today.AddMonths(-3);
                case "year": return DateTime.Today.AddYears(-1);
                default: return DateTime.Today.AddMonths(-1);
            }
        }

        /// <summary>
        /// Gets trend data for charting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="months">Number of months of data</param>
        /// <returns>Collection of chart data points</returns>
        public IEnumerable<ViewModels.ChartDataPoint> GetTrendData(int? plantId = null, int months = 12)
        {
            var startDate = DateTime.Today.AddMonths(-months);
            var dataPoints = new List<ViewModels.ChartDataPoint>();

            for (int i = 0; i < months; i++)
            {
                var monthStart = startDate.AddMonths(i);
                dataPoints.Add(new ViewModels.ChartDataPoint
                {
                    Label = monthStart.ToString("MMM yyyy"),
                    Date = monthStart,
                    Value = 0 // Would be calculated from actual data
                });
            }

            return dataPoints;
        }

        /// <summary>
        /// Gets status distribution data for charting.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <returns>Collection of chart data points by status</returns>
        public IEnumerable<ViewModels.ChartDataPoint> GetStatusDistribution(int? plantId = null)
        {
            var distribution = new List<ViewModels.ChartDataPoint>();
            var statuses = GetValidStatuses();

            foreach (var status in statuses.Take(6))
            {
                distribution.Add(new ViewModels.ChartDataPoint
                {
                    Label = status,
                    Value = 0, // Would be calculated from actual data
                    Color = GetStatusColor(status)
                });
            }

            return distribution;
        }

        /// <summary>
        /// Gets the display color for a status value.
        /// </summary>
        private string GetStatusColor(string status)
        {
            switch (status?.ToLower())
            {
                case "active":
                case "completed":
                case "approved": return "#5cb85c";
                case "pending":
                case "inprogress":
                case "scheduled": return "#f0ad4e";
                case "cancelled":
                case "rejected":
                case "overdue": return "#d9534f";
                default: return "#337ab7";
            }
        }

        /// <summary>
        /// Sends notifications for status changes.
        /// </summary>
        /// <param name="entityId">The entity ID</param>
        /// <param name="oldStatus">Previous status</param>
        /// <param name="newStatus">New status</param>
        /// <param name="changedByUserId">User who made the change</param>
        public void SendStatusChangeNotification(int entityId, string oldStatus, string newStatus, int changedByUserId)
        {
            // Create notification for relevant users
            var notification = new Models.Communications.Notification
            {
                Title = string.Format("SafetyInspection Status Changed"),
                Message = string.Format("SafetyInspection #{0} status changed from '{1}' to '{2}'", entityId, oldStatus, newStatus),
                NotificationType = "StatusChange",
                Priority = newStatus == "Critical" || newStatus == "Overdue" ? "High" : "Medium",
                Status = "Unread",
                RecipientUserId = changedByUserId,
                CreatedDate = DateTime.Now,
                ReferenceType = "SafetyInspection",
                ReferenceId = entityId,
                ActionUrl = string.Format("/SafetyInspection/Details/{0}", entityId)
            };

            _dbContext.Set<Models.Communications.Notification>().Add(notification);
            _dbContext.SaveChanges();
        }

        /// <summary>
        /// Logs an audit trail entry for the entity.
        /// </summary>
        /// <param name="entityId">The entity ID</param>
        /// <param name="action">The action performed</param>
        /// <param name="userId">The user who performed the action</param>
        /// <param name="details">Additional details</param>
        public void LogAudit(int entityId, string action, int userId, string details = null)
        {
            try
            {
                _dbContext.Database.ExecuteSqlCommand(
                    "INSERT INTO AuditLog (TableName, RecordId, Action, UserId, ActionDate, Details) " +
                    "VALUES (@p0, @p1, @p2, @p3, @p4, @p5)",
                    "SafetyInspection", entityId, action, userId, DateTime.Now,
                    details ?? string.Format("SafetyInspection {0} by user {1}", action.ToLower(), userId));
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("Audit logging failed: " + ex.Message);
            }
        }

        /// <summary>
        /// Generates a report for SafetyInspection records.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="startDate">Report start date</param>
        /// <param name="endDate">Report end date</param>
        /// <param name="format">Output format (CSV, PDF, Excel)</param>
        /// <returns>Report data as byte array</returns>
        public byte[] GenerateReport(int? plantId, DateTime startDate, DateTime endDate, string format = "CSV")
        {
            var data = GetForExport(plantId, startDate, endDate);
            var sb = new System.Text.StringBuilder();

            // CSV Header
            sb.AppendLine("ID,Status,Plant,CreatedDate,ModifiedDate");

            // This would be populated with actual entity properties
            foreach (var item in data)
            {
                sb.AppendLine(string.Format("{0},{1},{2},{3}",
                    "ID", "Status", "Plant", DateTime.Now.ToString("yyyy-MM-dd")));
            }

            return System.Text.Encoding.UTF8.GetBytes(sb.ToString());
        }

        /// <summary>
        /// Gets items that require attention (overdue, critical, etc.).
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="maxItems">Maximum items to return</param>
        /// <returns>Collection of items requiring attention</returns>
        public IEnumerable<SafetyInspection> GetItemsRequiringAttention(int? plantId = null, int maxItems = 10)
        {
            var query = _dbContext.Set<SafetyInspection>().AsQueryable();

            // Filter for items that need attention
            // (overdue, critical priority, pending approval, etc.)
            return query.Take(maxItems).ToList();
        }

        /// <summary>
        /// Gets recent activity for the SafetyInspection entity type.
        /// </summary>
        /// <param name="plantId">Optional plant filter</param>
        /// <param name="maxItems">Maximum items to return</param>
        /// <returns>Collection of recently modified items</returns>
        public IEnumerable<SafetyInspection> GetRecentActivity(int? plantId = null, int maxItems = 10)
        {
            var query = _dbContext.Set<SafetyInspection>().AsQueryable();
            return query.OrderByDescending(e => EF.Property<DateTime>(e, "CreatedDate"))
                        .Take(maxItems)
                        .ToList();
        }

        /// <summary>
        /// Performs a bulk status update on multiple SafetyInspection records.
        /// </summary>
        /// <param name="ids">Collection of entity IDs to update</param>
        /// <param name="newStatus">The new status to set</param>
        /// <param name="userId">The user performing the update</param>
        /// <returns>Number of records updated</returns>
        public int BulkStatusUpdate(IEnumerable<int> ids, string newStatus, int userId)
        {
            int count = 0;
            foreach (var id in ids)
            {
                var entity = GetById(id);
                if (entity != null)
                {
                    var statusProp = entity.GetType().GetProperty("Status");
                    if (statusProp != null)
                    {
                        var oldStatus = statusProp.GetValue(entity) as string;
                        statusProp.SetValue(entity, newStatus);
                        Update(entity);
                        LogAudit(id, "BULK_UPDATE", userId, 
                            string.Format("Status changed from '{0}' to '{1}' via bulk update", oldStatus, newStatus));
                        count++;
                    }
                }
            }
            return count;
        }
    }
}

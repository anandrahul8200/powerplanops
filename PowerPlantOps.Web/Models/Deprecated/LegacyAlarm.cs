using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace PowerPlantOps.Web.Models.Deprecated
{
    /// <summary>
    /// DEPRECATED MODEL: Was used with the old Wonderware SCADA integration.
    /// Wonderware was replaced with a newer DCS in 2019.
    /// Table still exists in DB but hasn't been written to since 2019.
    /// No controller, view, or service references this model.
    /// 
    /// The AlarmHistory table has ~2 million old records taking up 8GB.
    /// DBA has been asked to archive/purge but it's low priority.
    /// </summary>
    [Table("AlarmHistory_OLD")]
    [Obsolete("Wonderware integration removed 2019. Table still exists but unused.")]
    public class LegacyAlarm
    {
        [Key]
        public long AlarmId { get; set; }

        [StringLength(50)]
        public string TagName { get; set; }

        [StringLength(200)]
        public string AlarmMessage { get; set; }

        [StringLength(50)]
        public string AlarmType { get; set; }

        [StringLength(50)]
        public string Priority { get; set; }

        public DateTime AlarmTime { get; set; }

        public DateTime? AckTime { get; set; }

        public DateTime? ClearTime { get; set; }

        [StringLength(50)]
        public string OperatorId { get; set; }

        [StringLength(100)]
        public string AreaName { get; set; }

        public int? PlantId { get; set; }

        public decimal? AlarmValue { get; set; }

        public decimal? SetPoint { get; set; }
    }

    /// <summary>
    /// DEPRECATED: Old shift log model from paper-to-digital conversion (2013)
    /// Replaced by EmployeeShifts table in 2020
    /// </summary>
    [Table("ShiftLogs_Archive")]
    [Obsolete("Replaced by EmployeeShifts table")]
    public class LegacyShiftLog
    {
        [Key]
        public int LogId { get; set; }

        public DateTime ShiftDate { get; set; }

        [StringLength(20)]
        public string ShiftType { get; set; }

        [StringLength(100)]
        public string OperatorName { get; set; }

        [StringLength(4000)]
        public string LogEntry { get; set; }

        [StringLength(2000)]
        public string HandoverNotes { get; set; }

        [StringLength(100)]
        public string WeatherConditions { get; set; }

        public decimal? PlantLoad { get; set; }

        public int? AlarmsCount { get; set; }

        public int? TripsCount { get; set; }
    }

    /// <summary>
    /// DEPRECATED: Old vendor rating model (replaced by VendorPerformance)
    /// Nobody remembers why we have both. The old one is still in the DB.
    /// </summary>
    [Table("VendorRatings_OLD")]
    [Obsolete("Use VendorPerformances table instead")]
    public class LegacyVendorRating
    {
        [Key]
        public int RatingId { get; set; }
        public int VendorId { get; set; }
        public int Rating { get; set; }  // 1-5 stars
        public string Comments { get; set; }
        public DateTime RatingDate { get; set; }
        public int RatedByUserId { get; set; }
    }
}

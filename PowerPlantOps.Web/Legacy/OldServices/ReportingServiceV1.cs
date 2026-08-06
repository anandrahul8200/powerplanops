using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace PowerPlantOps.Web.Legacy.OldServices
{
    /// <summary>
    /// DEPRECATED: Original reporting service from 2016.
    /// Replaced by ReportsController and sp_Report_* stored procedures.
    /// DO NOT USE - kept for reference only.
    /// 
    /// TODO: Remove after Q2 2022 (missed deadline - still here)
    /// Last modified: 2019-03-15 by Mike T.
    /// </summary>
    [Obsolete("Use ReportsController instead. This class is no longer maintained.")]
    public class ReportingServiceV1
    {
        private string _connectionString;
        
        // Old hardcoded connection string - was used before we moved to Web.config
        // private const string OLD_CONN = "Server=192.168.1.50;Database=PowerPlantOps_OLD;User Id=sa;Password=P@ssw0rd123;";
        
        public ReportingServiceV1()
        {
            _connectionString = ConfigurationManager.ConnectionStrings["PowerPlantOpsDb"].ConnectionString;
        }

        /// <summary>
        /// DEAD CODE: This method is never called anywhere in the application.
        /// Was originally used for the old Crystal Reports integration (removed in 2018).
        /// </summary>
        public DataSet GetMonthlyGenerationReport(int plantId, int month, int year)
        {
            DataSet ds = new DataSet();
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();
                SqlCommand cmd = new SqlCommand("sp_RPT_MonthlyGeneration_OLD", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@PlantId", plantId);
                cmd.Parameters.AddWithValue("@Month", month);
                cmd.Parameters.AddWithValue("@Year", year);
                
                SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                adapter.Fill(ds);
            }
            return ds;
        }

        /// <summary>
        /// DEAD CODE: Old emissions report - replaced by sp_Report_EmissionsComplianceReport
        /// </summary>
        public DataTable GetEmissionsReport(int plantId, DateTime startDate, DateTime endDate)
        {
            DataTable dt = new DataTable();
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();
                string sql = "SELECT * FROM EmissionsRecords WHERE PlantId = @PlantId AND RecordDate BETWEEN @Start AND @End ORDER BY RecordDate";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@PlantId", plantId);
                cmd.Parameters.AddWithValue("@Start", startDate);
                cmd.Parameters.AddWithValue("@End", endDate);
                
                SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                adapter.Fill(dt);
            }
            return dt;
        }

        /// <summary>
        /// DEAD CODE: Was used for the old PDF export feature (removed 2017)
        /// </summary>
        public byte[] ExportReportToPdf(string reportName, Dictionary<string, object> parameters)
        {
            // Old iTextSharp implementation - library removed from project
            // This code can't even compile anymore since iTextSharp DLL was removed
            throw new NotImplementedException("PDF export removed. Use SSRS for report generation.");
        }

        /// <summary>
        /// DEAD CODE: Old Excel export using EPPlus (now done differently)
        /// </summary>
        public byte[] ExportToExcel(DataTable data, string sheetName)
        {
            // Was using EPPlus library which was removed
            // New export uses CSV format instead
            throw new NotImplementedException("Old Excel export. Use CSV export in ReportsController.");
        }

        // ============================================================
        // NOTE FROM DEVELOPER (2020):
        // "Don't delete this class! The QA team says their automated
        //  regression tests reference it. Need to check with them first."
        // 
        // NOTE FROM DEVELOPER (2021):
        // "QA confirmed they don't use this anymore. Safe to delete."
        //
        // NOTE FROM DEVELOPER (2022):
        // "Still here... someone please delete this"
        // ============================================================

        /// <summary>
        /// DEAD CODE: Old chart data method - was for the Highcharts integration (replaced by Chart.js)
        /// </summary>
        public string GetChartDataJson(int plantId, string chartType, int days)
        {
            // This entire method returned JSON formatted for Highcharts
            // We switched to Chart.js in 2019 and the HomeController.GetGenerationData() handles this now
            var data = new List<object>();
            
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();
                string sql = @"SELECT LogDate, OutputMW FROM GenerationLogs 
                              WHERE PlantId = @PlantId AND LogDate >= DATEADD(DAY, -@Days, GETDATE())
                              ORDER BY LogDate";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@PlantId", plantId);
                cmd.Parameters.AddWithValue("@Days", days);
                
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        data.Add(new { date = reader["LogDate"], value = reader["OutputMW"] });
                    }
                }
            }
            
            // Old: using Newtonsoft manually (now done by JsonResult in controller)
            return Newtonsoft.Json.JsonConvert.SerializeObject(data);
        }

        /// <summary>
        /// DEAD CODE: Was used for email-based report scheduling (feature never completed)
        /// </summary>
        public void ScheduleReport(string reportName, string recipientEmail, string frequency)
        {
            // TODO: This was supposed to integrate with SQL Server Agent
            // but we never got approval for the email server setup
            // Feature was descoped in Sprint 23 (2018)
            throw new NotImplementedException("Report scheduling was never implemented.");
        }

        /// <summary>
        /// DEAD CODE: Old dashboard data aggregation - replaced by sp_Dashboard_ExecutiveSummary
        /// </summary>
        public Dictionary<string, object> GetDashboardData_OLD(int? plantId)
        {
            var result = new Dictionary<string, object>();
            
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                conn.Open();
                
                // Total generation
                SqlCommand cmd1 = new SqlCommand("SELECT ISNULL(SUM(OutputMW), 0) FROM GenerationLogs WHERE LogDate = CAST(GETDATE() AS DATE)" + (plantId.HasValue ? " AND PlantId = " + plantId.Value : ""), conn);
                result["TotalGeneration"] = cmd1.ExecuteScalar();
                
                // Equipment count
                SqlCommand cmd2 = new SqlCommand("SELECT COUNT(*) FROM Equipment WHERE Status = 'Running'" + (plantId.HasValue ? " AND PlantId = " + plantId.Value : ""), conn);
                result["RunningEquipment"] = cmd2.ExecuteScalar();
                
                // This is a SQL injection vulnerability that was never fixed!
                // The plantId is directly concatenated into the query string
                // Another reason to modernize...
            }
            
            return result;
        }
    }
}

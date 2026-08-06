using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Text;

namespace PowerPlantOps.Web.Legacy.Deprecated
{
    /// <summary>
    /// DEPRECATED: Old data export utility class.
    /// Was used before we added CSV export to individual controllers.
    /// All methods are now unreachable (no callers).
    /// 
    /// Tech Debt Ticket: JIRA-3892
    /// "Remove DataExportUtility - all exports now handled by controllers"
    /// Created: Jan 2021 | Status: Backlog (never prioritized)
    /// </summary>
    public class DataExportUtility
    {
        // Old export path - server no longer exists
        private static readonly string EXPORT_PATH = @"\\FILESERVER01\PowerPlantExports\";
        
        // Old FTP credentials for external reporting (decommissioned 2019)
        // private const string FTP_HOST = "ftp.regulatory-reports.gov";
        // private const string FTP_USER = "powerplant_upload";
        // private const string FTP_PASS = "R3gul@t0ry2018";

        /// <summary>
        /// DEAD CODE: Old CSV export method
        /// </summary>
        public static string ExportToCsv(DataTable table, string fileName)
        {
            StringBuilder sb = new StringBuilder();
            
            // Headers
            string[] columnNames = new string[table.Columns.Count];
            for (int i = 0; i < table.Columns.Count; i++)
            {
                columnNames[i] = table.Columns[i].ColumnName;
            }
            sb.AppendLine(string.Join(",", columnNames));
            
            // Data rows
            foreach (DataRow row in table.Rows)
            {
                string[] fields = new string[table.Columns.Count];
                for (int i = 0; i < table.Columns.Count; i++)
                {
                    fields[i] = "\"" + row[i].ToString().Replace("\"", "\"\"") + "\"";
                }
                sb.AppendLine(string.Join(",", fields));
            }

            string filePath = Path.Combine(EXPORT_PATH, fileName + "_" + DateTime.Now.ToString("yyyyMMddHHmmss") + ".csv");
            
            // This will fail - FILESERVER01 doesn't exist anymore
            File.WriteAllText(filePath, sb.ToString());
            
            return filePath;
        }

        /// <summary>
        /// DEAD CODE: Old method to upload to regulatory FTP
        /// </summary>
        public static bool UploadToRegulatoryFtp(string localFilePath, string remoteFileName)
        {
            // FTP server was decommissioned in 2019
            // Regulatory submissions now done through web portal
            throw new NotSupportedException("FTP upload no longer available. Use web portal at https://regulatory.gov/submit");
        }

        /// <summary>
        /// DEAD CODE: Old XML export for integration with SAP
        /// SAP integration project was cancelled in 2018
        /// </summary>
        public static string ExportToXml(DataTable table, string rootElement)
        {
            // Was used for SAP IDOC format export
            // SAP implementation was cancelled due to budget cuts
            table.TableName = rootElement;
            
            using (StringWriter sw = new StringWriter())
            {
                table.WriteXml(sw);
                return sw.ToString();
            }
        }

        /// <summary>
        /// DEAD CODE: Old method that generated fixed-width text files for mainframe integration
        /// Mainframe was retired in 2017
        /// </summary>
        public static string ExportToFixedWidth(DataTable table, Dictionary<string, int> columnWidths)
        {
            StringBuilder sb = new StringBuilder();
            
            foreach (DataRow row in table.Rows)
            {
                foreach (var col in columnWidths)
                {
                    string value = row[col.Key]?.ToString() ?? "";
                    sb.Append(value.PadRight(col.Value).Substring(0, col.Value));
                }
                sb.AppendLine();
            }
            
            return sb.ToString();
        }
    }
}

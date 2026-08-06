using System;
using System.Net.Mail;
using System.Configuration;

namespace PowerPlantOps.Web.Legacy.Deprecated
{
    /// <summary>
    /// DEPRECATED: Old email notification helper from 2015.
    /// Was replaced by the Notifications table and in-app notifications.
    /// 
    /// WARNING: Contains hardcoded SMTP credentials (yes, really)
    /// These credentials are expired but this is still a security issue.
    /// 
    /// Ticket to remove: JIRA-4521 (created 2020, never actioned)
    /// </summary>
    [Obsolete("Replaced by NotificationController. Remove ASAP - contains hardcoded creds.")]
    public static class OldNotificationHelper
    {
        // SECURITY ISSUE: Hardcoded SMTP credentials
        // These don't work anymore but should never have been in source code
        private const string SMTP_SERVER = "mail.oldserver.internal";
        private const int SMTP_PORT = 587;
        private const string SMTP_USER = "powerplant.notifications@company.com";
        private const string SMTP_PASS = "N0t1fy2016!"; // EXPIRED - server decommissioned
        
        // Old distribution lists - most of these don't exist anymore
        private const string DL_SAFETY = "safety-team@company.com";
        private const string DL_MAINTENANCE = "maint-team@company.com";
        private const string DL_MANAGEMENT = "plant-management@company.com";
        private const string DL_ALL_STAFF = "all-plant-staff@company.com";

        /// <summary>
        /// DEAD CODE: Never called. Was for incident email notifications.
        /// </summary>
        public static bool SendIncidentAlert(string subject, string body, string severity)
        {
            try
            {
                string[] recipients;
                switch (severity.ToUpper())
                {
                    case "CRITICAL":
                        recipients = new[] { DL_SAFETY, DL_MANAGEMENT, DL_ALL_STAFF };
                        break;
                    case "HIGH":
                        recipients = new[] { DL_SAFETY, DL_MANAGEMENT };
                        break;
                    default:
                        recipients = new[] { DL_SAFETY };
                        break;
                }

                using (SmtpClient client = new SmtpClient(SMTP_SERVER, SMTP_PORT))
                {
                    client.Credentials = new System.Net.NetworkCredential(SMTP_USER, SMTP_PASS);
                    client.EnableSsl = true;

                    foreach (var recipient in recipients)
                    {
                        MailMessage msg = new MailMessage();
                        msg.From = new MailAddress(SMTP_USER, "PowerPlant Safety");
                        msg.To.Add(recipient);
                        msg.Subject = "[SAFETY ALERT] " + subject;
                        msg.Body = body;
                        msg.IsBodyHtml = true;
                        
                        client.Send(msg);
                    }
                }
                return true;
            }
            catch (Exception ex)
            {
                // Old: swallowing exceptions silently
                System.Diagnostics.Debug.WriteLine("Email send failed: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// DEAD CODE: Was for maintenance reminder emails
        /// </summary>
        public static void SendMaintenanceReminder(int orderId, string description, DateTime dueDate, string assignedTo)
        {
            string body = string.Format(
                "<h3>Maintenance Reminder</h3>" +
                "<p>Work Order #{0} is due on {1}.</p>" +
                "<p><strong>Description:</strong> {2}</p>" +
                "<p><strong>Assigned To:</strong> {3}</p>" +
                "<p>Please complete or update the status in the system.</p>" +
                "<hr/><small>This is an automated message from PowerPlantOps. Do not reply.</small>",
                orderId, dueDate.ToString("dd-MMM-yyyy"), description, assignedTo);

            SendIncidentAlert("Maintenance Due: WO#" + orderId, body, "LOW");
        }

        /// <summary>
        /// DEAD CODE: SMS notification attempt (never worked - Twilio integration abandoned)
        /// </summary>
        public static void SendSmsAlert(string phoneNumber, string message)
        {
            // This was supposed to use Twilio but the budget was never approved
            // Leaving it here in case we revisit SMS notifications later
            // 
            // var client = new TwilioRestClient("AC_FAKE_SID", "FAKE_AUTH_TOKEN");
            // client.SendMessage("+1XXXXXXXXXX", phoneNumber, message);
            
            throw new NotImplementedException("SMS notifications were never implemented (no Twilio budget).");
        }
    }
}

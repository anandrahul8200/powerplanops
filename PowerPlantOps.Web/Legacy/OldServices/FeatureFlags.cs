using System;
using System.Collections.Generic;
using System.Configuration;

namespace PowerPlantOps.Web.Legacy.OldServices
{
    /// <summary>
    /// DEAD CODE: Old feature flag system from 2017.
    /// Was supposed to be a temporary solution for toggling features.
    /// Never cleaned up - all flags are either always-on or for features
    /// that no longer exist.
    /// 
    /// We now just deploy features when they're ready (no flags).
    /// But several places in the code still check these flags...
    /// (most of the code paths are unreachable regardless)
    /// </summary>
    public static class FeatureFlags
    {
        // These are read from Web.config AppSettings
        // But most of the keys don't exist in Web.config anymore
        // so they always return the default value
        
        /// <summary>Always returns true - the "new" dashboard has been the only one since 2018</summary>
        public static bool UseNewDashboard => GetFlag("Feature.NewDashboard", true);
        
        /// <summary>Always returns false - SMS was never implemented</summary>
        public static bool EnableSmsNotifications => GetFlag("Feature.SmsNotifications", false);
        
        /// <summary>Always returns true - we removed the old reporting engine</summary>
        public static bool UseNewReportingEngine => GetFlag("Feature.NewReporting", true);
        
        /// <summary>Always returns false - Predictive maintenance AI project was cancelled</summary>
        public static bool EnablePredictiveMaintenance => GetFlag("Feature.PredictiveAI", false);
        
        /// <summary>Always returns true - mobile was enabled 3 years ago</summary>
        public static bool EnableMobileApi => GetFlag("Feature.MobileApi", true);
        
        /// <summary>Always returns false - real-time was too expensive</summary>
        public static bool EnableRealTimeAlerts => GetFlag("Feature.RealTimeAlerts", false);
        
        /// <summary>Always returns false - SAP integration cancelled</summary>
        public static bool EnableSapIntegration => GetFlag("Feature.SapIntegration", false);
        
        /// <summary>Always returns true - we don't even have the old batch system anymore</summary>
        public static bool UseAsyncProcessing => GetFlag("Feature.AsyncProcessing", true);
        
        /// <summary>Always returns false - blockchain experiment from 2019 (yes really)</summary>
        public static bool EnableBlockchainAudit => GetFlag("Feature.BlockchainAudit", false);
        
        /// <summary>Always returns true since 2017</summary>
        public static bool EnableEmailNotifications => GetFlag("Feature.EmailNotifications", true);
        
        private static bool GetFlag(string key, bool defaultValue)
        {
            var value = ConfigurationManager.AppSettings[key];
            if (string.IsNullOrEmpty(value)) return defaultValue;
            bool result;
            return bool.TryParse(value, out result) ? result : defaultValue;
        }

        /// <summary>
        /// DEAD: Was supposed to allow runtime flag changes via admin panel
        /// Admin panel for feature flags was never built
        /// </summary>
        private static Dictionary<string, bool> _runtimeOverrides = new Dictionary<string, bool>();
        
        public static void SetRuntimeFlag(string key, bool value)
        {
            _runtimeOverrides[key] = value;
        }
    }
}

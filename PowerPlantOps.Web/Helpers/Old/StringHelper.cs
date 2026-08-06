using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace PowerPlantOps.Web.Helpers.Old
{
    /// <summary>
    /// DEAD CODE: Old string helper class.
    /// These methods are duplicated in Extensions/StringExtensions.cs
    /// Both files exist and neither developer team wants to delete this one
    /// "because it might break something"
    /// 
    /// Spoiler: It won't break anything. Nothing references this class.
    /// Last git blame shows it hasn't been modified since 2016.
    /// </summary>
    [Obsolete("Use StringExtensions instead")]
    public static class StringHelper
    {
        // Exact duplicate of StringExtensions.Truncate
        public static string TruncateString(string value, int maxLength)
        {
            if (string.IsNullOrEmpty(value)) return value;
            return value.Length <= maxLength ? value : value.Substring(0, maxLength) + "...";
        }

        // Exact duplicate of StringExtensions.ToTitleCase
        public static string ToProperCase(string text)
        {
            if (string.IsNullOrEmpty(text)) return text;
            return System.Globalization.CultureInfo.CurrentCulture.TextInfo.ToTitleCase(text.ToLower());
        }

        // Old method - nobody uses this format anymore
        public static string FormatPhoneNumber(string phone)
        {
            if (string.IsNullOrEmpty(phone)) return phone;
            string digits = Regex.Replace(phone, @"[^\d]", "");
            if (digits.Length == 10)
                return string.Format("({0}) {1}-{2}", digits.Substring(0, 3), digits.Substring(3, 3), digits.Substring(6));
            return phone;
        }

        // Dead: was used for the old search feature
        public static List<string> TokenizeSearchQuery(string query)
        {
            if (string.IsNullOrWhiteSpace(query)) return new List<string>();
            return query.Split(new[] { ' ', ',', ';' }, StringSplitOptions.RemoveEmptyEntries)
                       .Select(t => t.Trim().ToLower())
                       .Where(t => t.Length > 2)
                       .Distinct()
                       .ToList();
        }

        // Dead: was for generating URL slugs - never used in an MVC app with proper routing
        public static string GenerateSlug(string text)
        {
            text = text.ToLower();
            text = Regex.Replace(text, @"[^a-z0-9\s-]", "");
            text = Regex.Replace(text, @"\s+", "-");
            text = Regex.Replace(text, @"-+", "-");
            return text.Trim('-');
        }

        // Dead: old password validation - we use Data Annotations now
        public static bool IsValidPassword(string password)
        {
            if (string.IsNullOrEmpty(password) || password.Length < 8) return false;
            bool hasUpper = password.Any(c => char.IsUpper(c));
            bool hasLower = password.Any(c => char.IsLower(c));
            bool hasDigit = password.Any(c => char.IsDigit(c));
            return hasUpper && hasLower && hasDigit;
        }
    }
}

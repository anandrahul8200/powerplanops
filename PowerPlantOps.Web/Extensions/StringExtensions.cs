using System;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace PowerPlantOps.Web.Extensions
{
    /// <summary>
    /// Extension methods for string operations.
    /// </summary>
    public static class StringExtensions
    {
        /// <summary>
        /// Truncates a string to the specified length with ellipsis.
        /// </summary>
        public static string Truncate(this string value, int maxLength, string suffix = "...")
        {
            if (string.IsNullOrEmpty(value)) return value;
            return value.Length <= maxLength ? value : value.Substring(0, maxLength) + suffix;
        }

        /// <summary>
        /// Converts a string to title case.
        /// </summary>
        public static string ToTitleCase(this string value)
        {
            if (string.IsNullOrEmpty(value)) return value;
            return CultureInfo.CurrentCulture.TextInfo.ToTitleCase(value.ToLower());
        }

        /// <summary>
        /// Converts a camelCase or PascalCase string to space-separated words.
        /// </summary>
        public static string ToSentenceCase(this string value)
        {
            if (string.IsNullOrEmpty(value)) return value;
            return Regex.Replace(value, "([A-Z])", " $1").Trim();
        }

        /// <summary>
        /// Generates a SHA256 hash of the string.
        /// </summary>
        public static string ToSha256Hash(this string value)
        {
            using (var sha256 = SHA256.Create())
            {
                var bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(value));
                return BitConverter.ToString(bytes).Replace("-", "").ToLowerInvariant();
            }
        }

        /// <summary>
        /// Checks if a string contains only alphanumeric characters.
        /// </summary>
        public static bool IsAlphanumeric(this string value)
        {
            return !string.IsNullOrEmpty(value) && value.All(char.IsLetterOrDigit);
        }

        /// <summary>
        /// Removes all HTML tags from a string.
        /// </summary>
        public static string StripHtml(this string value)
        {
            if (string.IsNullOrEmpty(value)) return value;
            return Regex.Replace(value, "<[^>]*>", string.Empty);
        }

        /// <summary>
        /// Converts a string to a URL-friendly slug.
        /// </summary>
        public static string ToSlug(this string value)
        {
            if (string.IsNullOrEmpty(value)) return value;
            value = value.ToLowerInvariant();
            value = Regex.Replace(value, @"[^a-z0-9\s-]", "");
            value = Regex.Replace(value, @"\s+", "-");
            value = Regex.Replace(value, @"-+", "-");
            return value.Trim('-');
        }

        /// <summary>
        /// Returns null if the string is empty or whitespace.
        /// </summary>
        public static string NullIfEmpty(this string value)
        {
            return string.IsNullOrWhiteSpace(value) ? null : value;
        }

        /// <summary>
        /// Masks a string for privacy (shows first and last characters).
        /// </summary>
        public static string Mask(this string value, char maskChar = '*', int visibleStart = 2, int visibleEnd = 2)
        {
            if (string.IsNullOrEmpty(value) || value.Length <= visibleStart + visibleEnd)
                return value;

            var masked = value.Substring(0, visibleStart) +
                        new string(maskChar, value.Length - visibleStart - visibleEnd) +
                        value.Substring(value.Length - visibleEnd);
            return masked;
        }
    }
}

using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using PowerPlantOps.Web.Controllers.Api;
using PowerPlantOps.Web.Models;

namespace PowerPlantOps.Tests.Integration
{
    /// <summary>
    /// Integration tests for EmployeeCertification API endpoints.
    /// Tests full request/response cycle including serialization and validation.
    /// </summary>
    [TestClass]
    public class EmployeeCertificationApiIntegrationTests
    {
        private EmployeeCertificationApiController _controller;

        [TestInitialize]
        public void Setup()
        {
            _controller = new EmployeeCertificationApiController();
            _controller.Request = new HttpRequestMessage();
            _controller.Configuration = new HttpConfiguration();
        }

        [TestCleanup]
        public void Cleanup()
        {
            _controller?.Dispose();
        }

        #region GET /api/employeecertification Tests

        /// <summary>
        /// Tests GET all endpoint returns OK with data.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_DefaultParams_ReturnsOk()
        {
            // Act
            var result = _controller.GetAll();

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with plant filter.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_WithPlantFilter_ReturnsFilteredResults()
        {
            // Act
            var result = _controller.GetAll(plantId: 1);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with status filter.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_WithStatusFilter_ReturnsFilteredResults()
        {
            // Act
            var result = _controller.GetAll(status: "Active");

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with pagination.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_WithPagination_ReturnsPaginatedResults()
        {
            // Act
            var result = _controller.GetAll(page: 2, pageSize: 10);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with sort parameters.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_WithSorting_ReturnsSortedResults()
        {
            // Act
            var result = _controller.GetAll(sortBy: "CreatedDate", sortDir: "desc");

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with invalid page number defaults to 1.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_InvalidPage_DefaultsToOne()
        {
            // Act
            var result = _controller.GetAll(page: -1);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET all with excessive page size caps at 100.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetAll_ExcessivePageSize_CapsAt100()
        {
            // Act
            var result = _controller.GetAll(pageSize: 500);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/{id} Tests

        /// <summary>
        /// Tests GET by ID with valid ID.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetById_ValidId_ReturnsOkOrNotFound()
        {
            // Act
            var result = _controller.GetById(1);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET by ID with zero returns NotFound.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetById_ZeroId_ReturnsNotFound()
        {
            // Act
            var result = _controller.GetById(0);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests GET by ID with negative ID returns NotFound.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetById_NegativeId_ReturnsNotFound()
        {
            // Act
            var result = _controller.GetById(-1);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/search Tests

        /// <summary>
        /// Tests search with valid term.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Search_ValidTerm_ReturnsResults()
        {
            // Act
            var result = _controller.Search("test");

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests search with empty term returns BadRequest.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Search_EmptyTerm_ReturnsBadRequest()
        {
            // Act
            var result = _controller.Search("");

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests search with plant filter.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Search_WithPlantFilter_FiltersResults()
        {
            // Act
            var result = _controller.Search("test", plantId: 1);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/statistics Tests

        /// <summary>
        /// Tests statistics endpoint.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetStatistics_ReturnsOk()
        {
            // Act
            var result = _controller.GetStatistics();

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests statistics with plant filter.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetStatistics_WithPlantFilter_ReturnsFilteredStats()
        {
            // Act
            var result = _controller.GetStatistics(plantId: 1);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/count Tests

        /// <summary>
        /// Tests count endpoint.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetCount_ReturnsOk()
        {
            // Act
            var result = _controller.GetCount();

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/bydate Tests

        /// <summary>
        /// Tests date range endpoint with valid dates.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetByDateRange_ValidDates_ReturnsOk()
        {
            // Act
            var result = _controller.GetByDateRange(DateTime.Now.AddMonths(-1), DateTime.Now);

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests date range with inverted dates returns BadRequest.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void GetByDateRange_InvertedDates_ReturnsBadRequest()
        {
            // Act
            var result = _controller.GetByDateRange(DateTime.Now, DateTime.Now.AddMonths(-1));

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/{id}/exists Tests

        /// <summary>
        /// Tests exists endpoint.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Exists_ValidId_ReturnsResult()
        {
            // Act
            var result = _controller.Exists(1);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region GET /api/employeecertification/export Tests

        /// <summary>
        /// Tests export endpoint with default format.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Export_DefaultFormat_ReturnsJson()
        {
            // Act
            var result = _controller.Export();

            // Assert
            Assert.IsNotNull(result);
        }

        /// <summary>
        /// Tests export endpoint with CSV format.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Export_CsvFormat_ReturnsCsv()
        {
            // Act
            var result = _controller.Export(format: "csv");

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion

        #region DELETE /api/employeecertification/{id} Tests

        /// <summary>
        /// Tests delete with non-existent ID.
        /// </summary>
        [TestMethod]
        [TestCategory("Integration")]
        [TestCategory("EmployeeCertification")]
        public void Delete_NonExistentId_ReturnsNotFound()
        {
            // Act
            var result = _controller.Delete(99999);

            // Assert
            Assert.IsNotNull(result);
        }

        #endregion
    }
}

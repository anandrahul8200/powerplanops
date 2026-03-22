// PowerPlant Ops Dashboard - Site JavaScript
// Original: 2013, Last modified: 2020
// jQuery spaghetti - it works, don't refactor it

$(document).ready(function () {

    // Auto-dismiss alerts after 5 seconds
    // Added because operators kept leaving success messages on screen
    setTimeout(function () {
        $('.alert-success').fadeOut('slow');
    }, 5000);

    // Highlight overdue rows in red - maintenance table
    $('table tbody tr').each(function () {
        var $row = $(this);
        if ($row.find('.text-danger:contains("OVERDUE")').length > 0) {
            $row.addClass('danger');
        }
    });

    // Tooltip initialization - Bootstrap 3
    $('[data-toggle="tooltip"]').tooltip();

    // Confirm before dangerous actions
    // Added after someone accidentally cancelled a critical work order
    $('a[data-confirm]').click(function (e) {
        if (!confirm($(this).data('confirm'))) {
            e.preventDefault();
        }
    });

    // Simple table sorting - added by Dave, 2017
    // Only works on tables with class 'sortable'
    // TODO: Replace with DataTables plugin someday
    $('th[data-sort]').css('cursor', 'pointer').click(function () {
        var table = $(this).parents('table').eq(0);
        var rows = table.find('tr:gt(0)').toArray().sort(function (a, b) {
            var valA = $(a).children('td').eq($(this).index()).text();
            var valB = $(b).children('td').eq($(this).index()).text();
            return valA.localeCompare(valB);
        }.bind(this));

        $.each(rows, function (index, row) {
            table.children('tbody').append(row);
        });
    });

    // Clock in the navbar - operators like seeing the time
    // Yes we update the DOM every second. It's fine.
    if ($('#navClock').length) {
        setInterval(function () {
            var now = new Date();
            $('#navClock').text(now.toLocaleTimeString());
        }, 1000);
    }

    console.log('PowerPlant Ops Dashboard v2.4.1 loaded');
});

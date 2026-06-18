using ComputerClubManagement.Data;
using Microsoft.Data.SqlClient;

namespace ComputerClubManagement.Services;

/// <summary>
/// Analytics and reporting queries.
/// </summary>
public class ReportService
{
    private readonly DatabaseHelper _db;

    public ReportService(DatabaseHelper db) => _db = db;

    public void ShowDailyRevenue(DateTime? fromDate = null, DateTime? toDate = null)
    {
        Console.WriteLine("\n=== Daily Revenue Report ===");
        var sql = """
            select revenue_date, payment_count, total_revenue, average_payment
            from dbo.vw_daily_revenue
            where (@from is null or revenue_date >= @from)
              and (@to is null or revenue_date <= @to)
            order by revenue_date desc
            """;

        var rows = _db.ExecuteReader(sql,
            DatabaseHelper.Param("@from", fromDate?.Date),
            DatabaseHelper.Param("@to", toDate?.Date));

        PrintTable(rows, "No revenue data found.");
    }

    public void ShowMemberSessionsSummary(string? nameFilter = null)
    {
        Console.WriteLine("\n=== Member Sessions Summary ===");
        var sql = """
            select member_id, member_name, membership_type, total_sessions, total_spent, last_session_date
            from dbo.vw_member_sessions_summary
            where (@filter is null or member_name like @filter)
            order by total_spent desc
            """;

        var rows = _db.ExecuteReader(sql,
            DatabaseHelper.Param("@filter", string.IsNullOrWhiteSpace(nameFilter) ? null : $"%{nameFilter}%"));

        PrintTable(rows, "No member session data found.");
    }

    public void ShowZoneOccupancy()
    {
        Console.WriteLine("\n=== Zone Occupancy Report ===");
        const string sql = """
            select zone_id, zone_name, capacity, computers_in_use, computers_available, computers_maintenance
            from dbo.vw_zone_occupancy
            order by zone_name
            """;

        var rows = _db.ExecuteReader(sql);
        PrintTable(rows, "No zone data found.");
    }

    public void ShowMaintenanceDue()
    {
        Console.WriteLine("\n=== Maintenance Due Report ===");
        const string sql = """
            select computer_id, computer_name, zone_name, last_maintenance_date, warranty_expiry, days_since_maintenance
            from dbo.vw_maintenance_due
            order by days_since_maintenance desc
            """;

        var rows = _db.ExecuteReader(sql);
        PrintTable(rows, "All computers are up to date.");
    }

    public void ShowTopGamesByPlayTime(int top = 10)
    {
        Console.WriteLine($"\n=== Top {top} Games By Play Time ===");
        var sql = """
            select top (@top)
                g.title,
                g.genre,
                count(sg.session_game_id) as session_count,
                sum(sg.play_duration_minutes) as total_minutes
            from dbo.session_games sg
            inner join dbo.games g on sg.game_id = g.game_id
            where sg.isdeleted = 0
            group by g.title, g.genre
            order by total_minutes desc
            """;

        var rows = _db.ExecuteReader(sql, DatabaseHelper.Param("@top", top));
        PrintTable(rows, "No game statistics available.");
    }

    private static void PrintTable(List<Dictionary<string, object?>> rows, string emptyMessage)
    {
        if (rows.Count == 0)
        {
            Console.WriteLine(emptyMessage);
            return;
        }

        var columns = rows[0].Keys.ToList();
        var widths = columns.ToDictionary(c => c, c => Math.Max(c.Length, rows.Max(r => (r[c]?.ToString() ?? "").Length)));

        Console.WriteLine(string.Join(" | ", columns.Select(c => c.PadRight(widths[c]))));
        Console.WriteLine(new string('-', widths.Values.Sum() + (columns.Count - 1) * 3));

        foreach (var row in rows)
        {
            Console.WriteLine(string.Join(" | ", columns.Select(c => (row[c]?.ToString() ?? "NULL").PadRight(widths[c]))));
        }

        Console.WriteLine($"\nTotal rows: {rows.Count}");
    }
}

using ComputerClubManagement.Data;
using ComputerClubManagement.Services;

namespace ComputerClubManagement.UI;

/// <summary>
/// Hierarchical console menu for the computer club management system.
/// </summary>
public class MenuRunner
{
    private readonly DatabaseHelper _db;
    private readonly EntityCrudService _crud;
    private readonly ReportService _reports;
    private readonly IReadOnlyList<EntityDefinition> _entities;

    public MenuRunner(DatabaseHelper db)
    {
        _db = db;
        _crud = new EntityCrudService(db);
        _reports = new ReportService(db);
        _entities = EntityCrudService.GetAllDefinitions();
    }

    public void Run()
    {
        Console.OutputEncoding = System.Text.Encoding.UTF8;

        while (true)
        {
            Console.Clear();
            Console.WriteLine("╔══════════════════════════════════════════════════╗");
            Console.WriteLine("║     CYBER ARENA - Computer Club Management       ║");
            Console.WriteLine("╚══════════════════════════════════════════════════╝");
            Console.WriteLine();
            Console.WriteLine("  1. Data Management (CRUD)");
            Console.WriteLine("  2. Session Operations (Stored Procedures)");
            Console.WriteLine("  3. Reports & Analytics");
            Console.WriteLine("  4. Search & Filter");
            Console.WriteLine("  5. Test Database Connection");
            Console.WriteLine("  0. Exit");
            Console.Write("\nSelect option: ");

            var choice = Console.ReadLine();
            switch (choice)
            {
                case "1": ShowEntityMenu(); break;
                case "2": ShowSessionOperationsMenu(); break;
                case "3": ShowReportsMenu(); break;
                case "4": ShowSearchMenu(); break;
                case "5": TestConnection(); break;
                case "0": return;
                default: Pause("Invalid option."); break;
            }
        }
    }

    private void ShowEntityMenu()
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine("=== Data Management ===\n");
            for (var i = 0; i < _entities.Count; i++)
            {
                Console.WriteLine($"  {i + 1,2}. {_entities[i].DisplayName}");
            }
            Console.WriteLine("\n  0. Back");
            Console.Write("\nSelect entity: ");

            if (!int.TryParse(Console.ReadLine(), out var index) || index == 0)
            {
                return;
            }

            if (index < 1 || index > _entities.Count)
            {
                Pause("Invalid selection.");
                continue;
            }

            ShowCrudMenu(_entities[index - 1]);
        }
    }

    private void ShowCrudMenu(EntityDefinition entity)
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine($"=== {entity.DisplayName} ===\n");
            Console.WriteLine("  1. List all records");
            Console.WriteLine("  2. View by ID");
            Console.WriteLine("  3. Create new record");
            Console.WriteLine("  4. Update record");
            Console.WriteLine("  5. Soft delete record");
            if (!string.IsNullOrWhiteSpace(entity.FilterHint))
            {
                Console.WriteLine("  6. Search / filter");
            }
            Console.WriteLine("\n  0. Back");
            Console.Write("\nSelect action: ");

            var choice = Console.ReadLine();
            try
            {
                switch (choice)
                {
                    case "1":
                        PrintRows(_crud.GetAll(entity));
                        Pause();
                        break;
                    case "2":
                        ViewById(entity);
                        break;
                    case "3":
                        CreateRecord(entity);
                        break;
                    case "4":
                        UpdateRecord(entity);
                        break;
                    case "5":
                        DeleteRecord(entity);
                        break;
                    case "6" when !string.IsNullOrWhiteSpace(entity.FilterHint):
                        SearchRecords(entity);
                        break;
                    case "0":
                        return;
                    default:
                        Pause("Invalid option.");
                        break;
                }
            }
            catch (Exception ex)
            {
                Pause($"Error: {ex.Message}");
            }
        }
    }

    private void ViewById(EntityDefinition entity)
    {
        Console.Write($"Enter {entity.PrimaryKey}: ");
        if (!int.TryParse(Console.ReadLine(), out var id))
        {
            Pause("Invalid ID.");
            return;
        }

        var row = _crud.GetById(entity, id);
        if (row == null)
        {
            Pause("Record not found.");
            return;
        }

        PrintSingleRow(row);
        Pause();
    }

    private void CreateRecord(EntityDefinition entity)
    {
        Console.WriteLine("\nEnter field values (leave empty for NULL):\n");
        var values = ReadFieldValues(entity, forCreate: true);
        var newId = _crud.Create(entity, values);
        Pause($"Record created with ID: {newId}");
    }

    private void UpdateRecord(EntityDefinition entity)
    {
        Console.Write($"Enter {entity.PrimaryKey} to update: ");
        if (!int.TryParse(Console.ReadLine(), out var id))
        {
            Pause("Invalid ID.");
            return;
        }

        var existing = _crud.GetById(entity, id);
        if (existing == null)
        {
            Pause("Record not found.");
            return;
        }

        Console.WriteLine("\nCurrent values:");
        PrintSingleRow(existing);
        Console.WriteLine("\nEnter new values (empty = keep current):\n");

        var values = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (var field in entity.Fields.Where(f => !f.IsReadOnlyOnUpdate && f.ColumnName != entity.PrimaryKey))
        {
            var current = existing.TryGetValue(field.ColumnName, out var val) ? val?.ToString() ?? "" : "";
            Console.Write($"{field.Label} [{current}]: ");
            var input = Console.ReadLine();
            if (!string.IsNullOrWhiteSpace(input))
            {
                values[field.ColumnName] = input;
            }
            else if (existing.ContainsKey(field.ColumnName))
            {
                values[field.ColumnName] = current;
            }
        }

        _crud.Update(entity, id, values);
        Pause("Record updated successfully.");
    }

    private void DeleteRecord(EntityDefinition entity)
    {
        Console.Write($"Enter {entity.PrimaryKey} to soft-delete: ");
        if (!int.TryParse(Console.ReadLine(), out var id))
        {
            Pause("Invalid ID.");
            return;
        }

        Console.Write("Confirm soft delete? (y/n): ");
        if (Console.ReadLine()?.Trim().ToLowerInvariant() != "y")
        {
            return;
        }

        _crud.SoftDelete(entity, id);
        Pause("Record soft-deleted successfully.");
    }

    private void SearchRecords(EntityDefinition entity)
    {
        Console.Write("Enter search text: ");
        var filter = Console.ReadLine();
        PrintRows(_crud.GetAll(entity, filter));
        Pause();
    }

    private void ShowSessionOperationsMenu()
    {
        Console.Clear();
        Console.WriteLine("=== Session Operations ===\n");
        Console.WriteLine("  1. Start session (sp_start_session)");
        Console.WriteLine("  2. End session (sp_end_session)");
        Console.WriteLine("  3. Create reservation (sp_create_reservation)");
        Console.WriteLine("  0. Back");
        Console.Write("\nSelect option: ");

        try
        {
            switch (Console.ReadLine())
            {
                case "1":
                    Console.Write("Member ID: ");
                    int.TryParse(Console.ReadLine(), out var memberId);
                    Console.Write("Computer ID: ");
                    int.TryParse(Console.ReadLine(), out var computerId);
                    Console.Write("Operator User ID: ");
                    int.TryParse(Console.ReadLine(), out var userId);
                    Console.Write("Hourly rate: ");
                    decimal.TryParse(Console.ReadLine(), out var rate);
                    Console.Write("Discount % (optional): ");
                    decimal.TryParse(Console.ReadLine(), out var discount);
                    Console.Write("Promo code (optional): ");
                    var promo = Console.ReadLine();
                    Console.Write("Notes (optional): ");
                    var notes = Console.ReadLine();
                    var sessionId = _crud.StartSession(memberId, computerId, userId, rate, discount, promo, notes);
                    Pause($"Session started. ID: {sessionId}");
                    break;
                case "2":
                    Console.Write("Session ID: ");
                    int.TryParse(Console.ReadLine(), out var endSessionId);
                    Console.Write("Payment method (cash/card/mobile): ");
                    var method = Console.ReadLine() ?? "cash";
                    var total = _crud.EndSession(endSessionId, method);
                    Pause($"Session ended. Total charged: {total:C}");
                    break;
                case "3":
                    Console.Write("Member ID: ");
                    int.TryParse(Console.ReadLine(), out var resMemberId);
                    Console.Write("Zone ID: ");
                    int.TryParse(Console.ReadLine(), out var zoneId);
                    Console.Write("Computer ID (optional, 0 to skip): ");
                    int.TryParse(Console.ReadLine(), out var resComputerId);
                    Console.Write("Date (yyyy-MM-dd): ");
                    DateTime.TryParse(Console.ReadLine(), out var resDate);
                    Console.Write("Start time (HH:mm): ");
                    TimeSpan.TryParse(Console.ReadLine(), out var startTime);
                    Console.Write("End time (HH:mm): ");
                    TimeSpan.TryParse(Console.ReadLine(), out var endTime);
                    Console.Write("Notes (optional): ");
                    var resNotes = Console.ReadLine();
                    int? computerOptional = resComputerId > 0 ? resComputerId : null;
                    var reservationId = _crud.CreateReservation(resMemberId, zoneId, computerOptional, resDate, startTime, endTime, resNotes);
                    Pause($"Reservation created. ID: {reservationId}");
                    break;
            }
        }
        catch (Exception ex)
        {
            Pause($"Error: {ex.Message}");
        }
    }

    private void ShowReportsMenu()
    {
        Console.Clear();
        Console.WriteLine("=== Reports & Analytics ===\n");
        Console.WriteLine("  1. Daily revenue");
        Console.WriteLine("  2. Member sessions summary");
        Console.WriteLine("  3. Zone occupancy");
        Console.WriteLine("  4. Maintenance due");
        Console.WriteLine("  5. Top games by play time");
        Console.WriteLine("  0. Back");
        Console.Write("\nSelect report: ");

        try
        {
            switch (Console.ReadLine())
            {
                case "1":
                    Console.Write("From date (yyyy-MM-dd, empty=all): ");
                    var fromInput = Console.ReadLine();
                    Console.Write("To date (yyyy-MM-dd, empty=all): ");
                    var toInput = Console.ReadLine();
                    DateTime? from = DateTime.TryParse(fromInput, out var f) ? f : null;
                    DateTime? to = DateTime.TryParse(toInput, out var t) ? t : null;
                    _reports.ShowDailyRevenue(from, to);
                    break;
                case "2":
                    Console.Write("Filter by member name (optional): ");
                    _reports.ShowMemberSessionsSummary(Console.ReadLine());
                    break;
                case "3":
                    _reports.ShowZoneOccupancy();
                    break;
                case "4":
                    _reports.ShowMaintenanceDue();
                    break;
                case "5":
                    Console.Write("Top N (default 10): ");
                    int.TryParse(Console.ReadLine(), out var top);
                    if (top <= 0) top = 10;
                    _reports.ShowTopGamesByPlayTime(top);
                    break;
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error: {ex.Message}");
        }

        Pause();
    }

    private void ShowSearchMenu()
    {
        Console.Clear();
        Console.WriteLine("=== Global Search ===\n");
        Console.WriteLine("Search across key entities by keyword.\n");

        Console.Write("Enter search keyword: ");
        var keyword = Console.ReadLine();
        if (string.IsNullOrWhiteSpace(keyword))
        {
            Pause("Search cancelled.");
            return;
        }

        var searchable = _entities.Where(e => !string.IsNullOrWhiteSpace(e.FilterHint)).ToList();
        foreach (var entity in searchable)
        {
            Console.WriteLine($"\n--- {entity.DisplayName} ---");
            PrintRows(_crud.GetAll(entity, keyword, top: 20));
        }

        Pause();
    }

    private void TestConnection()
    {
        var ok = _db.TestConnection();
        Pause(ok ? "Connection successful." : "Connection failed. Check appsettings.json.");
    }

    private static Dictionary<string, string> ReadFieldValues(EntityDefinition entity, bool forCreate)
    {
        var values = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (var field in entity.Fields)
        {
            if (field.ColumnName == entity.PrimaryKey)
            {
                continue;
            }
            if (forCreate && field.IsReadOnlyOnCreate)
            {
                continue;
            }

            Console.Write($"{field.Label}{(field.IsRequired ? " *" : "")}: ");
            var input = Console.ReadLine() ?? "";
            if (!string.IsNullOrWhiteSpace(input))
            {
                values[field.ColumnName] = input;
            }
            else if (field.IsRequired)
            {
                throw new InvalidOperationException($"Field '{field.Label}' is required.");
            }
        }
        return values;
    }

    private static void PrintRows(List<Dictionary<string, object?>> rows)
    {
        if (rows.Count == 0)
        {
            Console.WriteLine("No records found.");
            return;
        }

        var columns = rows[0].Keys.Take(8).ToList();
        Console.WriteLine(string.Join(" | ", columns));
        Console.WriteLine(new string('-', 80));
        foreach (var row in rows)
        {
            Console.WriteLine(string.Join(" | ", columns.Select(c => Truncate(row.TryGetValue(c, out var v) ? v?.ToString() : null, 20))));
        }
        Console.WriteLine($"\nShowing {rows.Count} record(s).");
    }

    private static void PrintSingleRow(Dictionary<string, object?> row)
    {
        foreach (var kvp in row)
        {
            Console.WriteLine($"{kvp.Key,-25}: {kvp.Value ?? "NULL"}");
        }
    }

    private static string Truncate(string? value, int max)
    {
        if (string.IsNullOrEmpty(value)) return "";
        return value.Length <= max ? value : value[..(max - 3)] + "...";
    }

    private static void Pause(string? message = null)
    {
        if (!string.IsNullOrWhiteSpace(message))
        {
            Console.WriteLine(message);
        }
        Console.WriteLine("\nPress any key to continue...");
        Console.ReadKey(true);
    }
}

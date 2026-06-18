using ComputerClubManagement.Data;
using ComputerClubManagement.UI;
using Microsoft.Extensions.Configuration;

Console.Title = "Cyber Arena - Computer Club Management";

var configuration = new ConfigurationBuilder()
    .SetBasePath(AppContext.BaseDirectory)
    .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
    .Build();

var connectionString = configuration.GetConnectionString("DefaultConnection");

if (string.IsNullOrWhiteSpace(connectionString))
{
    Console.ForegroundColor = ConsoleColor.Red;
    Console.WriteLine("Connection string 'DefaultConnection' is missing in appsettings.json.");
    Console.ResetColor();
    return 1;
}

Console.WriteLine("Cyber Arena Computer Club Management System");
Console.WriteLine("Loading configuration...\n");

var db = new DatabaseHelper(connectionString);

if (!db.TestConnection())
{
    Console.ForegroundColor = ConsoleColor.Yellow;
    Console.WriteLine("Warning: Cannot connect to SQL Server.");
    Console.WriteLine($"Connection: {MaskConnectionString(connectionString)}");
    Console.WriteLine("\nEnsure SQL Server is running and database script has been executed.");
    Console.WriteLine("Continue anyway? (y/n)");
    Console.ResetColor();
    if (Console.ReadLine()?.Trim().ToLowerInvariant() != "y")
    {
        return 1;
    }
}

var menu = new MenuRunner(db);
menu.Run();
return 0;

static string MaskConnectionString(string cs)
{
    var parts = cs.Split(';', StringSplitOptions.RemoveEmptyEntries);
    return string.Join(";", parts.Where(p => !p.TrimStart().StartsWith("Password", StringComparison.OrdinalIgnoreCase)));
}

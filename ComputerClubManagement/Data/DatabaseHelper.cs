using Microsoft.Data.SqlClient;
using System.Data;

namespace ComputerClubManagement.Data;

/// <summary>
/// ADO.NET helper for SQL Server operations.
/// </summary>
public class DatabaseHelper
{
    private readonly string _connectionString;

    public DatabaseHelper(string connectionString)
    {
        _connectionString = connectionString ?? throw new ArgumentNullException(nameof(connectionString));
    }

    public SqlConnection CreateConnection() => new(_connectionString);

    public int ExecuteNonQuery(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = CreateCommand(connection, sql, parameters);
        connection.Open();
        return command.ExecuteNonQuery();
    }

    public object? ExecuteScalar(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = CreateCommand(connection, sql, parameters);
        connection.Open();
        return command.ExecuteScalar();
    }

    public List<Dictionary<string, object?>> ExecuteReader(string sql, params SqlParameter[] parameters)
    {
        var rows = new List<Dictionary<string, object?>>();
        using var connection = CreateConnection();
        using var command = CreateCommand(connection, sql, parameters);
        connection.Open();
        using var reader = command.ExecuteReader();
        while (reader.Read())
        {
            var row = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);
            for (var i = 0; i < reader.FieldCount; i++)
            {
                row[reader.GetName(i)] = reader.IsDBNull(i) ? null : reader.GetValue(i);
            }
            rows.Add(row);
        }
        return rows;
    }

    public DataTable ExecuteDataTable(string sql, params SqlParameter[] parameters)
    {
        using var connection = CreateConnection();
        using var command = CreateCommand(connection, sql, parameters);
        using var adapter = new SqlDataAdapter(command);
        var table = new DataTable();
        adapter.Fill(table);
        return table;
    }

    public Dictionary<string, object?> ExecuteStoredProcedureSingle(
        string procedureName,
        List<SqlParameter> parameters)
    {
        using var connection = CreateConnection();
        using var command = new SqlCommand(procedureName, connection)
        {
            CommandType = CommandType.StoredProcedure
        };
        command.Parameters.AddRange(parameters.ToArray());
        connection.Open();
        using var reader = command.ExecuteReader();
        if (!reader.Read())
        {
            return new Dictionary<string, object?>();
        }

        var row = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);
        for (var i = 0; i < reader.FieldCount; i++)
        {
            row[reader.GetName(i)] = reader.IsDBNull(i) ? null : reader.GetValue(i);
        }
        return row;
    }

    public void ExecuteStoredProcedureNonQuery(string procedureName, List<SqlParameter> parameters)
    {
        using var connection = CreateConnection();
        using var command = new SqlCommand(procedureName, connection)
        {
            CommandType = CommandType.StoredProcedure
        };
        command.Parameters.AddRange(parameters.ToArray());
        connection.Open();
        command.ExecuteNonQuery();
    }

    public bool TestConnection()
    {
        try
        {
            using var connection = CreateConnection();
            connection.Open();
            return true;
        }
        catch
        {
            return false;
        }
    }

    private static SqlCommand CreateCommand(SqlConnection connection, string sql, SqlParameter[] parameters)
    {
        var command = new SqlCommand(sql, connection);
        if (parameters.Length > 0)
        {
            command.Parameters.AddRange(parameters);
        }
        return command;
    }

    public static SqlParameter Param(string name, object? value) =>
        new(name, value ?? DBNull.Value);
}

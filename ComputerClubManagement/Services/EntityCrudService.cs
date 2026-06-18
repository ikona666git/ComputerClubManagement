using ComputerClubManagement.Data;
using Microsoft.Data.SqlClient;

namespace ComputerClubManagement.Services;

/// <summary>
/// Metadata describing a database entity for generic CRUD operations.
/// </summary>
public record EntityDefinition(
    string TableName,
    string PrimaryKey,
    string DisplayName,
    IReadOnlyList<EntityField> Fields,
    string? DefaultOrderBy = null,
    string? FilterHint = null);

public record EntityField(
    string ColumnName,
    string Label,
    bool IsRequired = false,
    bool IsReadOnlyOnCreate = false,
    bool IsReadOnlyOnUpdate = false,
    bool IsForeignKeyDisplay = false);

/// <summary>
/// Generic CRUD service using ADO.NET for all entities.
/// </summary>
public class EntityCrudService
{
    private readonly DatabaseHelper _db;

    public EntityCrudService(DatabaseHelper db) => _db = db;

    public static IReadOnlyList<EntityDefinition> GetAllDefinitions() => new List<EntityDefinition>
    {
        new("roles", "role_id", "Roles", new[]
        {
            new EntityField("role_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("role_name", "Role Name", true),
            new EntityField("role_description", "Description"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "role_id"),

        new("users", "user_id", "Staff Users", new[]
        {
            new EntityField("user_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("username", "Username", true),
            new EntityField("password_hash", "Password Hash", true),
            new EntityField("email", "Email", true),
            new EntityField("full_name", "Full Name", true),
            new EntityField("role_id", "Role ID", true),
            new EntityField("hire_date", "Hire Date (yyyy-MM-dd)"),
            new EntityField("phone", "Phone"),
            new EntityField("last_login_at", "Last Login"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "user_id", "username, email, full_name"),

        new("membership_types", "membership_type_id", "Membership Types", new[]
        {
            new EntityField("membership_type_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("type_name", "Type Name", true),
            new EntityField("discount_percent", "Discount %", true),
            new EntityField("monthly_fee", "Monthly Fee", true),
            new EntityField("description", "Description"),
            new EntityField("max_daily_hours", "Max Daily Hours"),
            new EntityField("priority_booking", "Priority Booking (1/0)"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "membership_type_id"),

        new("members", "member_id", "Members", new[]
        {
            new EntityField("member_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("first_name", "First Name", true),
            new EntityField("last_name", "Last Name", true),
            new EntityField("email", "Email", true),
            new EntityField("phone", "Phone"),
            new EntityField("birth_date", "Birth Date (yyyy-MM-dd)"),
            new EntityField("membership_type_id", "Membership Type ID", true),
            new EntityField("loyalty_points", "Loyalty Points"),
            new EntityField("referral_code", "Referral Code"),
            new EntityField("notes", "Notes"),
            new EntityField("photo_url", "Photo URL"),
            new EntityField("registration_date", "Registration Date"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "member_id", "first_name, last_name, email"),

        new("zones", "zone_id", "Zones", new[]
        {
            new EntityField("zone_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("zone_name", "Zone Name", true),
            new EntityField("floor_number", "Floor", true),
            new EntityField("capacity", "Capacity", true),
            new EntityField("description", "Description"),
            new EntityField("has_vr_support", "VR Support (1/0)"),
            new EntityField("is_smoking_allowed", "Smoking Allowed (1/0)"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "zone_id", "zone_name"),

        new("computers", "computer_id", "Computers", new[]
        {
            new EntityField("computer_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("zone_id", "Zone ID", true),
            new EntityField("computer_name", "Name", true),
            new EntityField("cpu_model", "CPU", true),
            new EntityField("gpu_model", "GPU"),
            new EntityField("ram_gb", "RAM GB", true),
            new EntityField("storage_gb", "Storage GB", true),
            new EntityField("status", "Status", true),
            new EntityField("asset_tag", "Asset Tag"),
            new EntityField("last_maintenance_date", "Last Maintenance"),
            new EntityField("warranty_expiry", "Warranty Expiry"),
            new EntityField("notes", "Notes"),
            new EntityField("ip_address", "IP Address"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "computer_id", "computer_name, cpu_model, gpu_model"),

        new("peripherals", "peripheral_id", "Peripherals", new[]
        {
            new EntityField("peripheral_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("computer_id", "Computer ID", true),
            new EntityField("peripheral_type", "Type", true),
            new EntityField("brand", "Brand"),
            new EntityField("model", "Model"),
            new EntityField("serial_number", "Serial Number"),
            new EntityField("purchase_date", "Purchase Date"),
            new EntityField("condition_notes", "Condition Notes"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "peripheral_id"),

        new("games", "game_id", "Games", new[]
        {
            new EntityField("game_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("title", "Title", true),
            new EntityField("genre", "Genre"),
            new EntityField("publisher", "Publisher"),
            new EntityField("release_year", "Release Year"),
            new EntityField("min_ram_gb", "Min RAM GB"),
            new EntityField("storage_required_gb", "Storage GB"),
            new EntityField("is_installed", "Installed (1/0)"),
            new EntityField("esrb_rating", "ESRB Rating"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "game_id", "title, genre, publisher"),

        new("tariffs", "tariff_id", "Tariffs", new[]
        {
            new EntityField("tariff_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("zone_id", "Zone ID", true),
            new EntityField("membership_type_id", "Membership Type ID", true),
            new EntityField("hourly_rate", "Hourly Rate", true),
            new EntityField("peak_hour_multiplier", "Peak Multiplier"),
            new EntityField("valid_from", "Valid From", true),
            new EntityField("valid_to", "Valid To"),
            new EntityField("description", "Description"),
            new EntityField("weekend_multiplier", "Weekend Multiplier"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "tariff_id"),

        new("sessions", "session_id", "Gaming Sessions", new[]
        {
            new EntityField("session_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("member_id", "Member ID", true),
            new EntityField("computer_id", "Computer ID", true),
            new EntityField("user_id", "Operator ID", true),
            new EntityField("start_time", "Start Time"),
            new EntityField("end_time", "End Time"),
            new EntityField("hourly_rate", "Hourly Rate", true),
            new EntityField("discount_percent", "Discount %"),
            new EntityField("total_amount", "Total Amount"),
            new EntityField("paused_minutes", "Paused Minutes"),
            new EntityField("notes", "Notes"),
            new EntityField("promo_code", "Promo Code"),
            new EntityField("status", "Status"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "session_id desc", "status, notes"),

        new("session_games", "session_game_id", "Session Games", new[]
        {
            new EntityField("session_game_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("session_id", "Session ID", true),
            new EntityField("game_id", "Game ID", true),
            new EntityField("play_duration_minutes", "Duration Minutes", true),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "session_game_id"),

        new("payments", "payment_id", "Payments", new[]
        {
            new EntityField("payment_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("session_id", "Session ID"),
            new EntityField("member_id", "Member ID", true),
            new EntityField("amount", "Amount", true),
            new EntityField("payment_method", "Method", true),
            new EntityField("payment_date", "Payment Date"),
            new EntityField("transaction_reference", "Transaction Ref"),
            new EntityField("notes", "Notes"),
            new EntityField("receipt_number", "Receipt Number"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "payment_id desc", "payment_method, transaction_reference"),

        new("reservations", "reservation_id", "Reservations", new[]
        {
            new EntityField("reservation_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("member_id", "Member ID", true),
            new EntityField("computer_id", "Computer ID"),
            new EntityField("zone_id", "Zone ID", true),
            new EntityField("reservation_date", "Date", true),
            new EntityField("start_time", "Start Time", true),
            new EntityField("end_time", "End Time", true),
            new EntityField("status", "Status"),
            new EntityField("notes", "Notes"),
            new EntityField("confirmation_code", "Confirmation Code"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "reservation_id desc", "status, confirmation_code"),

        new("maintenance_records", "maintenance_id", "Maintenance Records", new[]
        {
            new EntityField("maintenance_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("computer_id", "Computer ID", true),
            new EntityField("user_id", "User ID", true),
            new EntityField("maintenance_type", "Type", true),
            new EntityField("description", "Description", true),
            new EntityField("cost", "Cost"),
            new EntityField("maintenance_date", "Date", true),
            new EntityField("next_scheduled_date", "Next Scheduled"),
            new EntityField("vendor_name", "Vendor"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "maintenance_id desc"),

        new("products", "product_id", "Bar Products", new[]
        {
            new EntityField("product_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("product_name", "Name", true),
            new EntityField("category", "Category", true),
            new EntityField("unit_price", "Unit Price", true),
            new EntityField("stock_quantity", "Stock Qty", true),
            new EntityField("reorder_level", "Reorder Level"),
            new EntityField("supplier_name", "Supplier"),
            new EntityField("barcode", "Barcode"),
            new EntityField("isactive", "Active (1/0)"),
            new EntityField("isdeleted", "Deleted (1/0)", IsReadOnlyOnCreate: true)
        }, "product_id", "product_name, category"),

        new("audit_log", "audit_id", "Audit Log", new[]
        {
            new EntityField("audit_id", "ID", IsReadOnlyOnCreate: true, IsReadOnlyOnUpdate: true),
            new EntityField("table_name", "Table", IsReadOnlyOnUpdate: true),
            new EntityField("record_id", "Record ID", IsReadOnlyOnUpdate: true),
            new EntityField("action_type", "Action", IsReadOnlyOnUpdate: true),
            new EntityField("old_values", "Old Values", IsReadOnlyOnUpdate: true),
            new EntityField("new_values", "New Values", IsReadOnlyOnUpdate: true),
            new EntityField("changed_by", "Changed By", IsReadOnlyOnUpdate: true),
            new EntityField("changed_at", "Changed At", IsReadOnlyOnUpdate: true)
        }, "audit_id desc", "table_name, action_type")
    };

    public List<Dictionary<string, object?>> GetAll(EntityDefinition entity, string? filter = null, int top = 100)
    {
        var columns = string.Join(", ", entity.Fields.Select(f => $"[{f.ColumnName}]"));
        var where = "where isdeleted = 0";
        if (entity.TableName == "audit_log")
        {
            where = "where 1=1";
        }

        var sql = $"select top ({top}) {columns} from dbo.[{entity.TableName}] {where}";

        if (!string.IsNullOrWhiteSpace(filter) && !string.IsNullOrWhiteSpace(entity.FilterHint))
        {
            var conditions = entity.FilterHint.Split(',', StringSplitOptions.TrimEntries)
                .Select(c => $"[{c}] like @filter");
            sql += $" and ({string.Join(" or ", conditions)})";
            return _db.ExecuteReader(sql, DatabaseHelper.Param("@filter", $"%{filter}%"));
        }

        sql += $" order by {entity.DefaultOrderBy ?? entity.PrimaryKey}";
        return _db.ExecuteReader(sql);
    }

    public Dictionary<string, object?>? GetById(EntityDefinition entity, int id)
    {
        var columns = string.Join(", ", entity.Fields.Select(f => $"[{f.ColumnName}]"));
        var sql = $"select {columns} from dbo.[{entity.TableName}] where [{entity.PrimaryKey}] = @id";
        if (entity.TableName != "audit_log")
        {
            sql += " and isdeleted = 0";
        }

        return _db.ExecuteReader(sql, DatabaseHelper.Param("@id", id)).FirstOrDefault();
    }

    public int Create(EntityDefinition entity, Dictionary<string, string> values)
    {
        var insertFields = entity.Fields
            .Where(f => !f.IsReadOnlyOnCreate && f.ColumnName != entity.PrimaryKey)
            .Where(f => values.ContainsKey(f.ColumnName) && !string.IsNullOrWhiteSpace(values[f.ColumnName]))
            .ToList();

        foreach (var field in insertFields.Where(f => f.IsRequired))
        {
            if (!values.ContainsKey(field.ColumnName) || string.IsNullOrWhiteSpace(values[field.ColumnName]))
            {
                throw new InvalidOperationException($"Field '{field.Label}' is required.");
            }
        }

        var columnNames = string.Join(", ", insertFields.Select(f => $"[{f.ColumnName}]"));
        var paramNames = string.Join(", ", insertFields.Select(f => $"@{f.ColumnName}"));
        var sql = $"""
            insert into dbo.[{entity.TableName}] ({columnNames})
            values ({paramNames});
            select cast(scope_identity() as int);
            """;

        var parameters = insertFields
            .Select(f => DatabaseHelper.Param($"@{f.ColumnName}", ParseValue(values[f.ColumnName])))
            .ToArray();

        var result = _db.ExecuteScalar(sql, parameters);
        return Convert.ToInt32(result);
    }

    public void Update(EntityDefinition entity, int id, Dictionary<string, string> values)
    {
        var updateFields = entity.Fields
            .Where(f => !f.IsReadOnlyOnUpdate && f.ColumnName != entity.PrimaryKey)
            .Where(f => values.ContainsKey(f.ColumnName))
            .ToList();

        if (updateFields.Count == 0)
        {
            throw new InvalidOperationException("No fields provided for update.");
        }

        var setClause = string.Join(", ", updateFields.Select(f => $"[{f.ColumnName}] = @{f.ColumnName}"));
        var sql = $"""
            update dbo.[{entity.TableName}]
            set {setClause}, updated_at = sysutcdatetime()
            where [{entity.PrimaryKey}] = @id and isdeleted = 0
            """;

        if (entity.TableName == "audit_log")
        {
            throw new InvalidOperationException("Audit log records cannot be modified.");
        }

        var parameters = updateFields
            .Select(f => DatabaseHelper.Param($"@{f.ColumnName}", ParseValue(values[f.ColumnName])))
            .Append(DatabaseHelper.Param("@id", id))
            .ToArray();

        var affected = _db.ExecuteNonQuery(sql, parameters);
        if (affected == 0)
        {
            throw new InvalidOperationException("Record not found or already deleted.");
        }
    }

    public void SoftDelete(EntityDefinition entity, int id)
    {
        if (entity.TableName == "audit_log")
        {
            throw new InvalidOperationException("Audit log records cannot be deleted.");
        }

        var parameters = new List<SqlParameter>
        {
            new("@table_name", entity.TableName),
            new("@record_id", id)
        };
        _db.ExecuteStoredProcedureNonQuery("dbo.sp_soft_delete", parameters);
    }

    public int StartSession(int memberId, int computerId, int userId, decimal hourlyRate, decimal discount = 0, string? promoCode = null, string? notes = null)
    {
        var sessionIdParam = new SqlParameter("@session_id", System.Data.SqlDbType.Int) { Direction = System.Data.ParameterDirection.Output };
        var parameters = new List<SqlParameter>
        {
            new("@member_id", memberId),
            new("@computer_id", computerId),
            new("@user_id", userId),
            new("@hourly_rate", hourlyRate),
            new("@discount_percent", discount),
            new("@promo_code", (object?)promoCode ?? DBNull.Value),
            new("@notes", (object?)notes ?? DBNull.Value),
            sessionIdParam
        };
        _db.ExecuteStoredProcedureNonQuery("dbo.sp_start_session", parameters);
        return (int)sessionIdParam.Value!;
    }

    public decimal EndSession(int sessionId, string paymentMethod)
    {
        var totalParam = new SqlParameter("@total_amount", System.Data.SqlDbType.Decimal)
        {
            Precision = 10,
            Scale = 2,
            Direction = System.Data.ParameterDirection.Output
        };
        var parameters = new List<SqlParameter>
        {
            new("@session_id", sessionId),
            new("@payment_method", paymentMethod),
            totalParam
        };
        _db.ExecuteStoredProcedureNonQuery("dbo.sp_end_session", parameters);
        return (decimal)totalParam.Value!;
    }

    public int CreateReservation(int memberId, int zoneId, int? computerId, DateTime date, TimeSpan start, TimeSpan end, string? notes)
    {
        var reservationIdParam = new SqlParameter("@reservation_id", System.Data.SqlDbType.Int) { Direction = System.Data.ParameterDirection.Output };
        var parameters = new List<SqlParameter>
        {
            new("@member_id", memberId),
            new("@zone_id", zoneId),
            new("@computer_id", (object?)computerId ?? DBNull.Value),
            new("@reservation_date", date.Date),
            new("@start_time", start),
            new("@end_time", end),
            new("@notes", (object?)notes ?? DBNull.Value),
            reservationIdParam
        };
        _db.ExecuteStoredProcedureNonQuery("dbo.sp_create_reservation", parameters);
        return (int)reservationIdParam.Value!;
    }

    private static object? ParseValue(string input)
    {
        if (string.IsNullOrWhiteSpace(input))
        {
            return DBNull.Value;
        }
        return input.Trim();
    }
}

# Cyber Arena — Computer Club Management System

A full-stack database-driven application for managing a computer gaming club: members, gaming zones, computers, sessions, payments, reservations, maintenance, and analytics.

## Project Structure

```
.
├── database/
│   └── computer_club_db.sql      # Single-file SQL Server deployment script
├── ComputerClubManagement/
│   ├── Program.cs                # Application entry point
│   ├── appsettings.json          # Configurable connection string
│   ├── Data/
│   │   └── DatabaseHelper.cs     # ADO.NET helper (ExecuteReader, ExecuteNonQuery)
│   ├── Services/
│   │   ├── EntityCrudService.cs  # Generic CRUD for all entities
│   │   └── ReportService.cs      # Analytics and reports
│   └── UI/
│       └── MenuRunner.cs         # Hierarchical console menu
└── README.md
```

## Features

### Database (SQL Server)

| Component | Count | Description |
|-----------|-------|-------------|
| Tables | 16 | Related entities with PK/FK constraints |
| Views | 5 | Simplified read access to aggregated data |
| Triggers | 4 | Business rules, audit logging |
| Stored Procedures | 4 | Transactional operations with TRY/CATCH |
| Database Roles | 4 | admin, operator, member, guest (GRANT/REVOKE) |

**Entities:** roles, users, membership_types, members, zones, computers, peripherals, games, tariffs, sessions, session_games, payments, reservations, maintenance_records, products, audit_log

**Soft delete:** All main tables include `isactive` and `isdeleted` flags.

**Extra attributes (examples):** members (`loyalty_points`, `referral_code`, `photo_url`), computers (`gpu_model`, `asset_tag`, `warranty_expiry`), sessions (`promo_code`, `paused_minutes`, `discount_percent`).

### Console Application (C# / .NET 8)

- Full CRUD for all 16 entities
- ADO.NET data access via `DatabaseHelper`
- Configurable connection string in `appsettings.json`
- Hierarchical menu: Data Management → Entity → CRUD actions
- Search and filtering across entities
- Stored procedure operations: start/end session, create reservation
- 5 analytical reports

## Requirements

- **SQL Server** 2019 or later (Express edition is sufficient)
- **.NET SDK** 8.0 or later
- **sqlcmd** or **SSMS** for database deployment

## Installation

### Step 1: Deploy the Database

Using **sqlcmd** (Windows Authentication):

```powershell
sqlcmd -S localhost -E -i database\computer_club_db.sql
```

Using **SSMS**:

1. Open `database/computer_club_db.sql`
2. Execute the entire script (F5)

The script will:
- Drop and recreate `computer_club_db`
- Create schema, views, triggers, procedures, roles
- Insert 20–30+ test records per major table

### Step 2: Configure Connection String

Edit `ComputerClubManagement/appsettings.json`:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=computer_club_db;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

For SQL Server Authentication:

```json
"DefaultConnection": "Server=localhost;Database=computer_club_db;User Id=sa;Password=YourPassword;TrustServerCertificate=True;"
```

### Step 3: Build and Run

```powershell
cd ComputerClubManagement
dotnet restore
dotnet build
dotnet run
```

## Database Schema Overview

```mermaid
erDiagram
    roles ||--o{ users : has
    membership_types ||--o{ members : defines
    membership_types ||--o{ tariffs : pricing
    zones ||--o{ computers : contains
    zones ||--o{ tariffs : pricing
    zones ||--o{ reservations : booked
    computers ||--o{ peripherals : has
    computers ||--o{ sessions : hosts
    computers ||--o{ maintenance_records : serviced
    members ||--o{ sessions : plays
    members ||--o{ payments : pays
    members ||--o{ reservations : books
    users ||--o{ sessions : operates
    users ||--o{ maintenance_records : performs
    sessions ||--o{ session_games : includes
    sessions ||--o{ payments : generates
    games ||--o{ session_games : played
```

## Database Roles and Permissions

| Role | Access Level |
|------|-------------|
| `db_role_admin` | Full SELECT/INSERT/UPDATE/DELETE + EXECUTE |
| `db_role_operator` | Operational CRUD, reports, stored procedures; no user/role deletion |
| `db_role_member` | Read-only via views (sessions summary, computers, zones, games) |
| `db_role_guest` | Minimal read-only (active computers, zone occupancy, games) |

Assign a login to a role:

```sql
create login club_operator with password = 'StrongPass123!';
create user club_operator for login club_operator;
alter role db_role_operator add member club_operator;
```

## Views

| View | Purpose |
|------|---------|
| `vw_active_computers` | Available PCs with zone info |
| `vw_member_sessions_summary` | Member activity and spending |
| `vw_daily_revenue` | Daily payment totals |
| `vw_zone_occupancy` | Real-time zone utilization |
| `vw_maintenance_due` | PCs needing maintenance (>90 days) |

## Stored Procedures

| Procedure | Description |
|-----------|-------------|
| `sp_start_session` | Starts session, validates PC availability (transaction) |
| `sp_end_session` | Ends session, calculates cost, creates payment, updates loyalty |
| `sp_create_reservation` | Creates reservation with time-slot validation |
| `sp_soft_delete` | Soft-deletes record (`isdeleted=1`, `isactive=0`) with audit log |

## Example SQL Queries

**Active sessions with member and computer info:**

```sql
select s.session_id, m.first_name, m.last_name, c.computer_name, s.start_time, s.status
from dbo.sessions s
inner join dbo.members m on s.member_id = m.member_id
inner join dbo.computers c on s.computer_id = c.computer_id
where s.status = N'active' and s.isdeleted = 0;
```

**Revenue by zone (last 30 days):**

```sql
select z.zone_name, sum(p.amount) as total_revenue
from dbo.payments p
inner join dbo.sessions s on p.session_id = s.session_id
inner join dbo.computers c on s.computer_id = c.computer_id
inner join dbo.zones z on c.zone_id = z.zone_id
where p.payment_date >= dateadd(day, -30, sysutcdatetime())
  and p.isdeleted = 0
group by z.zone_name
order by total_revenue desc;
```

**Start a session via stored procedure:**

```sql
declare @session_id int;
exec dbo.sp_start_session
    @member_id = 1,
    @computer_id = 1,
    @user_id = 2,
    @hourly_rate = 3.00,
    @discount_percent = 0,
    @session_id = @session_id output;
select @session_id as new_session_id;
```

**Audit trail for members:**

```sql
select top 20 table_name, record_id, action_type, old_values, new_values, changed_at
from dbo.audit_log
where table_name = N'members'
order by changed_at desc;
```

## Application Menu Guide

```
Main Menu
├── 1. Data Management (CRUD)     → 16 entities with List/View/Create/Update/Delete/Search
├── 2. Session Operations         → sp_start_session, sp_end_session, sp_create_reservation
├── 3. Reports & Analytics        → Revenue, members, occupancy, maintenance, top games
├── 4. Search & Filter            → Global keyword search
└── 5. Test Database Connection
```

## Test Data Summary

| Table | Records |
|-------|---------|
| members | 30 |
| computers | 15 |
| games | 20 |
| sessions | 30 |
| payments | 27 |
| reservations | 10 |
| products | 10 |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Connection failed | Verify SQL Server is running; check connection string |
| Database not found | Run `computer_club_db.sql` first |
| Trigger error on session | Ensure computer status is `available` and has no active session |
| Login permission denied | Assign user to appropriate database role |

## License

Educational project — free to use and modify.

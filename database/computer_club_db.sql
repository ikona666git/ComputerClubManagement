/*
    computer club management system - complete database script
    sql server 2019+ | single-file deployment
    all identifiers in lowercase
*/

use master;
go

if exists (select 1 from sys.databases where name = N'computer_club_db')
begin
    alter database computer_club_db set single_user with rollback immediate;
    drop database computer_club_db;
end
go

create database computer_club_db;
go

use computer_club_db;
go

/* ============================================================
   schema: tables
   ============================================================ */

create table dbo.roles (
    role_id           int identity(1,1) not null,
    role_name         nvarchar(50) not null,
    role_description  nvarchar(255) null,
    isactive          bit not null constraint df_roles_isactive default (1),
    isdeleted         bit not null constraint df_roles_isdeleted default (0),
    created_at        datetime2 not null constraint df_roles_created default (sysutcdatetime()),
    updated_at        datetime2 null,
    constraint pk_roles primary key clustered (role_id),
    constraint uq_roles_name unique (role_name)
);
go

create table dbo.users (
    user_id           int identity(1,1) not null,
    username          nvarchar(50) not null,
    password_hash     nvarchar(256) not null,
    email             nvarchar(100) not null,
    full_name         nvarchar(150) not null,
    role_id           int not null,
    hire_date         date null,
    phone             nvarchar(20) null,
    last_login_at     datetime2 null,
    isactive          bit not null constraint df_users_isactive default (1),
    isdeleted         bit not null constraint df_users_isdeleted default (0),
    created_at        datetime2 not null constraint df_users_created default (sysutcdatetime()),
    updated_at        datetime2 null,
    constraint pk_users primary key clustered (user_id),
    constraint uq_users_username unique (username),
    constraint uq_users_email unique (email),
    constraint fk_users_roles foreign key (role_id) references dbo.roles (role_id)
);
go

create table dbo.membership_types (
    membership_type_id int identity(1,1) not null,
    type_name          nvarchar(50) not null,
    discount_percent   decimal(5,2) not null constraint df_membership_discount default (0),
    monthly_fee        decimal(10,2) not null constraint df_membership_fee default (0),
    description        nvarchar(255) null,
    max_daily_hours    int null,
    priority_booking   bit not null constraint df_membership_priority default (0),
    isactive           bit not null constraint df_membership_isactive default (1),
    isdeleted          bit not null constraint df_membership_isdeleted default (0),
    created_at         datetime2 not null constraint df_membership_created default (sysutcdatetime()),
    updated_at         datetime2 null,
    constraint pk_membership_types primary key clustered (membership_type_id),
    constraint uq_membership_types_name unique (type_name),
    constraint ck_membership_discount check (discount_percent between 0 and 100)
);
go

create table dbo.members (
    member_id           int identity(1,1) not null,
    first_name          nvarchar(50) not null,
    last_name           nvarchar(50) not null,
    email               nvarchar(100) not null,
    phone               nvarchar(20) null,
    birth_date          date null,
    membership_type_id  int not null,
    loyalty_points      int not null constraint df_members_loyalty default (0),
    referral_code       nvarchar(20) null,
    notes               nvarchar(500) null,
    photo_url           nvarchar(255) null,
    registration_date   date not null constraint df_members_regdate default (cast(sysutcdatetime() as date)),
    isactive            bit not null constraint df_members_isactive default (1),
    isdeleted           bit not null constraint df_members_isdeleted default (0),
    created_at          datetime2 not null constraint df_members_created default (sysutcdatetime()),
    updated_at          datetime2 null,
    constraint pk_members primary key clustered (member_id),
    constraint uq_members_email unique (email),
    constraint fk_members_membership foreign key (membership_type_id) references dbo.membership_types (membership_type_id)
);
go

create table dbo.zones (
    zone_id        int identity(1,1) not null,
    zone_name      nvarchar(50) not null,
    floor_number   int not null constraint df_zones_floor default (1),
    capacity       int not null,
    description    nvarchar(255) null,
    has_vr_support bit not null constraint df_zones_vr default (0),
    is_smoking_allowed bit not null constraint df_zones_smoking default (0),
    isactive       bit not null constraint df_zones_isactive default (1),
    isdeleted      bit not null constraint df_zones_isdeleted default (0),
    created_at     datetime2 not null constraint df_zones_created default (sysutcdatetime()),
    updated_at     datetime2 null,
    constraint pk_zones primary key clustered (zone_id),
    constraint uq_zones_name unique (zone_name),
    constraint ck_zones_capacity check (capacity > 0)
);
go

create table dbo.computers (
    computer_id            int identity(1,1) not null,
    zone_id                int not null,
    computer_name          nvarchar(50) not null,
    cpu_model              nvarchar(100) not null,
    gpu_model              nvarchar(100) null,
    ram_gb                 int not null,
    storage_gb             int not null,
    status                 nvarchar(20) not null constraint df_computers_status default (N'available'),
    asset_tag              nvarchar(30) null,
    last_maintenance_date  date null,
    warranty_expiry        date null,
    notes                  nvarchar(500) null,
    ip_address             nvarchar(45) null,
    isactive               bit not null constraint df_computers_isactive default (1),
    isdeleted              bit not null constraint df_computers_isdeleted default (0),
    created_at             datetime2 not null constraint df_computers_created default (sysutcdatetime()),
    updated_at             datetime2 null,
    constraint pk_computers primary key clustered (computer_id),
    constraint uq_computers_name unique (computer_name),
    constraint fk_computers_zones foreign key (zone_id) references dbo.zones (zone_id),
    constraint ck_computers_status check (status in (N'available', N'in_use', N'maintenance', N'offline'))
);
go

create table dbo.peripherals (
    peripheral_id   int identity(1,1) not null,
    computer_id     int not null,
    peripheral_type nvarchar(50) not null,
    brand           nvarchar(50) null,
    model           nvarchar(100) null,
    serial_number   nvarchar(100) null,
    purchase_date   date null,
    condition_notes nvarchar(255) null,
    isactive        bit not null constraint df_peripherals_isactive default (1),
    isdeleted       bit not null constraint df_peripherals_isdeleted default (0),
    created_at      datetime2 not null constraint df_peripherals_created default (sysutcdatetime()),
    updated_at      datetime2 null,
    constraint pk_peripherals primary key clustered (peripheral_id),
    constraint fk_peripherals_computers foreign key (computer_id) references dbo.computers (computer_id)
);
go

create table dbo.games (
    game_id              int identity(1,1) not null,
    title                nvarchar(150) not null,
    genre                nvarchar(50) null,
    publisher            nvarchar(100) null,
    release_year         int null,
    min_ram_gb           int null,
    storage_required_gb  int null,
    is_installed         bit not null constraint df_games_installed default (0),
    esrb_rating          nvarchar(10) null,
    isactive             bit not null constraint df_games_isactive default (1),
    isdeleted            bit not null constraint df_games_isdeleted default (0),
    created_at           datetime2 not null constraint df_games_created default (sysutcdatetime()),
    updated_at           datetime2 null,
    constraint pk_games primary key clustered (game_id)
);
go

create table dbo.tariffs (
    tariff_id            int identity(1,1) not null,
    zone_id              int not null,
    membership_type_id   int not null,
    hourly_rate          decimal(10,2) not null,
    peak_hour_multiplier decimal(5,2) not null constraint df_tariffs_peak default (1.0),
    valid_from           date not null,
    valid_to             date null,
    description          nvarchar(255) null,
    weekend_multiplier   decimal(5,2) not null constraint df_tariffs_weekend default (1.0),
    isactive             bit not null constraint df_tariffs_isactive default (1),
    isdeleted            bit not null constraint df_tariffs_isdeleted default (0),
    created_at           datetime2 not null constraint df_tariffs_created default (sysutcdatetime()),
    updated_at           datetime2 null,
    constraint pk_tariffs primary key clustered (tariff_id),
    constraint fk_tariffs_zones foreign key (zone_id) references dbo.zones (zone_id),
    constraint fk_tariffs_membership foreign key (membership_type_id) references dbo.membership_types (membership_type_id),
    constraint ck_tariffs_rate check (hourly_rate >= 0)
);
go

create table dbo.sessions (
    session_id       int identity(1,1) not null,
    member_id        int not null,
    computer_id      int not null,
    user_id          int not null,
    start_time       datetime2 not null,
    end_time         datetime2 null,
    hourly_rate      decimal(10,2) not null,
    discount_percent decimal(5,2) not null constraint df_sessions_discount default (0),
    total_amount     decimal(10,2) null,
    paused_minutes   int not null constraint df_sessions_paused default (0),
    notes            nvarchar(500) null,
    promo_code       nvarchar(30) null,
    status           nvarchar(20) not null constraint df_sessions_status default (N'active'),
    isactive         bit not null constraint df_sessions_isactive default (1),
    isdeleted        bit not null constraint df_sessions_isdeleted default (0),
    created_at       datetime2 not null constraint df_sessions_created default (sysutcdatetime()),
    updated_at       datetime2 null,
    constraint pk_sessions primary key clustered (session_id),
    constraint fk_sessions_members foreign key (member_id) references dbo.members (member_id),
    constraint fk_sessions_computers foreign key (computer_id) references dbo.computers (computer_id),
    constraint fk_sessions_users foreign key (user_id) references dbo.users (user_id),
    constraint ck_sessions_status check (status in (N'active', N'completed', N'cancelled'))
);
go

create table dbo.session_games (
    session_game_id      int identity(1,1) not null,
    session_id           int not null,
    game_id              int not null,
    play_duration_minutes int not null constraint df_session_games_duration default (0),
    isactive             bit not null constraint df_session_games_isactive default (1),
    isdeleted            bit not null constraint df_session_games_isdeleted default (0),
    created_at           datetime2 not null constraint df_session_games_created default (sysutcdatetime()),
    updated_at           datetime2 null,
    constraint pk_session_games primary key clustered (session_game_id),
    constraint fk_session_games_sessions foreign key (session_id) references dbo.sessions (session_id),
    constraint fk_session_games_games foreign key (game_id) references dbo.games (game_id)
);
go

create table dbo.payments (
    payment_id            int identity(1,1) not null,
    session_id            int null,
    member_id             int not null,
    amount                decimal(10,2) not null,
    payment_method        nvarchar(30) not null,
    payment_date          datetime2 not null constraint df_payments_date default (sysutcdatetime()),
    transaction_reference nvarchar(100) null,
    notes                 nvarchar(255) null,
    receipt_number        nvarchar(50) null,
    isactive              bit not null constraint df_payments_isactive default (1),
    isdeleted             bit not null constraint df_payments_isdeleted default (0),
    created_at            datetime2 not null constraint df_payments_created default (sysutcdatetime()),
    updated_at            datetime2 null,
    constraint pk_payments primary key clustered (payment_id),
    constraint fk_payments_sessions foreign key (session_id) references dbo.sessions (session_id),
    constraint fk_payments_members foreign key (member_id) references dbo.members (member_id),
    constraint ck_payments_amount check (amount >= 0)
);
go

create table dbo.reservations (
    reservation_id   int identity(1,1) not null,
    member_id        int not null,
    computer_id      int null,
    zone_id          int not null,
    reservation_date date not null,
    start_time       time not null,
    end_time         time not null,
    status           nvarchar(20) not null constraint df_reservations_status default (N'pending'),
    notes            nvarchar(500) null,
    confirmation_code nvarchar(20) null,
    isactive         bit not null constraint df_reservations_isactive default (1),
    isdeleted        bit not null constraint df_reservations_isdeleted default (0),
    created_at       datetime2 not null constraint df_reservations_created default (sysutcdatetime()),
    updated_at       datetime2 null,
    constraint pk_reservations primary key clustered (reservation_id),
    constraint fk_reservations_members foreign key (member_id) references dbo.members (member_id),
    constraint fk_reservations_computers foreign key (computer_id) references dbo.computers (computer_id),
    constraint fk_reservations_zones foreign key (zone_id) references dbo.zones (zone_id),
    constraint ck_reservations_status check (status in (N'pending', N'confirmed', N'cancelled', N'completed'))
);
go

create table dbo.maintenance_records (
    maintenance_id       int identity(1,1) not null,
    computer_id          int not null,
    user_id              int not null,
    maintenance_type     nvarchar(50) not null,
    description          nvarchar(500) not null,
    cost                 decimal(10,2) not null constraint df_maintenance_cost default (0),
    maintenance_date     date not null,
    next_scheduled_date  date null,
    vendor_name          nvarchar(100) null,
    isactive             bit not null constraint df_maintenance_isactive default (1),
    isdeleted            bit not null constraint df_maintenance_isdeleted default (0),
    created_at           datetime2 not null constraint df_maintenance_created default (sysutcdatetime()),
    updated_at           datetime2 null,
    constraint pk_maintenance_records primary key clustered (maintenance_id),
    constraint fk_maintenance_computers foreign key (computer_id) references dbo.computers (computer_id),
    constraint fk_maintenance_users foreign key (user_id) references dbo.users (user_id)
);
go

create table dbo.products (
    product_id      int identity(1,1) not null,
    product_name    nvarchar(100) not null,
    category        nvarchar(50) not null,
    unit_price      decimal(10,2) not null,
    stock_quantity  int not null constraint df_products_stock default (0),
    reorder_level   int not null constraint df_products_reorder default (10),
    supplier_name   nvarchar(100) null,
    barcode         nvarchar(50) null,
    isactive        bit not null constraint df_products_isactive default (1),
    isdeleted       bit not null constraint df_products_isdeleted default (0),
    created_at      datetime2 not null constraint df_products_created default (sysutcdatetime()),
    updated_at      datetime2 null,
    constraint pk_products primary key clustered (product_id),
    constraint ck_products_price check (unit_price >= 0)
);
go

create table dbo.audit_log (
    audit_id     bigint identity(1,1) not null,
    table_name   nvarchar(128) not null,
    record_id    int not null,
    action_type  nvarchar(10) not null,
    old_values   nvarchar(max) null,
    new_values   nvarchar(max) null,
    changed_by   nvarchar(128) not null constraint df_audit_changed_by default (suser_sname()),
    changed_at   datetime2 not null constraint df_audit_changed_at default (sysutcdatetime()),
    constraint pk_audit_log primary key clustered (audit_id)
);
go

/* ============================================================
   indexes
   ============================================================ */

create nonclustered index ix_members_membership on dbo.members (membership_type_id) where isdeleted = 0;
create nonclustered index ix_computers_zone on dbo.computers (zone_id) where isdeleted = 0;
create nonclustered index ix_sessions_member on dbo.sessions (member_id, start_time desc);
create nonclustered index ix_sessions_computer on dbo.sessions (computer_id, status);
create nonclustered index ix_payments_date on dbo.payments (payment_date desc);
create nonclustered index ix_reservations_date on dbo.reservations (reservation_date, zone_id);
go

/* ============================================================
   views
   ============================================================ */

create view dbo.vw_active_computers
as
select
    c.computer_id,
    c.computer_name,
    z.zone_name,
    c.cpu_model,
    c.gpu_model,
    c.ram_gb,
    c.status,
    c.asset_tag,
    c.last_maintenance_date
from dbo.computers c
inner join dbo.zones z on c.zone_id = z.zone_id
where c.isdeleted = 0 and c.isactive = 1 and z.isdeleted = 0;
go

create view dbo.vw_member_sessions_summary
as
select
    m.member_id,
    m.first_name + N' ' + m.last_name as member_name,
    mt.type_name as membership_type,
    count(s.session_id) as total_sessions,
    sum(isnull(s.total_amount, 0)) as total_spent,
    max(s.start_time) as last_session_date
from dbo.members m
inner join dbo.membership_types mt on m.membership_type_id = mt.membership_type_id
left join dbo.sessions s on m.member_id = s.member_id and s.isdeleted = 0 and s.status = N'completed'
where m.isdeleted = 0
group by m.member_id, m.first_name, m.last_name, mt.type_name;
go

create view dbo.vw_daily_revenue
as
select
    cast(p.payment_date as date) as revenue_date,
    count(p.payment_id) as payment_count,
    sum(p.amount) as total_revenue,
    avg(p.amount) as average_payment
from dbo.payments p
where p.isdeleted = 0 and p.isactive = 1
group by cast(p.payment_date as date);
go

create view dbo.vw_zone_occupancy
as
select
    z.zone_id,
    z.zone_name,
    z.capacity,
    count(case when c.status = N'in_use' then 1 end) as computers_in_use,
    count(case when c.status = N'available' then 1 end) as computers_available,
    count(case when c.status = N'maintenance' then 1 end) as computers_maintenance
from dbo.zones z
left join dbo.computers c on z.zone_id = c.zone_id and c.isdeleted = 0 and c.isactive = 1
where z.isdeleted = 0
group by z.zone_id, z.zone_name, z.capacity;
go

create view dbo.vw_maintenance_due
as
select
    c.computer_id,
    c.computer_name,
    z.zone_name,
    c.last_maintenance_date,
    c.warranty_expiry,
    datediff(day, c.last_maintenance_date, sysutcdatetime()) as days_since_maintenance
from dbo.computers c
inner join dbo.zones z on c.zone_id = z.zone_id
where c.isdeleted = 0
  and (c.last_maintenance_date is null or datediff(day, c.last_maintenance_date, sysutcdatetime()) > 90);
go

/* ============================================================
   triggers: audit and business rules
   ============================================================ */

create trigger dbo.trg_members_audit
on dbo.members
after update, delete
as
begin
    set nocount on;

    if exists (select 1 from deleted) and not exists (select 1 from inserted)
    begin
        insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
        select N'members', d.member_id, N'delete',
               concat(N'email=', d.email, N';loyalty=', d.loyalty_points),
               null
        from deleted d;
    end
    else
    begin
        insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
        select N'members', i.member_id, N'update',
               concat(N'email=', d.email, N';loyalty=', d.loyalty_points),
               concat(N'email=', i.email, N';loyalty=', i.loyalty_points)
        from inserted i
        inner join deleted d on i.member_id = d.member_id
        where i.email <> d.email or i.loyalty_points <> d.loyalty_points;
    end
end;
go

create trigger dbo.trg_sessions_validate_start
on dbo.sessions
after insert
as
begin
    set nocount on;

    if exists (
        select 1
        from inserted i
        inner join dbo.computers c on i.computer_id = c.computer_id
        where c.status in (N'maintenance', N'offline')
           or c.isdeleted = 1
           or c.isactive = 0
    )
    begin
        raiserror(N'cannot start session: computer unavailable or under maintenance.', 16, 1);
        rollback transaction;
        return;
    end

    if exists (
        select 1
        from inserted i
        inner join dbo.sessions s on i.computer_id = s.computer_id
            and s.session_id <> i.session_id
            and s.status = N'active'
            and s.isdeleted = 0
        where i.status = N'active'
    )
    begin
        raiserror(N'cannot start session: computer already has an active session.', 16, 1);
        rollback transaction;
        return;
    end

    update c
    set c.status = N'in_use', c.updated_at = sysutcdatetime()
    from dbo.computers c
    inner join inserted i on c.computer_id = i.computer_id
    where i.status = N'active';
end;
go

create trigger dbo.trg_computers_status_log
on dbo.computers
after update
as
begin
    set nocount on;

    insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
    select N'computers', i.computer_id, N'update',
           concat(N'status=', d.status),
           concat(N'status=', i.status)
    from inserted i
    inner join deleted d on i.computer_id = d.computer_id
    where i.status <> d.status;
end;
go

create trigger dbo.trg_payments_audit
on dbo.payments
after insert, update
as
begin
    set nocount on;

    insert into dbo.audit_log (table_name, record_id, action_type, old_values, new_values)
    select N'payments', i.payment_id,
           case when d.payment_id is null then N'insert' else N'update' end,
           case when d.payment_id is null then null
                else concat(N'amount=', d.amount, N';method=', d.payment_method) end,
           concat(N'amount=', i.amount, N';method=', i.payment_method)
    from inserted i
    left join deleted d on i.payment_id = d.payment_id;
end;
go

/* ============================================================
   stored procedures with transactions
   ============================================================ */

create procedure dbo.sp_start_session
    @member_id int,
    @computer_id int,
    @user_id int,
    @hourly_rate decimal(10,2),
    @discount_percent decimal(5,2) = 0,
    @promo_code nvarchar(30) = null,
    @notes nvarchar(500) = null,
    @session_id int output
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        if not exists (select 1 from dbo.members where member_id = @member_id and isdeleted = 0 and isactive = 1)
            raiserror(N'member not found or inactive.', 16, 1);

        if not exists (select 1 from dbo.computers where computer_id = @computer_id and isdeleted = 0 and status = N'available')
            raiserror(N'computer not available.', 16, 1);

        insert into dbo.sessions (member_id, computer_id, user_id, start_time, hourly_rate, discount_percent, promo_code, notes, status)
        values (@member_id, @computer_id, @user_id, sysutcdatetime(), @hourly_rate, @discount_percent, @promo_code, @notes, N'active');

        set @session_id = scope_identity();

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch
end;
go

create procedure dbo.sp_end_session
    @session_id int,
    @payment_method nvarchar(30),
    @total_amount decimal(10,2) output
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        declare @member_id int, @end_time datetime2 = sysutcdatetime();
        declare @hourly_rate decimal(10,2), @discount decimal(5,2), @paused int;
        declare @start_time datetime2, @minutes decimal(10,2);

        select @member_id = member_id, @hourly_rate = hourly_rate, @discount = discount_percent,
               @paused = paused_minutes, @start_time = start_time
        from dbo.sessions
        where session_id = @session_id and status = N'active' and isdeleted = 0;

        if @member_id is null
            raiserror(N'active session not found.', 16, 1);

        set @minutes = datediff(minute, @start_time, @end_time) - @paused;
        if @minutes < 0 set @minutes = 0;

        set @total_amount = round((@minutes / 60.0) * @hourly_rate * (1 - @discount / 100.0), 2);

        update dbo.sessions
        set end_time = @end_time, total_amount = @total_amount, status = N'completed', updated_at = sysutcdatetime()
        where session_id = @session_id;

        update dbo.computers
        set status = N'available', updated_at = sysutcdatetime()
        where computer_id = (select computer_id from dbo.sessions where session_id = @session_id);

        insert into dbo.payments (session_id, member_id, amount, payment_method, receipt_number)
        values (@session_id, @member_id, @total_amount, @payment_method,
                concat(N'RCP-', format(sysutcdatetime(), N'yyyyMMdd'), N'-', @session_id));

        update dbo.members
        set loyalty_points = loyalty_points + cast(@total_amount as int), updated_at = sysutcdatetime()
        where member_id = @member_id;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch
end;
go

create procedure dbo.sp_create_reservation
    @member_id int,
    @zone_id int,
    @computer_id int = null,
    @reservation_date date,
    @start_time time,
    @end_time time,
    @notes nvarchar(500) = null,
    @reservation_id int output
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        if @end_time <= @start_time
            raiserror(N'end time must be after start time.', 16, 1);

        if @computer_id is not null and exists (
            select 1 from dbo.reservations
            where computer_id = @computer_id
              and reservation_date = @reservation_date
              and status in (N'pending', N'confirmed')
              and isdeleted = 0
              and @start_time < end_time and start_time < @end_time
        )
            raiserror(N'computer already reserved for this time slot.', 16, 1);

        insert into dbo.reservations (member_id, computer_id, zone_id, reservation_date, start_time, end_time, status, notes, confirmation_code)
        values (@member_id, @computer_id, @zone_id, @reservation_date, @start_time, @end_time, N'confirmed',
                @notes, upper(substring(replace(newid(), N'-', N''), 1, 8)));

        set @reservation_id = scope_identity();

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch
end;
go

create procedure dbo.sp_soft_delete
    @table_name nvarchar(128),
    @record_id int
as
begin
    set nocount on;
    set xact_abort on;

    begin try
        begin transaction;

        declare @sql nvarchar(max) = N'
            update dbo.' + quotename(@table_name) + N'
            set isdeleted = 1, isactive = 0, updated_at = sysutcdatetime()
            where ' + quotename(
                case @table_name
                    when N'roles' then N'role_id'
                    when N'users' then N'user_id'
                    when N'membership_types' then N'membership_type_id'
                    when N'members' then N'member_id'
                    when N'zones' then N'zone_id'
                    when N'computers' then N'computer_id'
                    when N'peripherals' then N'peripheral_id'
                    when N'games' then N'game_id'
                    when N'tariffs' then N'tariff_id'
                    when N'sessions' then N'session_id'
                    when N'session_games' then N'session_game_id'
                    when N'payments' then N'payment_id'
                    when N'reservations' then N'reservation_id'
                    when N'maintenance_records' then N'maintenance_id'
                    when N'products' then N'product_id'
                    else N'id'
                end
            ) + N' = @record_id and isdeleted = 0;';

        if @table_name not in (N'roles', N'users', N'membership_types', N'members', N'zones', N'computers',
                               N'peripherals', N'games', N'tariffs', N'sessions', N'session_games',
                               N'payments', N'reservations', N'maintenance_records', N'products')
            raiserror(N'unsupported table for soft delete.', 16, 1);

        exec sp_executesql @sql, N'@record_id int', @record_id = @record_id;

        insert into dbo.audit_log (table_name, record_id, action_type, new_values)
        values (@table_name, @record_id, N'soft_delete', N'isdeleted=1;isactive=0');

        commit transaction;
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        throw;
    end catch
end;
go

/* ============================================================
   database roles and permissions
   ============================================================ */

create role db_role_admin;
create role db_role_operator;
create role db_role_member;
create role db_role_guest;
go

-- admin: full access
grant select, insert, update, delete on schema::dbo to db_role_admin;
grant execute on schema::dbo to db_role_admin;

-- operator: operational crud, no role/user deletion
grant select, insert, update on dbo.members to db_role_operator;
grant select, insert, update on dbo.computers to db_role_operator;
grant select, insert, update on dbo.peripherals to db_role_operator;
grant select, insert, update on dbo.sessions to db_role_operator;
grant select, insert, update on dbo.session_games to db_role_operator;
grant select, insert, update on dbo.payments to db_role_operator;
grant select, insert, update on dbo.reservations to db_role_operator;
grant select, insert, update on dbo.maintenance_records to db_role_operator;
grant select, insert, update on dbo.products to db_role_operator;
grant select on dbo.games to db_role_operator;
grant select on dbo.zones to db_role_operator;
grant select on dbo.tariffs to db_role_operator;
grant select on dbo.membership_types to db_role_operator;
grant select on dbo.audit_log to db_role_operator;
grant select on dbo.vw_active_computers to db_role_operator;
grant select on dbo.vw_member_sessions_summary to db_role_operator;
grant select on dbo.vw_daily_revenue to db_role_operator;
grant select on dbo.vw_zone_occupancy to db_role_operator;
grant select on dbo.vw_maintenance_due to db_role_operator;
grant execute on dbo.sp_start_session to db_role_operator;
grant execute on dbo.sp_end_session to db_role_operator;
grant execute on dbo.sp_create_reservation to db_role_operator;
grant execute on dbo.sp_soft_delete to db_role_operator;
revoke delete on dbo.users from db_role_operator;
revoke delete on dbo.roles from db_role_operator;

-- member: read-only via views and own data patterns
grant select on dbo.vw_member_sessions_summary to db_role_member;
grant select on dbo.vw_active_computers to db_role_member;
grant select on dbo.vw_zone_occupancy to db_role_member;
grant select on dbo.games to db_role_member;
grant select on dbo.zones to db_role_member;
revoke insert, update, delete on schema::dbo from db_role_member;

-- guest: minimal read-only
grant select on dbo.vw_active_computers to db_role_guest;
grant select on dbo.vw_zone_occupancy to db_role_guest;
grant select on dbo.games to db_role_guest;
revoke insert, update, delete on schema::dbo from db_role_guest;
go

/* ============================================================
   seed data
   ============================================================ */

insert into dbo.roles (role_name, role_description) values
(N'administrator', N'full system access'),
(N'operator', N'daily club operations'),
(N'member', N'club member portal access'),
(N'guest', N'read-only public access');
go

insert into dbo.users (username, password_hash, email, full_name, role_id, hire_date, phone, last_login_at) values
(N'admin', N'hash_admin_001', N'admin@cyberarena.local', N'Alex Admin', 1, '2022-01-15', N'+1-555-0101', dateadd(day, -1, sysutcdatetime())),
(N'operator1', N'hash_op_001', N'op1@cyberarena.local', N'Maria Operator', 2, '2023-03-10', N'+1-555-0102', dateadd(hour, -5, sysutcdatetime())),
(N'operator2', N'hash_op_002', N'op2@cyberarena.local', N'John Operator', 2, '2023-06-20', N'+1-555-0103', dateadd(day, -2, sysutcdatetime())),
(N'operator3', N'hash_op_003', N'op3@cyberarena.local', N'Sara Operator', 2, '2024-01-05', N'+1-555-0104', null),
(N'supervisor', N'hash_sup_001', N'super@cyberarena.local', N'Kim Supervisor', 1, '2021-11-01', N'+1-555-0105', dateadd(day, -3, sysutcdatetime()));
go

insert into dbo.membership_types (type_name, discount_percent, monthly_fee, description, max_daily_hours, priority_booking) values
(N'standard', 0, 0, N'Pay-as-you-go membership', 8, 0),
(N'silver', 10, 29.99, N'10% discount and priority queue', 10, 0),
(N'gold', 20, 49.99, N'20% discount and weekend perks', 12, 1),
(N'vip', 30, 99.99, N'VIP lounge access and max discounts', 24, 1),
(N'student', 15, 19.99, N'Student discount with id verification', 6, 0);
go

insert into dbo.members (first_name, last_name, email, phone, birth_date, membership_type_id, loyalty_points, referral_code, notes, registration_date) values
(N'Ivan', N'Petrov', N'ivan.p@email.com', N'+7-900-111-0001', '1998-05-12', 1, 120, N'REF001', N'Regular weekend player', '2023-01-10'),
(N'Anna', N'Smirnova', N'anna.s@email.com', N'+7-900-111-0002', '2000-08-22', 3, 450, N'REF002', N'CS2 enthusiast', '2022-11-05'),
(N'Dmitry', N'Kozlov', N'dmitry.k@email.com', N'+7-900-111-0003', '1995-03-30', 2, 280, N'REF003', null, '2023-04-18'),
(N'Elena', N'Volkova', N'elena.v@email.com', N'+7-900-111-0004', '1999-12-01', 4, 890, N'REF004', N'VIP lounge regular', '2022-06-12'),
(N'Sergey', N'Orlov', N'sergey.o@email.com', N'+7-900-111-0005', '1997-07-19', 1, 75, N'REF005', null, '2024-02-01'),
(N'Olga', N'Lebedeva', N'olga.l@email.com', N'+7-900-111-0006', '2001-02-14', 5, 190, N'REF006', N'Student id verified', '2023-09-20'),
(N'Pavel', N'Nikolaev', N'pavel.n@email.com', N'+7-900-111-0007', '1994-10-08', 2, 310, N'REF007', null, '2023-05-15'),
(N'Maria', N'Fedorova', N'maria.f@email.com', N'+7-900-111-0008', '1996-06-25', 3, 520, N'REF008', N'Streaming setup user', '2022-12-30'),
(N'Artem', N'Sokolov', N'artem.s@email.com', N'+7-900-111-0009', '2002-01-03', 5, 95, N'REF009', null, '2024-03-10'),
(N'Victoria', N'Morozova', N'victoria.m@email.com', N'+7-900-111-0010', '1998-09-17', 1, 140, N'REF010', null, '2023-07-22'),
(N'Nikita', N'Belov', N'nikita.b@email.com', N'+7-900-111-0011', '1999-04-11', 2, 260, N'REF011', N'Dota 2 player', '2023-02-14'),
(N'Ksenia', N'Pavlova', N'ksenia.p@email.com', N'+7-900-111-0012', '2000-11-28', 4, 1020, N'REF012', N'Tournament participant', '2022-04-05'),
(N'Roman', N'Zaitsev', N'roman.z@email.com', N'+7-900-111-0013', '1993-08-07', 1, 60, N'REF013', null, '2024-01-18'),
(N'Daria', N'Kuznetsova', N'daria.k@email.com', N'+7-900-111-0014', '2001-05-20', 3, 480, N'REF014', null, '2023-08-08'),
(N'Maxim', N'Vasiliev', N'maxim.v@email.com', N'+7-900-111-0015', '1997-02-02', 2, 330, N'REF015', N'Night shift regular', '2023-10-25'),
(N'Yulia', N'Popova', N'yulia.p@email.com', N'+7-900-111-0016', '1998-12-12', 1, 110, N'REF016', null, '2023-11-30'),
(N'Andrey', N'Semenov', N'andrey.s@email.com', N'+7-900-111-0017', '1996-03-18', 5, 175, N'REF017', null, '2024-02-20'),
(N'Polina', N'Egorova', N'polina.e@email.com', N'+7-900-111-0018', '1999-07-09', 3, 390, N'REF018', N'Valorant team captain', '2023-06-01'),
(N'Kirill', N'Antonov', N'kirill.a@email.com', N'+7-900-111-0019', '1994-01-25', 4, 760, N'REF019', null, '2022-09-14'),
(N'Tatiana', N'Romanova', N'tatiana.r@email.com', N'+7-900-111-0020', '2000-10-30', 2, 220, N'REF020', null, '2023-12-05'),
(N'Vladimir', N'Grigoriev', N'vlad.g@email.com', N'+7-900-111-0021', '1995-06-16', 1, 85, N'REF021', null, '2024-03-01'),
(N'Svetlana', N'Chernova', N'svetlana.c@email.com', N'+7-900-111-0022', '1998-04-04', 3, 410, N'REF022', null, '2023-04-22'),
(N'Igor', N'Danilov', N'igor.d@email.com', N'+7-900-111-0023', '1997-11-11', 2, 295, N'REF023', null, '2023-05-30'),
(N'Alina', N'Karpova', N'alina.k@email.com', N'+7-900-111-0024', '2001-08-08', 5, 130, N'REF024', N'New member promo', '2024-04-10'),
(N'Stepan', N'Filippov', N'stepan.f@email.com', N'+7-900-111-0025', '1996-09-27', 1, 55, N'REF025', null, '2024-04-15'),
(N'Natalia', N'Borisova', N'natalia.b@email.com', N'+7-900-111-0026', '1999-02-19', 4, 940, N'REF026', N'Birthday party booking', '2022-07-07'),
(N'Oleg', N'Vinogradov', N'oleg.v@email.com', N'+7-900-111-0027', '1993-12-03', 2, 340, N'REF027', null, '2023-01-25'),
(N'Ekaterina', N'Frolova', N'ekaterina.f@email.com', N'+7-900-111-0028', '2000-06-06', 3, 500, N'REF028', null, '2023-03-12'),
(N'Anton', N'Gusev', N'anton.g@email.com', N'+7-900-111-0029', '1998-10-21', 1, 100, N'REF029', null, '2023-09-01'),
(N'Vera', N'Komarova', N'vera.k@email.com', N'+7-900-111-0030', '1997-05-05', 2, 270, N'REF030', N'Referred by Anna', '2023-10-10');
go

insert into dbo.zones (zone_name, floor_number, capacity, description, has_vr_support, is_smoking_allowed) values
(N'standard hall', 1, 20, N'Main gaming floor with mid-range pcs', 0, 0),
(N'pro zone', 1, 10, N'High-end rigs for competitive gaming', 0, 0),
(N'vip lounge', 2, 6, N'Private booths with premium equipment', 0, 0),
(N'vr arena', 2, 8, N'Virtual reality stations', 1, 0),
(N'console corner', 1, 4, N'Playstation and xbox setups', 0, 0);
go

insert into dbo.computers (zone_id, computer_name, cpu_model, gpu_model, ram_gb, storage_gb, status, asset_tag, last_maintenance_date, warranty_expiry, ip_address) values
(1, N'STD-PC-01', N'Intel i5-12400F', N'RTX 3060', 16, 512, N'available', N'CA-1001', '2024-01-15', '2026-01-15', N'192.168.1.101'),
(1, N'STD-PC-02', N'Intel i5-12400F', N'RTX 3060', 16, 512, N'available', N'CA-1002', '2024-02-10', '2026-02-10', N'192.168.1.102'),
(1, N'STD-PC-03', N'AMD Ryzen 5 5600', N'RTX 3060', 16, 512, N'in_use', N'CA-1003', '2024-03-01', '2026-03-01', N'192.168.1.103'),
(1, N'STD-PC-04', N'AMD Ryzen 5 5600', N'RTX 3060', 16, 512, N'available', N'CA-1004', '2024-01-20', '2026-01-20', N'192.168.1.104'),
(1, N'STD-PC-05', N'Intel i5-13400F', N'RTX 4060', 16, 1000, N'maintenance', N'CA-1005', '2023-11-01', '2025-11-01', N'192.168.1.105'),
(2, N'PRO-PC-01', N'Intel i7-13700K', N'RTX 4070', 32, 1000, N'available', N'CA-2001', '2024-04-01', '2026-04-01', N'192.168.2.101'),
(2, N'PRO-PC-02', N'Intel i7-13700K', N'RTX 4070', 32, 1000, N'in_use', N'CA-2002', '2024-04-15', '2026-04-15', N'192.168.2.102'),
(2, N'PRO-PC-03', N'AMD Ryzen 7 7800X3D', N'RTX 4070 Ti', 32, 2000, N'available', N'CA-2003', '2024-05-01', '2026-05-01', N'192.168.2.103'),
(2, N'PRO-PC-04', N'AMD Ryzen 7 7800X3D', N'RTX 4070 Ti', 32, 2000, N'available', N'CA-2004', '2024-05-10', '2026-05-10', N'192.168.2.104'),
(3, N'VIP-PC-01', N'Intel i9-14900K', N'RTX 4090', 64, 2000, N'available', N'CA-3001', '2024-06-01', '2027-06-01', N'192.168.3.101'),
(3, N'VIP-PC-02', N'Intel i9-14900K', N'RTX 4090', 64, 2000, N'in_use', N'CA-3002', '2024-06-01', '2027-06-01', N'192.168.3.102'),
(3, N'VIP-PC-03', N'AMD Ryzen 9 7950X', N'RTX 4090', 64, 4000, N'available', N'CA-3003', '2024-06-15', '2027-06-15', N'192.168.3.103'),
(4, N'VR-PC-01', N'Intel i7-13700K', N'RTX 4080', 32, 1000, N'available', N'CA-4001', '2024-03-20', '2026-03-20', N'192.168.4.101'),
(4, N'VR-PC-02', N'Intel i7-13700K', N'RTX 4080', 32, 1000, N'offline', N'CA-4002', '2023-09-01', '2025-09-01', N'192.168.4.102'),
(5, N'CON-PS5-01', N'AMD Zen 2', N'Integrated', 16, 825, N'available', N'CA-5001', null, '2025-12-01', N'192.168.5.101');
go

insert into dbo.peripherals (computer_id, peripheral_type, brand, model, serial_number, purchase_date, condition_notes) values
(1, N'monitor', N'Samsung', N'Odyssey G5 27', N'MON-001', '2023-01-10', N'Good'),
(1, N'keyboard', N'Logitech', N'G Pro X', N'KB-001', '2023-01-10', null),
(1, N'mouse', N'Logitech', N'G502 Hero', N'MS-001', '2023-01-10', null),
(2, N'monitor', N'AOC', N'24G2', N'MON-002', '2023-01-10', null),
(6, N'monitor', N'ASUS', N'ROG Swift 360Hz', N'MON-006', '2023-06-01', N'Premium'),
(6, N'headset', N'HyperX', N'Cloud II', N'HS-006', '2023-06-01', null),
(10, N'monitor', N'Samsung', N'Odysssey Neo G9', N'MON-010', '2024-01-01', N'Ultrawide VIP'),
(10, N'chair', N'Secretlab', N'Titan Evo', N'CH-010', '2024-01-01', null);
go

insert into dbo.games (title, genre, publisher, release_year, min_ram_gb, storage_required_gb, is_installed, esrb_rating) values
(N'Counter-Strike 2', N'FPS', N'Valve', 2023, 8, 85, 1, N'M'),
(N'Dota 2', N'MOBA', N'Valve', 2013, 8, 60, 1, N'T'),
(N'Valorant', N'FPS', N'Riot Games', 2020, 4, 23, 1, N'T'),
(N'League of Legends', N'MOBA', N'Riot Games', 2009, 4, 22, 1, N'T'),
(N'Fortnite', N'Battle Royale', N'Epic Games', 2017, 8, 90, 1, N'T'),
(N'Apex Legends', N'Battle Royale', N'EA', 2019, 8, 75, 1, N'T'),
(N'Call of Duty: Warzone', N'Battle Royale', N'Activision', 2020, 12, 125, 1, N'M'),
(N'Overwatch 2', N'FPS', N'Blizzard', 2022, 8, 50, 1, N'T'),
(N'Rainbow Six Siege', N'FPS', N'Ubisoft', 2015, 8, 85, 1, N'M'),
(N'Minecraft', N'Sandbox', N'Mojang', 2011, 4, 1, 1, N'E10'),
(N'GTA V', N'Action', N'Rockstar', 2013, 8, 110, 1, N'M'),
(N'Red Dead Redemption 2', N'Action', N'Rockstar', 2018, 12, 150, 1, N'M'),
(N'Cyberpunk 2077', N'RPG', N'CD Projekt', 2020, 12, 70, 1, N'M'),
(N'Elden Ring', N'RPG', N'Bandai Namco', 2022, 12, 60, 1, N'M'),
(N'Baldur''s Gate 3', N'RPG', N'Larian', 2023, 16, 150, 1, N'M'),
(N'FIFA 24', N'Sports', N'EA', 2023, 8, 100, 1, N'E'),
(N'The Finals', N'FPS', N'Embark', 2023, 12, 60, 1, N'T'),
(N'Helldivers 2', N'Shooter', N'Arrowhead', 2024, 16, 80, 1, N'M'),
(N'Rust', N'Survival', N'Facepunch', 2018, 16, 50, 0, N'M'),
(N'PUBG', N'Battle Royale', N'KRAFTON', 2017, 8, 70, 1, N'T');
go

insert into dbo.tariffs (zone_id, membership_type_id, hourly_rate, peak_hour_multiplier, valid_from, valid_to, description, weekend_multiplier) values
(1, 1, 3.00, 1.20, '2024-01-01', null, N'Standard hall base rate', 1.10),
(1, 2, 2.70, 1.15, '2024-01-01', null, N'Silver discount standard', 1.05),
(1, 3, 2.40, 1.10, '2024-01-01', null, N'Gold discount standard', 1.00),
(2, 1, 5.00, 1.30, '2024-01-01', null, N'Pro zone base rate', 1.15),
(2, 3, 4.00, 1.20, '2024-01-01', null, N'Gold pro zone', 1.10),
(3, 4, 8.00, 1.50, '2024-01-01', null, N'VIP lounge rate', 1.20),
(4, 1, 6.00, 1.40, '2024-01-01', null, N'VR arena base', 1.20),
(4, 2, 5.40, 1.30, '2024-01-01', null, N'Silver VR discount', 1.15),
(5, 1, 4.00, 1.25, '2024-01-01', null, N'Console corner', 1.10),
(1, 5, 2.55, 1.15, '2024-01-01', null, N'Student standard hall', 1.05);
go

-- sessions (mix of completed and active)
insert into dbo.sessions (member_id, computer_id, user_id, start_time, end_time, hourly_rate, discount_percent, total_amount, paused_minutes, notes, promo_code, status) values
(1, 3, 2, dateadd(hour, -3, sysutcdatetime()), null, 3.00, 0, null, 0, N'Weekend session', null, N'active'),
(2, 7, 2, dateadd(hour, -2, sysutcdatetime()), null, 5.00, 20, null, 5, N'Ranked match', N'GOLD20', N'active'),
(4, 11, 3, dateadd(hour, -1, sysutcdatetime()), null, 8.00, 30, null, 0, N'VIP streaming', null, N'active'),
(1, 1, 2, dateadd(day, -1, sysutcdatetime()), dateadd(day, -1, dateadd(hour, 2, sysutcdatetime())), 3.00, 0, 6.00, 0, null, null, N'completed'),
(2, 6, 2, dateadd(day, -2, sysutcdatetime()), dateadd(day, -2, dateadd(hour, 3, sysutcdatetime())), 5.00, 20, 12.00, 10, N'Long session', null, N'completed'),
(3, 2, 3, dateadd(day, -3, sysutcdatetime()), dateadd(day, -3, dateadd(hour, 1, sysutcdatetime())), 3.00, 10, 2.70, 0, null, null, N'completed'),
(5, 4, 2, dateadd(day, -4, sysutcdatetime()), dateadd(day, -4, dateadd(hour, 4, sysutcdatetime())), 3.00, 0, 12.00, 15, null, null, N'completed'),
(6, 8, 3, dateadd(day, -5, sysutcdatetime()), dateadd(day, -5, dateadd(hour, 2, sysutcdatetime())), 5.00, 15, 8.50, 0, N'Student night', N'STUD15', N'completed'),
(7, 9, 2, dateadd(day, -6, sysutcdatetime()), dateadd(day, -6, dateadd(hour, 1, sysutcdatetime())), 5.00, 10, 4.50, 0, null, null, N'completed'),
(8, 10, 3, dateadd(day, -7, sysutcdatetime()), dateadd(day, -7, dateadd(hour, 5, sysutcdatetime())), 8.00, 20, 32.00, 0, N'VIP marathon', null, N'completed'),
(9, 1, 2, dateadd(day, -8, sysutcdatetime()), dateadd(day, -8, dateadd(hour, 2, sysutcdatetime())), 3.00, 15, 5.10, 0, null, null, N'completed'),
(10, 3, 3, dateadd(day, -9, sysutcdatetime()), dateadd(day, -9, dateadd(hour, 3, sysutcdatetime())), 3.00, 0, 9.00, 5, null, null, N'completed'),
(11, 6, 2, dateadd(day, -10, sysutcdatetime()), dateadd(day, -10, dateadd(hour, 2, sysutcdatetime())), 5.00, 10, 9.00, 0, null, null, N'completed'),
(12, 11, 3, dateadd(day, -11, sysutcdatetime()), dateadd(day, -11, dateadd(hour, 4, sysutcdatetime())), 8.00, 30, 22.40, 0, N'Tournament prep', null, N'completed'),
(13, 2, 2, dateadd(day, -12, sysutcdatetime()), dateadd(day, -12, dateadd(hour, 1, sysutcdatetime())), 3.00, 0, 3.00, 0, null, null, N'completed'),
(14, 7, 3, dateadd(day, -13, sysutcdatetime()), dateadd(day, -13, dateadd(hour, 3, sysutcdatetime())), 5.00, 20, 12.00, 0, null, null, N'completed'),
(15, 4, 2, dateadd(day, -14, sysutcdatetime()), dateadd(day, -14, dateadd(hour, 6, sysutcdatetime())), 3.00, 10, 16.20, 20, N'Night owl', null, N'completed'),
(16, 8, 3, dateadd(day, -15, sysutcdatetime()), dateadd(day, -15, dateadd(hour, 2, sysutcdatetime())), 5.00, 0, 10.00, 0, null, null, N'completed'),
(17, 1, 2, dateadd(day, -16, sysutcdatetime()), dateadd(day, -16, dateadd(hour, 1, sysutcdatetime())), 3.00, 15, 2.55, 0, null, null, N'completed'),
(18, 9, 3, dateadd(day, -17, sysutcdatetime()), dateadd(day, -17, dateadd(hour, 2, sysutcdatetime())), 5.00, 20, 8.00, 0, N'Team practice', null, N'completed'),
(19, 10, 2, dateadd(day, -18, sysutcdatetime()), dateadd(day, -18, dateadd(hour, 3, sysutcdatetime())), 8.00, 30, 16.80, 0, null, null, N'completed'),
(20, 2, 3, dateadd(day, -19, sysutcdatetime()), dateadd(day, -19, dateadd(hour, 2, sysutcdatetime())), 3.00, 10, 5.40, 0, null, null, N'completed'),
(21, 6, 2, dateadd(day, -20, sysutcdatetime()), dateadd(day, -20, dateadd(hour, 1, sysutcdatetime())), 5.00, 0, 5.00, 0, null, null, N'completed'),
(22, 3, 3, dateadd(day, -21, sysutcdatetime()), dateadd(day, -21, dateadd(hour, 4, sysutcdatetime())), 3.00, 20, 9.60, 0, null, null, N'completed'),
(23, 7, 2, dateadd(day, -22, sysutcdatetime()), dateadd(day, -22, dateadd(hour, 2, sysutcdatetime())), 5.00, 10, 9.00, 0, null, null, N'completed'),
(24, 4, 3, dateadd(day, -23, sysutcdatetime()), dateadd(day, -23, dateadd(hour, 1, sysutcdatetime())), 3.00, 15, 2.55, 0, null, null, N'completed'),
(25, 8, 2, dateadd(day, -24, sysutcdatetime()), dateadd(day, -24, dateadd(hour, 3, sysutcdatetime())), 5.00, 0, 15.00, 0, null, null, N'completed'),
(26, 11, 3, dateadd(day, -25, sysutcdatetime()), dateadd(day, -25, dateadd(hour, 5, sysutcdatetime())), 8.00, 30, 28.00, 0, N'Birthday event', N'BDAYVIP', N'completed'),
(27, 1, 2, dateadd(day, -26, sysutcdatetime()), dateadd(day, -26, dateadd(hour, 2, sysutcdatetime())), 3.00, 10, 5.40, 0, null, null, N'completed'),
(28, 9, 3, dateadd(day, -27, sysutcdatetime()), dateadd(day, -27, dateadd(hour, 2, sysutcdatetime())), 5.00, 20, 8.00, 0, null, null, N'completed');
go

insert into dbo.session_games (session_id, game_id, play_duration_minutes) values
(4, 1, 90), (4, 3, 30),
(5, 1, 120), (5, 8, 45),
(6, 2, 60),
(7, 5, 180),
(8, 1, 90), (8, 17, 30),
(9, 3, 60),
(10, 11, 240), (10, 13, 60),
(11, 4, 100),
(12, 1, 150),
(13, 1, 90), (13, 9, 30),
(14, 1, 200),
(15, 10, 60),
(16, 3, 150),
(17, 2, 300),
(18, 6, 100),
(19, 4, 55),
(20, 1, 100), (20, 3, 20),
(21, 13, 120),
(22, 1, 90),
(23, 5, 60),
(24, 2, 180),
(25, 1, 120),
(26, 11, 200),
(27, 7, 90),
(28, 15, 100),
(29, 1, 110),
(30, 18, 80),
(31, 8, 90),
(32, 1, 100);
go

insert into dbo.payments (session_id, member_id, amount, payment_method, payment_date, transaction_reference, receipt_number) values
(4, 1, 6.00, N'cash', dateadd(day, -1, sysutcdatetime()), N'TXN-10001', N'RCP-20240101-4'),
(5, 2, 12.00, N'card', dateadd(day, -2, sysutcdatetime()), N'TXN-10002', N'RCP-20240102-5'),
(6, 3, 2.70, N'cash', dateadd(day, -3, sysutcdatetime()), N'TXN-10003', N'RCP-20240103-6'),
(7, 5, 12.00, N'card', dateadd(day, -4, sysutcdatetime()), N'TXN-10004', N'RCP-20240104-7'),
(8, 6, 8.50, N'mobile', dateadd(day, -5, sysutcdatetime()), N'TXN-10005', N'RCP-20240105-8'),
(9, 7, 4.50, N'cash', dateadd(day, -6, sysutcdatetime()), N'TXN-10006', N'RCP-20240106-9'),
(10, 8, 32.00, N'card', dateadd(day, -7, sysutcdatetime()), N'TXN-10007', N'RCP-20240107-10'),
(11, 9, 5.10, N'cash', dateadd(day, -8, sysutcdatetime()), N'TXN-10008', N'RCP-20240108-11'),
(12, 10, 9.00, N'card', dateadd(day, -9, sysutcdatetime()), N'TXN-10009', N'RCP-20240109-12'),
(13, 11, 9.00, N'cash', dateadd(day, -10, sysutcdatetime()), N'TXN-10010', N'RCP-20240110-13'),
(14, 12, 22.40, N'card', dateadd(day, -11, sysutcdatetime()), N'TXN-10011', N'RCP-20240111-14'),
(15, 13, 3.00, N'cash', dateadd(day, -12, sysutcdatetime()), N'TXN-10012', N'RCP-20240112-15'),
(16, 14, 12.00, N'mobile', dateadd(day, -13, sysutcdatetime()), N'TXN-10013', N'RCP-20240113-16'),
(17, 15, 16.20, N'card', dateadd(day, -14, sysutcdatetime()), N'TXN-10014', N'RCP-20240114-17'),
(18, 16, 10.00, N'cash', dateadd(day, -15, sysutcdatetime()), N'TXN-10015', N'RCP-20240115-18'),
(19, 17, 2.55, N'cash', dateadd(day, -16, sysutcdatetime()), N'TXN-10016', N'RCP-20240116-19'),
(20, 18, 8.00, N'card', dateadd(day, -17, sysutcdatetime()), N'TXN-10017', N'RCP-20240117-20'),
(21, 19, 16.80, N'card', dateadd(day, -18, sysutcdatetime()), N'TXN-10018', N'RCP-20240118-21'),
(22, 20, 5.40, N'cash', dateadd(day, -19, sysutcdatetime()), N'TXN-10019', N'RCP-20240119-22'),
(23, 21, 5.00, N'cash', dateadd(day, -20, sysutcdatetime()), N'TXN-10020', N'RCP-20240120-23'),
(24, 22, 9.60, N'mobile', dateadd(day, -21, sysutcdatetime()), N'TXN-10021', N'RCP-20240121-24'),
(25, 23, 9.00, N'card', dateadd(day, -22, sysutcdatetime()), N'TXN-10022', N'RCP-20240122-25'),
(26, 24, 2.55, N'cash', dateadd(day, -23, sysutcdatetime()), N'TXN-10023', N'RCP-20240123-26'),
(27, 25, 15.00, N'card', dateadd(day, -24, sysutcdatetime()), N'TXN-10024', N'RCP-20240124-27'),
(28, 26, 28.00, N'card', dateadd(day, -25, sysutcdatetime()), N'TXN-10025', N'RCP-20240125-28'),
(29, 27, 5.40, N'cash', dateadd(day, -26, sysutcdatetime()), N'TXN-10026', N'RCP-20240126-29'),
(30, 28, 8.00, N'mobile', dateadd(day, -27, sysutcdatetime()), N'TXN-10027', N'RCP-20240127-30');
go

insert into dbo.reservations (member_id, computer_id, zone_id, reservation_date, start_time, end_time, status, notes, confirmation_code) values
(2, 6, 2, cast(dateadd(day, 1, sysutcdatetime()) as date), '14:00', '17:00', N'confirmed', N'Ranked practice', N'CONF0001'),
(4, 10, 3, cast(dateadd(day, 1, sysutcdatetime()) as date), '18:00', '22:00', N'confirmed', N'VIP booth', N'CONF0002'),
(12, 7, 2, cast(dateadd(day, 2, sysutcdatetime()) as date), '10:00', '14:00', N'confirmed', N'Tournament scrim', N'CONF0003'),
(18, null, 2, cast(dateadd(day, 3, sysutcdatetime()) as date), '16:00', '20:00', N'pending', N'Team booking any pro pc', N'CONF0004'),
(26, 11, 3, cast(dateadd(day, 5, sysutcdatetime()) as date), '12:00', '18:00', N'confirmed', N'Birthday party extension', N'CONF0005'),
(1, 1, 1, cast(dateadd(day, 1, sysutcdatetime()) as date), '09:00', '11:00', N'confirmed', null, N'CONF0006'),
(3, 2, 1, cast(dateadd(day, 2, sysutcdatetime()) as date), '15:00', '18:00', N'confirmed', null, N'CONF0007'),
(5, 4, 1, cast(dateadd(day, 2, sysutcdatetime()) as date), '20:00', '23:00', N'pending', N'Late night', N'CONF0008'),
(8, 9, 2, cast(dateadd(day, 4, sysutcdatetime()) as date), '11:00', '13:00', N'confirmed', null, N'CONF0009'),
(15, 8, 2, cast(dateadd(day, 3, sysutcdatetime()) as date), '22:00', '02:00', N'confirmed', N'Overnight session', N'CONF0010');
go

insert into dbo.maintenance_records (computer_id, user_id, maintenance_type, description, cost, maintenance_date, next_scheduled_date, vendor_name) values
(5, 2, N'repair', N'Replaced faulty PSU', 85.00, '2024-03-01', '2024-06-01', N'TechService LLC'),
(14, 3, N'inspection', N'VR headset calibration issue', 0, '2024-02-15', '2024-05-15', null),
(1, 2, N'cleaning', N'Deep clean and thermal paste', 25.00, '2024-01-15', '2024-04-15', N'In-house'),
(6, 2, N'upgrade', N'Added 32GB RAM kit', 120.00, '2024-04-01', null, N'Hardware Pro'),
(10, 3, N'inspection', N'VIP station quarterly check', 0, '2024-06-01', '2024-09-01', null),
(3, 2, N'cleaning', N'Keyboard replacement and dust removal', 35.00, '2024-03-01', '2024-06-01', N'In-house'),
(7, 3, N'repair', N'GPU driver issues resolved', 0, '2024-04-15', null, null),
(13, 2, N'upgrade', N'Installed latest VR firmware', 50.00, '2024-03-20', '2024-06-20', N'VR Tech');
go

insert into dbo.products (product_name, category, unit_price, stock_quantity, reorder_level, supplier_name, barcode) values
(N'Coca-Cola 0.5L', N'beverages', 2.50, 120, 30, N'BeverageCo', N'4600000000001'),
(N'Red Bull 250ml', N'beverages', 3.50, 80, 20, N'BeverageCo', N'4600000000002'),
(N'Doritos Nacho', N'snacks', 2.00, 60, 15, N'SnackWorld', N'4600000000003'),
(N'Pringles Original', N'snacks', 2.80, 45, 10, N'SnackWorld', N'4600000000004'),
(N'Energy Bar', N'snacks', 1.80, 90, 20, N'HealthSnacks', N'4600000000005'),
(N'Bottled Water 0.5L', N'beverages', 1.00, 200, 50, N'BeverageCo', N'4600000000006'),
(N'Hot Dog', N'food', 3.50, 0, 0, N'Kitchen', N'4600000000007'),
(N'Instant Noodles', N'food', 2.20, 55, 15, N'Kitchen', N'4600000000008'),
(N'Mouse Pad XL', N'accessories', 8.00, 25, 5, N'GamingGear', N'4600000000009'),
(N'USB Flash Drive 32GB', N'accessories', 6.00, 15, 5, N'TechStore', N'4600000000010');
go

print N'computer_club_db deployed successfully.';
go

const std = @import("std");
const builtin = @import("builtin");
const sqlite2pg = @import("sqlite2pg");
const sqlite = @import("sqlite");
const pg = @import("pg");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer {
        const leaked = gpa.deinit();
        if (leaked == .leak) {
            std.debug.print("⚠️  检测到内存泄漏！\n", .{});
        }
    }
    const allocator = if (builtin.mode == .Debug) gpa.allocator() else std.heap.c_allocator;

    std.debug.print("正在初始化SQLite数据库...\n", .{});
    var db = try sqlite.Db.init(.{
        .mode = sqlite.Db.Mode{ .File = "./mevlog-sqlite-v4.db" },
        .open_flags = .{
            .write = false,
            .create = false,
        },
        .threading_mode = .MultiThread,
    });
    std.debug.print("SQLite DB initialized: {}\n", .{db});

    std.debug.print("正在连接PostgreSQL...\n", .{});
    var pool = try pg.Pool.init(allocator, .{ .size = 5, .connect = .{
        .port = 5432,
        .host = "127.0.0.1",
    }, .auth = .{
        .username = "ethereum",
        .database = "postgres",
        .password = "ethereum",
        .timeout = 10_000,
    } });
    defer pool.deinit();
    std.debug.print("PostgreSQL连接成功！\n", .{});

    // 迁移events表
    std.debug.print("开始迁移events表...\n", .{});
    try migrateEvents(&db, pool, allocator);

    // 迁移methods表
    std.debug.print("开始迁移methods表...\n", .{});
    try migrateMethods(&db, pool, allocator);

    // 迁移chains表
    std.debug.print("开始迁移chains表...\n", .{});
    try migrateChains(&db, pool, allocator);

    std.debug.print("数据迁移完成！\n", .{});
}

fn migrateEvents(sqlite_db: *sqlite.Db, pg_pool: *pg.Pool, allocator: std.mem.Allocator) !void {
    // 首先清空PostgreSQL中的events表
    var clear_result = try pg_pool.query("DELETE FROM events", .{});
    defer clear_result.deinit();
    try clear_result.drain();

    // 从SQLite读取events数据
    var stmt = try sqlite_db.prepare("SELECT signature_hash, signature FROM events");
    defer stmt.deinit();

    // 定义行结构
    const EventRow = struct {
        signature_hash: []const u8,
        signature: []const u8,
    };

    var iter = try stmt.iteratorAlloc(EventRow, allocator, .{});
    var count: u32 = 0;

    while (true) {
        var arena = std.heap.ArenaAllocator.init(allocator);
        defer arena.deinit();

        const row = (try iter.nextAlloc(arena.allocator(), .{})) orelse break;

        // 插入到PostgreSQL
        var insert_result = try pg_pool.query("INSERT INTO events (signature_hash, signature) VALUES ($1, $2)", .{ row.signature_hash, row.signature });
        defer insert_result.deinit();
        try insert_result.drain();

        count += 1;
        if (count % 1000 == 0) {
            std.debug.print("已迁移 {} 条events记录\n", .{count});
        }
    }
    std.debug.print("events表迁移完成，共 {} 条记录\n", .{count});
}

fn migrateMethods(sqlite_db: *sqlite.Db, pg_pool: *pg.Pool, allocator: std.mem.Allocator) !void {
    // 首先清空PostgreSQL中的methods表
    var clear_result = try pg_pool.query("DELETE FROM methods", .{});
    defer clear_result.deinit();
    try clear_result.drain();

    // 从SQLite读取methods数据
    var stmt = try sqlite_db.prepare("SELECT signature_hash, signature FROM methods");
    defer stmt.deinit();

    // 定义行结构
    const MethodRow = struct {
        signature_hash: []const u8,
        signature: []const u8,
    };

    var iter = try stmt.iteratorAlloc(MethodRow, allocator, .{});
    var count: u32 = 0;

    while (true) {
        var arena = std.heap.ArenaAllocator.init(allocator);
        defer arena.deinit();

        const row = (try iter.nextAlloc(arena.allocator(), .{})) orelse break;

        // 插入到PostgreSQL
        var insert_result = try pg_pool.query("INSERT INTO methods (signature_hash, signature) VALUES ($1, $2)", .{ row.signature_hash, row.signature });
        defer insert_result.deinit();
        try insert_result.drain();

        count += 1;
        if (count % 1000 == 0) {
            std.debug.print("已迁移 {} 条methods记录\n", .{count});
        }
    }
    std.debug.print("methods表迁移完成，共 {} 条记录\n", .{count});
}

fn migrateChains(sqlite_db: *sqlite.Db, pg_pool: *pg.Pool, allocator: std.mem.Allocator) !void {
    // 首先清空PostgreSQL中的chains表
    var clear_result = try pg_pool.query("DELETE FROM chains", .{});
    defer clear_result.deinit();
    try clear_result.drain();

    // 从SQLite读取chains数据
    var stmt = try sqlite_db.prepare("SELECT id, name, explorer_url, currency_symbol, chainlink_oracle, uniswap_v2_pool FROM chains");
    defer stmt.deinit();

    // 定义行结构
    const ChainRow = struct {
        id: i64,
        name: []const u8,
        explorer_url: ?[]const u8,
        currency_symbol: []const u8,
        chainlink_oracle: ?[]const u8,
        uniswap_v2_pool: ?[]const u8,
    };

    var iter = try stmt.iteratorAlloc(ChainRow, allocator, .{});
    var count: u32 = 0;

    while (true) {
        var arena = std.heap.ArenaAllocator.init(allocator);
        defer arena.deinit();

        const row = (try iter.nextAlloc(arena.allocator(), .{})) orelse break;

        // 插入到PostgreSQL
        var insert_result = try pg_pool.query("INSERT INTO chains (id, name, explorer_url, currency_symbol, chainlink_oracle, uniswap_v2_pool) VALUES ($1, $2, $3, $4, $5, $6)", .{ row.id, row.name, row.explorer_url, row.currency_symbol, row.chainlink_oracle, row.uniswap_v2_pool });
        defer insert_result.deinit();
        try insert_result.drain();

        count += 1;
        if (count % 100 == 0) {
            std.debug.print("已迁移 {} 条chains记录\n", .{count});
        }
    }
    std.debug.print("chains表迁移完成，共 {} 条记录\n", .{count});
}

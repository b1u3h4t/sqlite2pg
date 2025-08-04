# SQLite2PG - SQLite to PostgreSQL Migration Tool

A high-performance data migration tool written in Zig that migrates data from SQLite databases to PostgreSQL.

## Features

- 🚀 **High Performance**: Built with Zig for optimal performance
- 📊 **Large Dataset Support**: Successfully handles millions of records
- 🔄 **Batch Processing**: Progress monitoring with configurable batch sizes
- 🛡️ **Type Safety**: Leverages Zig's compile-time type safety
- 💾 **Memory Efficient**: Proper resource management and memory allocation
- 🔧 **Configurable**: Easy to modify for different database schemas

## Supported Data Types

| SQLite Type | PostgreSQL Type |
| ----------- | --------------- |
| BLOB        | BYTEA           |
| TEXT        | TEXT            |
| INTEGER     | BIGINT          |
| NULL        | NULL            |

## Prerequisites

- [Zig 0.14.1](https://ziglang.org/download/) (managed via zvm)
- PostgreSQL server running
- SQLite database file

## Installation

```bash
# Clone the repository
git clone https://github.com/b1u3h4t/sqlite2pg.git
cd sqlite2pg

# Build the project
zvm run 0.14.1 build
```

## Usage

### 1. Setup your databases

**SQLite Database**: Place your SQLite database file in the project root as `mevlog-sqlite-v4.db`

**PostgreSQL Setup**: Ensure PostgreSQL is running with the following configuration:

- Host: 127.0.0.1
- Port: 5432
- Username: ethereum
- Database: postgres
- Password: ethereum

### 2. View table structures

**SQLite table structure:**

```bash
sqlite3 mevlog-sqlite-v4.db ".schema"
```

**PostgreSQL table structure:**

```bash
# Connect to PostgreSQL
psql -h 127.0.0.1 -U ethereum -d postgres

# View all tables
\dt

# View specific table structure
\d events
\d methods
\d chains
```

### 3. Run the migration

```bash
# Run with zvm
zvm run 0.14.1 build run

# Or use the built binary
./zig-out/bin/sqlite2pg
```

## Database Schema

### Events Table

```sql
-- SQLite
CREATE TABLE events (
    signature_hash BLOB NOT NULL,
    signature TEXT NOT NULL
);

-- PostgreSQL
CREATE TABLE events (
    signature_hash BYTEA NOT NULL,
    signature TEXT NOT NULL
);
```

### Methods Table

```sql
-- SQLite
CREATE TABLE methods (
    signature_hash BLOB NOT NULL,
    signature TEXT NOT NULL
);

-- PostgreSQL
CREATE TABLE methods (
    signature_hash BYTEA NOT NULL,
    signature TEXT NOT NULL
);
```

### Chains Table

```sql
-- SQLite
CREATE TABLE chains (
    id BIGINT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    explorer_url TEXT,
    currency_symbol TEXT NOT NULL,
    chainlink_oracle TEXT,
    uniswap_v2_pool TEXT
);

-- PostgreSQL
CREATE TABLE chains (
    id BIGINT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    explorer_url TEXT,
    currency_symbol TEXT NOT NULL,
    chainlink_oracle TEXT,
    uniswap_v2_pool TEXT
);
```

## Performance

Successfully tested with:

- **Events**: 891,238 records
- **Methods**: 2,716,503 records
- **Chains**: 2,355 records

Total migration time varies based on hardware and network configuration.

## Data Source

The example SQLite database `mevlog-sqlite-v4.db` can be downloaded from:
https://github.com/pawurb/mevlog-rs/releases/download/sqlite-db-release/mevlog-sqlite-v4.db

_Note: This file is not included in the repository due to its size._

## Database Commands Reference

### SQLite Commands

```bash
# View database schema
sqlite3 mevlog-sqlite-v4.db ".schema"

# Count records in tables
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM events;"
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM methods;"
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM chains;"

# View sample data
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM events LIMIT 5;"
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM methods LIMIT 5;"
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM chains LIMIT 5;"
```

### PostgreSQL Commands

```bash
# Connect to database
psql -h 127.0.0.1 -U ethereum -d postgres

# Inside psql:
# List all tables
\dt

# Describe table structure
\d events
\d methods
\d chains

# Count records
SELECT COUNT(*) FROM events;
SELECT COUNT(*) FROM methods;
SELECT COUNT(*) FROM chains;

# View sample data
SELECT * FROM events LIMIT 5;
SELECT * FROM methods LIMIT 5;
SELECT * FROM chains LIMIT 5;
```

## Configuration

To modify database connection settings, edit the connection parameters in `src/main.zig`:

```zig
var pool = try pg.Pool.init(allocator, .{
    .size = 5,
    .connect = .{
        .port = 5432,
        .host = "127.0.0.1",
    },
    .auth = .{
        .username = "ethereum",
        .database = "postgres",
        .password = "ethereum",
        .timeout = 10_000,
    }
});
```

## Building from Source

```bash
# Ensure you have Zig 0.14.1
zvm install 0.14.1
zvm use 0.14.1

# Build the project
zig build

# Run tests (if available)
zig build test

# Build optimized release
zig build -Doptimize=ReleaseFast
```

## Dependencies

- [Zig SQLite](https://github.com/vrischmann/zig-sqlite) - SQLite bindings for Zig
- [Zig PostgreSQL](https://github.com/karlseguin/pg.zig) - PostgreSQL client for Zig

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

[MIT License](LICENSE)

## Troubleshooting

### Common Issues

**Connection refused**: Ensure PostgreSQL is running and accepting connections on the specified host and port.

**Permission denied**: Verify the PostgreSQL user has the necessary permissions to create tables and insert data.

**Out of memory**: For very large datasets, consider implementing streaming or chunked processing.

**Type conversion errors**: Ensure the source SQLite data types are compatible with the target PostgreSQL schema.

### Debug Mode

To run with debug information:

```bash
zvm run 0.14.1 build run -Doptimize=Debug
```

## Author

Created with ❤️ using Zig

## Acknowledgments

- Thanks to the Zig community for the excellent language and ecosystem
- Database sample courtesy of [mevlog-rs](https://github.com/pawurb/mevlog-rs)

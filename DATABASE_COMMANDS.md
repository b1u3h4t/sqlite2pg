# 数据库命令参考

## SQLite3 表结构查看命令

### 查看完整数据库架构
```bash
sqlite3 mevlog-sqlite-v4.db ".schema"
```

### 查看特定表结构
```bash
sqlite3 mevlog-sqlite-v4.db ".schema events"
sqlite3 mevlog-sqlite-v4.db ".schema methods"  
sqlite3 mevlog-sqlite-v4.db ".schema chains"
```

### 查看表信息
```bash
sqlite3 mevlog-sqlite-v4.db ".tables"
sqlite3 mevlog-sqlite-v4.db ".indices"
```

### 统计表记录数
```bash
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM events;"
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM methods;"
sqlite3 mevlog-sqlite-v4.db "SELECT COUNT(*) FROM chains;"
```

### 查看示例数据
```bash
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM events LIMIT 5;"
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM methods LIMIT 5;"
sqlite3 mevlog-sqlite-v4.db "SELECT * FROM chains LIMIT 5;"
```

## PostgreSQL 表结构查看命令

### 连接数据库
```bash
psql -h 127.0.0.1 -U ethereum -d postgres
# 或者使用密码环境变量
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres
```

### 在psql中查看表结构
```sql
-- 列出所有表
\dt

-- 查看特定表结构  
\d events
\d methods
\d chains

-- 查看表的详细信息
\d+ events
\d+ methods
\d+ chains

-- 列出所有索引
\di

-- 退出psql
\q
```

### 直接执行SQL命令
```bash
# 统计记录数
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT COUNT(*) FROM events;"
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT COUNT(*) FROM methods;"
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT COUNT(*) FROM chains;"

# 查看示例数据
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT * FROM events LIMIT 5;"
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT * FROM methods LIMIT 5;"
PGPASSWORD=ethereum psql -h 127.0.0.1 -U ethereum -d postgres -c "SELECT * FROM chains LIMIT 5;"
```

## 完整的表结构对比

### Events表
**SQLite:**
```sql
CREATE TABLE events (
    signature_hash BLOB NOT NULL,
    signature TEXT NOT NULL
);
CREATE INDEX events_signature_hash_index ON events (signature_hash);
```

**PostgreSQL:**
```sql
CREATE TABLE events (
    signature_hash BYTEA NOT NULL,
    signature TEXT NOT NULL
);
CREATE INDEX events_signature_hash_index ON events (signature_hash);
```

### Methods表
**SQLite:**
```sql
CREATE TABLE methods (
    signature_hash BLOB NOT NULL,
    signature TEXT NOT NULL
);
CREATE INDEX methods_signature_hash_index ON methods (signature_hash);
```

**PostgreSQL:**
```sql
CREATE TABLE methods (
    signature_hash BYTEA NOT NULL,
    signature TEXT NOT NULL
);
CREATE INDEX methods_signature_hash_index ON methods (signature_hash);
```

### Chains表
**SQLite:**
```sql
CREATE TABLE chains (
    id BIGINT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    explorer_url TEXT,
    currency_symbol TEXT NOT NULL,
    chainlink_oracle TEXT,
    uniswap_v2_pool TEXT
);
```

**PostgreSQL:**
```sql
CREATE TABLE chains (
    id BIGINT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    explorer_url TEXT,
    currency_symbol TEXT NOT NULL,
    chainlink_oracle TEXT,
    uniswap_v2_pool TEXT
);
```

## 迁移统计信息

成功迁移的记录数量：
- **events**: 891,238 条记录
- **methods**: 2,716,503 条记录
- **chains**: 2,355 条记录

总计：3,610,096 条记录成功迁移

## 数据来源

SQLite数据库文件来源：
https://github.com/pawurb/mevlog-rs/releases/download/sqlite-db-release/mevlog-sqlite-v4.db

*注意：由于文件较大，此文件不包含在代码仓库中，需要单独下载。*

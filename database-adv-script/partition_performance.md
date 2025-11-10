## Partitioning Implementation for bookings (range by start_date)

This document shows how to implement range partitioning for the `bookings` table by `start_date`, includes SQL for creating partitions, test queries (use `EXPLAIN ANALYZE` to measure), and operational notes for maintenance and monitoring.

### Why partition bookings?
- Partitioning by `start_date` reduces scan size for date-range queries and improves maintenance (vacuuming, archiving) when data is large. Typical benefits:
  - Partition pruning for date range queries
  - Faster aggregate queries on limited time windows
  - Easier archive/ drop of old partitions

---

### Create the partitioned table
The example below drops any existing `bookings` table and recreates it partitioned by the `start_date` column.

```sql
-- First, drop existing bookings table (if it exists)
DROP TABLE IF EXISTS bookings CASCADE;

-- Create the partitioned bookings table
CREATE TABLE bookings (
	booking_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
	property_id UUID NOT NULL,
	user_id UUID NOT NULL,
	start_date DATE NOT NULL,
	end_date DATE NOT NULL,
	total_price DECIMAL(10,2) NOT NULL CHECK (total_price >= 0),
	status VARCHAR(15) NOT NULL CHECK (status IN ('pending', 'confirmed', 'canceled')),
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) PARTITION BY RANGE (start_date);

-- Create partitions by year
CREATE TABLE bookings_2023 PARTITION OF bookings
	FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');

CREATE TABLE bookings_2024 PARTITION OF bookings
	FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE bookings_2025 PARTITION OF bookings
	FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

-- Add foreign key constraints
ALTER TABLE bookings 
	ADD CONSTRAINT fk_booking_property
	FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE;

ALTER TABLE bookings 
	ADD CONSTRAINT fk_booking_user
	FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE;

-- Create indexes on partitioned table (these create indexes on the parent which PG will propagate to partitions)
CREATE INDEX idx_bookings_property_id ON bookings(property_id);
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
CREATE INDEX idx_bookings_start_date ON bookings(start_date);
```

> Note: In PostgreSQL, indexes created on the parent table are not automatically created on existing partitions prior to PG 14; newer versions propagate some index types. Verify your PostgreSQL version and consider creating indexes on individual partitions if necessary.

---

### Test queries (use EXPLAIN ANALYZE)
Add `EXPLAIN ANALYZE` before each query to capture execution time and which partitions were scanned.

```sql
-- Query 1: Find all bookings for a specific date range
EXPLAIN ANALYZE
SELECT b.*, p.name as property_name, u.email as guest_email
FROM bookings b
JOIN properties p ON b.property_id = p.property_id
JOIN users u ON b.user_id = u.user_id
WHERE b.start_date BETWEEN '2024-01-01' AND '2024-12-31';

-- Query 2: Count bookings by month for 2024
EXPLAIN ANALYZE
SELECT 
	DATE_TRUNC('month', start_date) as booking_month,
	COUNT(*) as booking_count
FROM bookings
WHERE start_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY DATE_TRUNC('month', start_date)
ORDER BY booking_month;
```

When you run these with representative data, `EXPLAIN ANALYZE` should show that only the 2024 partition(s) are scanned (partition pruning) rather than the whole set.

---

### Performance analysis and notes

Benefits of this partitioning strategy:

1. Partition Pruning: Queries with `start_date` predicates will only scan relevant partitions.
2. Improved query performance for date-range queries because fewer rows/pages are scanned.
3. Maintenance: You can drop/archive old partitions quickly without affecting recent data.
4. Parallelism: PostgreSQL can execute partitions in parallel for some workloads.
5. Vacuum and bloat control become easier at partition level.

Caveats and considerations:
- Small partitions can harm planner estimates and parallelism; choose partition ranges based on data volume and query patterns.
- Global indexes across partitions are not supported in older PG versions—plan index strategies accordingly.
- Constraints and foreign keys must be added carefully; parent-level foreign keys are supported but behavior differs across versions.

---

### Maintenance and archival workflow
- To archive old data: create an archive table or export the partition contents, then `DROP TABLE` the old partition (this is fast).
- To add future partitions: create a new partition for the next year or month depending on your partitioning granularity.

Example: add 2026 partition

```sql
CREATE TABLE bookings_2026 PARTITION OF bookings
	FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
```

To move rows from parent into a new partition (if using default partitioning behavior this is automatic on INSERT, but for existing data you may need to INSERT INTO ... SELECT or use `ALTER TABLE ... ATTACH PARTITION` after moving data).

---

### Monitoring partition usage
Use PostgreSQL statistics and catalog views to inspect partition sizes and usage. Example queries:

```sql
-- Show partition sizes
SELECT
  relname AS partition_name,
  pg_size_pretty(pg_total_relation_size(relid)) AS total_size
FROM pg_catalog.pg_statio_user_tables
WHERE relname LIKE 'bookings_%'
ORDER BY pg_total_relation_size(relid) DESC;

-- Show number of rows per partition (approximate)
SELECT
  inhrelid::regclass AS partition,
  inhparent::regclass AS parent
FROM pg_inherits
WHERE inhparent = 'bookings'::regclass;

-- Example monitoring note (PG does not have pg_stat_partition_operations by default)
-- Use pg_stat_all_tables, pg_class and pg_partitioned_table for details per PG version
```

If your PostgreSQL distribution provides partition-operation stats or extensions, use those for deeper metrics.

---

### How to measure improvements (quick steps)
1. Load representative data into the partitioned table (and into a non-partitioned sibling for baseline, if you want a direct comparison).
2. Run `EXPLAIN ANALYZE` for typical queries (date range, aggregates) and compare total execution time and number of heap blocks read.
3. Check which partitions were scanned in the `EXPLAIN` output (look for `->  Seq Scan on bookings_2024` etc.).

In `psql` you can run:

```bash
# run an explain analyze
psql -d yourdb -c "EXPLAIN ANALYZE SELECT ..."
```

---

### Final notes
- The example here uses yearly partitions. If you have very high insertion volume or hot partitions, consider monthly partitions instead.
- Always test partitioning on a copy of production data to validate planner behavior before applying to production.

If you want, I can also:
- Add a small SQL script to create monthly partitions for a given range of months.
- Add a sample dataset generator and a short benchmark script to run the EXPLAINs and collect results.



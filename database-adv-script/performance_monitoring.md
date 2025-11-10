# Database Performance Monitoring and Optimization Guide

This guide demonstrates how to monitor PostgreSQL database performance, identify bottlenecks, and implement optimizations for the Airbnb clone database.

## 1. Query Performance Analysis Tools

### Using EXPLAIN ANALYZE
The primary tool for query analysis in PostgreSQL is `EXPLAIN ANALYZE`. Here's how to use it effectively:

```sql
-- Basic EXPLAIN ANALYZE syntax
EXPLAIN ANALYZE query;

-- Example: Analyzing a common booking search query
EXPLAIN ANALYZE
SELECT b.booking_id, p.name as property_name, u.email as guest_email,
       b.start_date, b.end_date, b.total_price
FROM bookings b
JOIN properties p ON b.property_id = p.property_id
JOIN users u ON b.user_id = u.user_id
WHERE b.start_date BETWEEN '2024-01-01' AND '2024-12-31'
  AND p.price_per_night BETWEEN 100 AND 300;
```

### Key Metrics to Monitor

1. Query Planning Time
```sql
-- Get planning statistics
EXPLAIN (ANALYZE, TIMING)
SELECT COUNT(*) FROM bookings 
WHERE created_at >= CURRENT_DATE - INTERVAL '30 days';
```

2. Execution Time
```sql
-- Monitor execution time for specific operations
EXPLAIN (ANALYZE, BUFFERS)
SELECT property_id, AVG(total_price) as avg_price
FROM bookings
GROUP BY property_id
HAVING COUNT(*) > 10;
```

3. Buffer Usage
```sql
-- Check buffer hits vs. reads
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM properties
WHERE price_per_night < 200
  AND location LIKE '%New York%';
```

## 2. Common Bottlenecks and Solutions

### 1. Sequential Scans on Large Tables

Problem Query:
```sql
EXPLAIN ANALYZE
SELECT * FROM bookings
WHERE total_price > 1000;
```

Solution - Add an Index:
```sql
CREATE INDEX idx_bookings_total_price 
ON bookings(total_price);
```

### 2. Inefficient Joins

Problem Query:
```sql
EXPLAIN ANALYZE
SELECT u.email, COUNT(b.booking_id) as booking_count
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
GROUP BY u.email;
```

Solution - Ensure proper indexes:
```sql
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
ANALYZE users;
ANALYZE bookings;
```

### 3. Slow Aggregations

Problem Query:
```sql
EXPLAIN ANALYZE
SELECT property_id, 
       DATE_TRUNC('month', start_date) as month,
       COUNT(*) as bookings_per_month
FROM bookings
GROUP BY property_id, DATE_TRUNC('month', start_date);
```

Solution - Consider materialized view:
```sql
CREATE MATERIALIZED VIEW booking_monthly_stats AS
SELECT property_id, 
       DATE_TRUNC('month', start_date) as month,
       COUNT(*) as bookings_per_month
FROM bookings
GROUP BY property_id, DATE_TRUNC('month', start_date);

CREATE INDEX idx_booking_stats_property_month 
ON booking_monthly_stats(property_id, month);
```

## 3. Monitoring Tools and Commands

### Regular Statistics Collection
```sql
-- Update table statistics
ANALYZE bookings;
ANALYZE properties;
ANALYZE users;

-- Monitor table and index sizes
SELECT 
    relname as table_name,
    pg_size_pretty(pg_total_relation_size(relid)) as total_size,
    pg_size_pretty(pg_relation_size(relid)) as table_size,
    pg_size_pretty(pg_total_relation_size(relid) - pg_relation_size(relid)) 
        as index_size
FROM pg_catalog.pg_statio_user_tables
ORDER BY pg_total_relation_size(relid) DESC;
```

### Query Performance Statistics
```sql
-- Monitor slow queries
SELECT pid, age(clock_timestamp(), query_start), usename, query 
FROM pg_stat_activity 
WHERE query != '<IDLE>' 
  AND query NOT ILIKE '%pg_stat_activity%' 
ORDER BY query_start desc;

-- Check index usage
SELECT 
    schemaname || '.' || relname as table_name,
    indexrelname as index_name,
    idx_scan as index_scans,
    idx_tup_read as tuples_read,
    idx_tup_fetch as tuples_fetched
FROM pg_stat_user_indexes 
ORDER BY idx_scan DESC;
```

### Cache Hit Ratios
```sql
-- Check buffer cache hit ratio
SELECT 
    sum(heap_blks_read) as heap_read,
    sum(heap_blks_hit)  as heap_hit,
    sum(heap_blks_hit) / (sum(heap_blks_hit) + sum(heap_blks_read))::float 
        as cache_hit_ratio
FROM pg_statio_user_tables;
```

## 4. Implementation and Results

Here's an example of performance improvement after implementing the suggested optimizations:

Original Query (no indexes):
```sql
EXPLAIN ANALYZE
SELECT b.*, p.name, u.email
FROM bookings b
JOIN properties p ON b.property_id = p.property_id
JOIN users u ON b.user_id = u.user_id
WHERE b.start_date BETWEEN '2024-01-01' AND '2024-12-31';
-- Execution Time: ~500ms
```

After adding indexes and optimizing:
```sql
CREATE INDEX idx_bookings_start_date ON bookings(start_date);
CREATE INDEX idx_bookings_property_user ON bookings(property_id, user_id);

EXPLAIN ANALYZE
SELECT b.*, p.name, u.email
FROM bookings b
JOIN properties p ON b.property_id = p.property_id
JOIN users u ON b.user_id = u.user_id
WHERE b.start_date BETWEEN '2024-01-01' AND '2024-12-31';
-- Execution Time: ~50ms
```

## 5. Ongoing Monitoring Best Practices

1. Schedule regular ANALYZE operations
```sql
-- Add to your maintenance schedule
ANALYZE VERBOSE;
```

2. Monitor table bloat
```sql
WITH constants AS (
  SELECT current_setting('block_size')::numeric AS bs
), bloat_info AS (
  SELECT
    schemaname, tablename, bs,
    CEIL((cc.reltuples*((datahdr+ma-
      (CASE WHEN datahdr%ma=0 THEN ma ELSE datahdr%ma END))+nullhdr2+4)/bs)) AS otta
  FROM constants
  -- Add your bloat calculation query here
)
SELECT * FROM bloat_info WHERE bloat_ratio > 1.2;
```

3. Set up regular index maintenance
```sql
-- Rebuild indexes with high fragmentation
REINDEX TABLE bookings;
REINDEX TABLE properties;
```

## Recommendations

1. Monitor query performance daily using pg_stat_statements
2. Review and update table statistics weekly
3. Check index usage monthly and remove unused indexes
4. Implement partitioning for large tables (see partitioning.sql)
5. Consider using connection pooling (e.g., pgBouncer) for high-traffic periods

Remember to always test optimizations in a staging environment before applying them to production.

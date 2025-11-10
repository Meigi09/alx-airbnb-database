# Database Index Performance Analysis

## Overview
This document analyzes the index performance in our Airbnb clone database, focusing on key tables and their query patterns.

## Current Indexes

### Users Table
```sql
CREATE INDEX idx_users_email ON users(email);
```
- Primary lookup field for authentication
- Ensures unique email constraints
- Improves login query performance

### Properties Table
```sql
CREATE INDEX idx_properties_host_id ON properties(host_id);
```
- Optimizes queries filtering by host
- Enhances JOIN operations with users table

### Bookings Table
```sql
CREATE INDEX idx_bookings_property_id ON bookings(property_id);
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
```
- Improves booking lookups by property
- Speeds up user booking history queries

## Performance Analysis

### Before Indexing
```sql
EXPLAIN ANALYZE
SELECT * FROM bookings 
WHERE property_id = 'some-uuid' 
AND status = 'confirmed';
```
Expected: Sequential scan on bookings table

### After Indexing
```sql
EXPLAIN ANALYZE
SELECT * FROM bookings 
WHERE property_id = 'some-uuid' 
AND status = 'confirmed';
```
Expected: Index scan using idx_bookings_property_id

## Additional Recommendations

1. Consider composite indexes for frequently combined filters:
```sql
CREATE INDEX idx_bookings_property_status 
ON bookings(property_id, status);
```

2. Monitor index usage:
```sql
SELECT schemaname, tablename, indexname, idx_scan 
FROM pg_stat_user_indexes;
```

## Maintenance
- Regularly analyze tables: `ANALYZE table_name;`
- Remove unused indexes
- Monitor index size and performance

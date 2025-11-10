-- ===========================================================
-- Partitioning Implementation for Bookings Table
-- ===========================================================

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

-- Create indexes on partitioned table
CREATE INDEX idx_bookings_property_id ON bookings(property_id);
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
CREATE INDEX idx_bookings_start_date ON bookings(start_date);

-- Test Query Performance
-- Note: Add EXPLAIN ANALYZE before each query to see performance metrics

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

-- Performance Analysis Comments:
/*
Benefits of this partitioning strategy:

1. Partition Pruning: Queries that include start_date will only scan relevant partitions
2. Improved query performance for date-range queries
3. Better maintenance capabilities (can archive old partitions)
4. Parallel query execution possibilities
5. Improved vacuum and maintenance operations

Note: The actual performance improvement depends on:
- Data volume in each partition
- Query patterns
- Hardware resources
- Proper partition pruning

To monitor partition usage:
SELECT schemaname, tablename, partition_name, rows 
FROM pg_stat_partition_operations;
*/
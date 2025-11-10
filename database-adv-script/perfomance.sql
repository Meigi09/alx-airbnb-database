-- Initial Complex Query
EXPLAIN ANALYZE
SELECT 
    b.booking_id,
    b.start_date,
    b.end_date,
    b.total_price,
    b.status,
    u.first_name AS guest_first_name,
    u.last_name AS guest_last_name,
    u.email AS guest_email,
    p.name AS property_name,
    p.location,
    p.price_per_night,
    h.first_name AS host_first_name,
    h.last_name AS host_last_name,
    py.payment_id,
    py.amount AS payment_amount,
    py.payment_method
FROM bookings b
JOIN users u ON b.user_id = u.user_id
JOIN properties p ON b.property_id = p.property_id
JOIN users h ON p.host_id = h.user_id
LEFT JOIN payments py ON b.booking_id = py.booking_id;

-- Optimized Query
-- Using subqueries and limiting joins
EXPLAIN ANALYZE
WITH booking_details AS (
    SELECT 
        b.booking_id,
        b.start_date,
        b.end_date,
        b.total_price,
        b.status,
        b.user_id,
        b.property_id
    FROM bookings b
    WHERE b.status != 'canceled'  -- Filter out unnecessary records early
),
payment_info AS (
    SELECT 
        booking_id,
        amount,
        payment_method
    FROM payments
)
SELECT 
    bd.booking_id,
    bd.start_date,
    bd.end_date,
    bd.total_price,
    bd.status,
    u.first_name AS guest_first_name,
    u.last_name AS guest_last_name,
    p.name AS property_name,
    p.location,
    pi.payment_method
FROM booking_details bd
JOIN users u ON bd.user_id = u.user_id
JOIN properties p ON bd.property_id = p.property_id
LEFT JOIN payment_info pi ON bd.booking_id = pi.booking_id;

-- Additional index recommendations for optimization
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_dates ON bookings(start_date, end_date);
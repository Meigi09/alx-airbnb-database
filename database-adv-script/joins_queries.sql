-- ===========================================================
-- Complex JOIN Queries for Airbnb Clone Database
-- ===========================================================

-- 1. INNER JOIN: Retrieve all bookings with user details
-- This query shows all bookings along with the user information who made them
SELECT 
    b.booking_id,
    b.start_date,
    b.end_date,
    b.total_price,
    b.status,
    u.first_name,
    u.last_name,
    u.email
FROM bookings b
INNER JOIN users u ON b.user_id = u.user_id
ORDER BY b.created_at DESC;

-- 2. LEFT JOIN: Retrieve all properties and their reviews
-- This query shows all properties and their reviews (if any exist)
SELECT 
    p.property_id,
    p.name,
    p.location,
    p.price_per_night,
    r.rating,
    r.comment,
    r.created_at as review_date
FROM properties p
LEFT JOIN reviews r ON p.property_id = r.property_id
ORDER BY p.created_at DESC;

-- 3. FULL OUTER JOIN: Retrieve all users and their bookings
-- This query shows all users and all bookings, including users with no bookings
-- and bookings with no valid user (if any such anomaly exists)
SELECT 
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    b.booking_id,
    b.start_date,
    b.end_date,
    b.total_price,
    b.status
FROM users u
FULL OUTER JOIN bookings b ON u.user_id = b.user_id
ORDER BY u.created_at DESC;

-- Bonus: Complex Multi-table JOIN
-- This query combines multiple tables to show booking details with property,
-- user, and payment information
SELECT 
    b.booking_id,
    u.first_name || ' ' || u.last_name as guest_name,
    p.name as property_name,
    p.location,
    b.start_date,
    b.end_date,
    b.total_price,
    py.payment_method,
    py.payment_date
FROM bookings b
INNER JOIN users u ON b.user_id = u.user_id
INNER JOIN properties p ON b.property_id = p.property_id
LEFT JOIN payments py ON b.booking_id = py.booking_id
ORDER BY b.created_at DESC;
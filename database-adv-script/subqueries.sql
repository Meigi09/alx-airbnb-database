-- ===========================================================
-- Subqueries for Airbnb Database
-- ===========================================================

-- 1. Find properties with average rating > 4.0 (non-correlated subquery)
SELECT 
    p.property_id,
    p.name,
    p.location,
    (
        SELECT AVG(rating)::DECIMAL(3,2)
        FROM reviews r
        WHERE r.property_id = p.property_id
    ) as avg_rating
FROM properties p
WHERE (
    SELECT AVG(rating)
    FROM reviews r
    WHERE r.property_id = p.property_id
) > 4.0;

-- 2. Find users who have made more than 3 bookings (correlated subquery)
SELECT 
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    (
        SELECT COUNT(*)
        FROM bookings b
        WHERE b.user_id = u.user_id
    ) as booking_count
FROM users u
WHERE (
    SELECT COUNT(*)
    FROM bookings b
    WHERE b.user_id = u.user_id
) > 3;

-- Alternative non-correlated version using WITH clause for clarity
WITH user_booking_counts AS (
    SELECT 
        user_id,
        COUNT(*) as booking_count
    FROM bookings
    GROUP BY user_id
    HAVING COUNT(*) > 3
)
SELECT 
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    ubc.booking_count
FROM users u
JOIN user_booking_counts ubc ON u.user_id = ubc.user_id
ORDER BY ubc.booking_count DESC;
-- ===========================================================
-- Airbnb Clone Sample Data
-- Author: [Your Name]
-- Objective: Populate the database with realistic sample data
-- ===========================================================

-- ===========================================================
-- USERS
-- ===========================================================
INSERT INTO users (first_name, last_name, email, password_hash, phone_number, role)
VALUES
('Alice', 'Johnson', 'alice@example.com', 'hashed_password1', '08012345678', 'host'),
('Bob', 'Smith', 'bob@example.com', 'hashed_password2', '08087654321', 'guest'),
('Charlie', 'Brown', 'charlie@example.com', 'hashed_password3', NULL, 'guest'),
('Diana', 'Prince', 'diana@example.com', 'hashed_password4', '08011223344', 'host'),
('Eve', 'Adams', 'eve@example.com', 'hashed_password5', '08099887766', 'admin');

-- ===========================================================
-- PROPERTIES
-- ===========================================================
INSERT INTO properties (host_id, name, description, location, price_per_night)
VALUES
((SELECT user_id FROM users WHERE first_name='Alice'), 'Cozy Cottage', 'A small cozy cottage in the countryside', 'Lagos', 120.00),
((SELECT user_id FROM users WHERE first_name='Alice'), 'Downtown Apartment', 'Modern apartment in the city center', 'Abuja', 200.00),
((SELECT user_id FROM users WHERE first_name='Diana'), 'Beach House', 'Spacious house near the beach', 'Calabar', 300.00);

-- ===========================================================
-- BOOKINGS
-- ===========================================================
INSERT INTO bookings (property_id, user_id, start_date, end_date, total_price, status)
VALUES
((SELECT property_id FROM properties WHERE name='Cozy Cottage'), (SELECT user_id FROM users WHERE first_name='Bob'), '2025-12-01', '2025-12-05', 480.00, 'confirmed'),
((SELECT property_id FROM properties WHERE name='Downtown Apartment'), (SELECT user_id FROM users WHERE first_name='Charlie'), '2025-11-15', '2025-11-18', 600.00, 'pending'),
((SELECT property_id FROM properties WHERE name='Beach House'), (SELECT user_id FROM users WHERE first_name='Bob'), '2025-12-20', '2025-12-25', 1500.00, 'confirmed');

-- ===========================================================
-- PAYMENTS
-- ===========================================================
INSERT INTO payments (booking_id, amount, payment_method)
VALUES
((SELECT booking_id FROM bookings WHERE total_price=480.00), 480.00, 'credit_card'),
((SELECT booking_id FROM bookings WHERE total_price=1500.00), 1500.00, 'paypal');

-- ===========================================================
-- REVIEWS
-- ===========================================================
INSERT INTO reviews (property_id, user_id, rating, comment)
VALUES
((SELECT property_id FROM properties WHERE name='Cozy Cottage'), (SELECT user_id FROM users WHERE first_name='Bob'), 5, 'Loved the cozy atmosphere!'),
((SELECT property_id FROM properties WHERE name='Downtown Apartment'), (SELECT user_id FROM users WHERE first_name='Charlie'), 4, 'Great location, but a bit noisy at night.'),
((SELECT property_id FROM properties WHERE name='Beach House'), (SELECT user_id FROM users WHERE first_name='Bob'), 5, 'Amazing views and very spacious!');

-- ===========================================================
-- MESSAGES
-- ===========================================================
INSERT INTO messages (sender_id, recipient_id, message_body)
VALUES
((SELECT user_id FROM users WHERE first_name='Bob'), (SELECT user_id FROM users WHERE first_name='Alice'), 'Hi Alice, can I check in early on Dec 1?'),
((SELECT user_id FROM users WHERE first_name='Charlie'), (SELECT user_id FROM users WHERE first_name='Alice'), 'Is the apartment pet-friendly?'),
((SELECT user_id FROM users WHERE first_name='Alice'), (SELECT user_id FROM users WHERE first_name='Bob'), 'Sure, early check-in is fine.');

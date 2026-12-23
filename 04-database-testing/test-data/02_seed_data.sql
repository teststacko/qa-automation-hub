-- ============================================================================
-- 02_seed_data.sql
-- Purpose: Insert deterministic baseline test data for repeatable QA checks.
-- Expected result: 4 guests, 4 rooms, 4 bookings, 3 payments.
-- ============================================================================

INSERT INTO guests (first_name, last_name, email, phone) VALUES
    ('Rahul',  'Sharma', 'rahul.sharma@example.com',  '9876543210'),
    ('Priya',  'Patel',  'priya.patel@example.com',   '9876543211'),
    ('Amit',   'Verma',  'amit.verma@example.com',    '9876543212'),
    ('Neha',   'Gupta',  'neha.gupta@example.com',    '9876543213'); -- Guest with 0 bookings (for LEFT JOIN test)

INSERT INTO rooms (room_number, room_type, price_per_night, status) VALUES
    ('101', 'SINGLE', 2500.00, 'AVAILABLE'),
    ('102', 'DOUBLE', 4000.00, 'OCCUPIED'),
    ('201', 'SUITE',  8500.00, 'AVAILABLE'),
    ('202', 'DOUBLE', 4200.00, 'MAINTENANCE');

INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_price, status) VALUES
    (1, 1, '2026-12-20', '2026-12-23',  7500.00, 'CONFIRMED'),  -- 3 nights x 2500
    (2, 2, '2026-12-21', '2026-12-24', 12000.00, 'CONFIRMED'),  -- 3 nights x 4000
    (1, 3, '2026-12-26', '2026-12-28', 17000.00, 'COMPLETED'),  -- 2 nights x 8500
    (3, 2, '2026-12-28', '2026-12-30',  8000.00, 'CANCELLED');  -- Cancelled (no payment row)

INSERT INTO payments (booking_id, amount, payment_method, payment_status) VALUES
    (1,  7500.00, 'UPI',  'PAID'),
    (2, 12000.00, 'CARD', 'PAID'),
    (3, 17000.00, 'CARD', 'PAID');
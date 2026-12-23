-- ============================================================================
-- 03_qa_validation_queries.sql
-- Purpose: Practical QA database validation queries covering CRUD, joins,
--   aggregates, subqueries, transactions, and data integrity.
-- ============================================================================

-- [1] CRUD + WHERE / ORDER BY
-- QA Use: Verify newly created records and sorting order shown in UI lists.
SELECT booking_id, guest_id, room_id, check_in, check_out, total_price, status
FROM bookings
WHERE status IN ('CONFIRMED', 'COMPLETED')
ORDER BY check_in ASC;

-- [2] Aggregate Functions (COUNT, SUM, AVG, MIN, MAX) + GROUP BY
-- QA Use: Validate financial summary cards and dashboard reports.
-- Expected: Revenue matches sum of active bookings grouped by room type.
SELECT
    r.room_type,
    COUNT(b.booking_id)  AS total_bookings,
    SUM(b.total_price)   AS total_revenue,
    ROUND(AVG(b.total_price), 2) AS avg_booking_value,
    MIN(b.total_price)   AS min_booking_value,
    MAX(b.total_price)   AS max_booking_value
FROM bookings b
INNER JOIN rooms r ON b.room_id = r.room_id
WHERE b.status <> 'CANCELLED'
GROUP BY r.room_type
ORDER BY total_revenue DESC;

-- [3] INNER JOIN (Full booking summary)
-- QA Use: Cross-check UI/API booking details against relational tables.
SELECT
    b.booking_id,
    g.first_name || ' ' || g.last_name AS guest_name,
    r.room_number,
    r.room_type,
    b.total_price,
    p.payment_status
FROM bookings b
INNER JOIN guests g   ON b.guest_id = g.guest_id
INNER JOIN rooms r    ON b.room_id = r.room_id
INNER JOIN payments p ON b.booking_id = p.booking_id
ORDER BY b.booking_id;

-- [4] LEFT JOIN (Find guests with zero bookings)
-- QA Use: Verify empty-state logic and ensure inactive users are not dropped.
-- Expected: Returns 'Neha Gupta'.
SELECT g.guest_id, g.first_name, g.last_name, g.email
FROM guests g
LEFT JOIN bookings b ON g.guest_id = b.guest_id
WHERE b.booking_id IS NULL;

-- [5] Subquery (Bookings priced above average)
-- QA Use: Validate analytics/filter endpoints using dynamic thresholds.
SELECT booking_id, total_price
FROM bookings
WHERE total_price > (SELECT AVG(total_price) FROM bookings)
ORDER BY total_price DESC;

-- [6] Data Integrity Check: Duplicate Emails
-- Expected: 0 rows returned.
SELECT email, COUNT(*) AS duplicate_count
FROM guests
GROUP BY email
HAVING COUNT(*) > 1;

-- [7] Data Integrity Check: Price Calculation Mismatch
-- Validates total_price == (check_out - check_in) * price_per_night
-- Expected: 0 rows returned.
SELECT
    b.booking_id,
    b.total_price AS recorded_price,
    (b.check_out - b.check_in) * r.price_per_night AS expected_price
FROM bookings b
INNER JOIN rooms r ON b.room_id = r.room_id
WHERE b.total_price <> (b.check_out - b.check_in) * r.price_per_night;

-- [8] Transaction & ROLLBACK Verification
-- QA Use: Ensure failed multi-step writes leave no partial/orphan records.
BEGIN;
    INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_price, status)
    VALUES (4, 1, '2027-01-10', '2027-01-12', 5000.00, 'CONFIRMED');
    -- Simulate payment gateway failure -> roll back the booking insert
ROLLBACK;

-- Expected: Count remains 4 (the rolled-back booking was not persisted).
SELECT COUNT(*) AS total_bookings_after_rollback FROM bookings;
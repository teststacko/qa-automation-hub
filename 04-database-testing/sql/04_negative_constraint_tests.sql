-- ============================================================================
-- 04_negative_constraint_tests.sql
-- Purpose: Negative & boundary tests proving database constraints block bad data.
-- How it works: Each DO block expects a specific SQL exception. If the bad
--   INSERT succeeds, RAISE EXCEPTION fails the test script.
-- ============================================================================

-- Test 1: UNIQUE constraint on guests.email
DO $$
BEGIN
    INSERT INTO guests (first_name, last_name, email)
    VALUES ('Duplicate', 'User', 'rahul.sharma@example.com');
    RAISE EXCEPTION 'FAIL: Duplicate email was allowed!';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE 'PASS: Duplicate email blocked by UNIQUE constraint.';
END $$;

-- Test 2: CHECK constraint on rooms.price_per_night (Boundary: 0)
DO $$
BEGIN
    INSERT INTO rooms (room_number, room_type, price_per_night)
    VALUES ('999', 'SINGLE', 0);
    RAISE EXCEPTION 'FAIL: Zero room price was allowed!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'PASS: Zero room price blocked by CHECK constraint.';
END $$;

-- Test 3: CHECK constraint on bookings dates (check_out <= check_in)
DO $$
BEGIN
    INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_price)
    VALUES (1, 1, '2026-12-25', '2026-12-20', 5000.00);
    RAISE EXCEPTION 'FAIL: check_out before check_in was allowed!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'PASS: Invalid date range blocked by CHECK constraint.';
END $$;

-- Test 4: FOREIGN KEY constraint on bookings.guest_id (non-existent guest)
DO $$
BEGIN
    INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_price)
    VALUES (99999, 1, '2026-12-20', '2026-12-22', 5000.00);
    RAISE EXCEPTION 'FAIL: Non-existent guest_id was allowed!';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE 'PASS: Non-existent guest_id blocked by FOREIGN KEY constraint.';
END $$;
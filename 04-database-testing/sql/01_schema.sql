-- ============================================================================
-- 01_schema.sql
-- Purpose: Create the normalized Hotel Booking database schema for QA testing.
-- Why QA engineers use this: Validates data modeling, referential integrity
--   (PK/FK), and business rules enforced directly at the database layer.
-- ============================================================================

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;

-- 1. Guests table: UNIQUE email prevents duplicate customer accounts
CREATE TABLE guests (
    guest_id   SERIAL PRIMARY KEY,
    first_name VARCHAR(50)  NOT NULL,
    last_name  VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    phone      VARCHAR(20),
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Rooms table: CHECK constraints enforce positive pricing & valid statuses
CREATE TABLE rooms (
    room_id         SERIAL PRIMARY KEY,
    room_number     VARCHAR(10)    NOT NULL UNIQUE,
    room_type       VARCHAR(20)    NOT NULL CHECK (room_type IN ('SINGLE', 'DOUBLE', 'SUITE')),
    price_per_night NUMERIC(10, 2) NOT NULL CHECK (price_per_night > 0),
    status          VARCHAR(20)    NOT NULL DEFAULT 'AVAILABLE'
                    CHECK (status IN ('AVAILABLE', 'OCCUPIED', 'MAINTENANCE'))
);

-- 3. Bookings table: Links guests & rooms; enforces check_out > check_in
CREATE TABLE bookings (
    booking_id  SERIAL PRIMARY KEY,
    guest_id    INT            NOT NULL REFERENCES guests(guest_id) ON DELETE RESTRICT,
    room_id     INT            NOT NULL REFERENCES rooms(room_id) ON DELETE RESTRICT,
    check_in    DATE           NOT NULL,
    check_out   DATE           NOT NULL,
    total_price NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
    status      VARCHAR(20)    NOT NULL DEFAULT 'CONFIRMED'
                CHECK (status IN ('CONFIRMED', 'CANCELLED', 'COMPLETED')),
    CONSTRAINT chk_valid_dates CHECK (check_out > check_in)
);

-- 4. Payments table: Tracks payments & refunds tied to a booking
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    booking_id     INT            NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    amount         NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(20)    NOT NULL CHECK (payment_method IN ('CARD', 'UPI', 'CASH')),
    payment_status VARCHAR(20)    NOT NULL CHECK (payment_status IN ('PAID', 'PENDING', 'FAILED', 'REFUNDED')),
    paid_at        TIMESTAMP      DEFAULT CURRENT_TIMESTAMP
);
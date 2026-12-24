
-- Query 1: INNER JOIN

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    b.event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM bookings b
INNER JOIN users u
    ON b.attendee_id = u.id
INNER JOIN events e
    ON b.event_id = e.id
ORDER BY b.id ASC;


-- Query 2: NOT EXISTS

SELECT
    e.id AS event_id,
    e.title,
    e.category
FROM events e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;


-- Query 3: WHERE


SELECT
    e.id AS event_id,
    e.title,
    e.available_seats,
    e.price
FROM events e
WHERE
    e.category = 'tech'
    AND e.available_seats >= 1
    AND e.date >= '2027-02-01 09:00:00+06'
ORDER BY
    e.date ASC,
    e.id ASC;


--  Query 4: GROUP BY and HAVING

SELECT
    e.id AS event_id,
    e.title,
    COUNT(*) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events AS e
INNER JOIN bookings AS b
    ON e.id = b.event_id
WHERE b.status = 'confirmed'
GROUP BY
    e.id,
    e.title
HAVING COUNT(*) > 2
ORDER BY
    revenue DESC,
    e.id ASC;


-- Query 1

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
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



-- Query 2




-- Query 3



-- Query 4




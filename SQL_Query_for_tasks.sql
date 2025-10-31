------------------------ Task: Passengers search for flights and then book their tickets. ------------------------ 

SELECT
  f.flight_id,
  a.model                            AS aircraft_model,
  a.capacity                         AS total_seats,
  r.distance_km                      AS route_km,
  ap_from.name                       AS origin_airport,
  ap_to.name                         AS destination_airport,
  f.departure_time,
  f.arrival_time,

  -- calculate duration as hours (with fractional part)
  ROUND(
    EXTRACT(DAY    FROM (f.arrival_time - f.departure_time)) * 24
  + EXTRACT(HOUR   FROM (f.arrival_time - f.departure_time))
  + EXTRACT(MINUTE FROM (f.arrival_time - f.departure_time)) / 60
  + EXTRACT(SECOND FROM (f.arrival_time - f.departure_time)) / 3600
  , 2
  )                                  AS duration_hrs,

  -- seats sold
  NVL((
    SELECT COUNT(*)
    FROM   Ticket t
    WHERE  t.flight_id = f.flight_id
  ), 0)                              AS seats_booked,

  -- seats remaining
  (a.capacity - NVL((
    SELECT COUNT(*)
    FROM   Ticket t
    WHERE  t.flight_id = f.flight_id
  ), 0))                             AS seats_available,

  fs.description                     AS status
FROM Flight f
JOIN Aircraft a       ON f.aircraft_id = a.aircraft_id
JOIN Route r          ON f.route_id    = r.route_id
JOIN Airport ap_from  ON r.from_airport_id = ap_from.airport_id
JOIN Airport ap_to    ON r.to_airport_id   = ap_to.airport_id
JOIN Flight_Status fs ON f.status_id   = fs.status_id
WHERE f.departure_time >= SYSDATE
ORDER BY f.departure_time;


------------------------ Task: A booking agent retrieves booking details for a customer. ------------------------ 

SELECT 
  b.booking_id,
  p.name                             AS passenger_name,
  b.status                           AS booking_status,
  t.ticket_id,
  t.price,
  s.seat_number,
  f.departure_time,
  ci.gate                            AS checkin_gate,
  a.manufacturer                     AS aircraft_manufacturer,
  ap_from.name                       AS origin_airport,
  ap_to.name                         AS destination_airport
FROM Booking b
JOIN Passenger p     ON b.passenger_id = p.passenger_id
JOIN Ticket t        ON t.booking_id   = b.booking_id
JOIN Seat s          ON s.seat_id      = t.seat_id
JOIN Flight f        ON f.flight_id    = t.flight_id
JOIN Checkin ci      ON ci.ticket_id   = t.ticket_id
JOIN Aircraft a      ON a.aircraft_id  = f.aircraft_id
JOIN Route r         ON r.route_id     = f.route_id
JOIN Airport ap_from ON ap_from.airport_id = r.from_airport_id
JOIN Airport ap_to   ON ap_to.airport_id   = r.to_airport_id
WHERE b.booking_id = :booking_id;

------------------------ Task: Review payment transactions associated with a booking. ------------------------ 

SELECT
  pay.payment_id,
  b.booking_id,
  p.name                 AS passenger_name,
  b.booking_date,
  b.status               AS booking_status,
  pay.amount             AS payment_amount,
  pay.payment_method,
  pay.payment_date,
  
  -- total paid across all payments for this booking
  SUM(pay.amount) 
    OVER (PARTITION BY pay.booking_id) 
    AS total_paid,
  
  -- total ticket cost for this booking
  SUM(t.price) 
    OVER (PARTITION BY t.booking_id) 
    AS total_ticket_cost,
  
  -- balance due = ticket cost minus what’s been paid
  ( 
    SUM(t.price) 
      OVER (PARTITION BY t.booking_id)
   - SUM(pay.amount) 
      OVER (PARTITION BY pay.booking_id)
  )                       AS balance_due

FROM Payment      pay
JOIN Booking      b   ON pay.booking_id   = b.booking_id
JOIN Passenger    p   ON b.passenger_id   = p.passenger_id
LEFT JOIN Ticket  t   ON t.booking_id     = b.booking_id
WHERE pay.booking_id = :booking_id
ORDER BY pay.payment_date;

------------------------ Task: Retrieve crew assignments for a given flight. --------------------------

SELECT
  f.flight_id,
  a.model                              AS aircraft_model,
  ap_from.code                         AS origin_airport,
  ap_to.code                           AS destination_airport,
  f.departure_time,
  f.arrival_time,
  c.crew_id,
  c.name                               AS crew_name,
  c.role,
  c.experience_years,
  ca.assignment_id,
  -- how many flights this crew member has been assigned to so far
  COUNT(ca_all.assignment_id) 
    OVER (PARTITION BY c.crew_id)      AS total_assignments
FROM Crew_Assignment ca
JOIN Crew c        ON ca.crew_id    = c.crew_id
JOIN Flight f      ON ca.flight_id  = f.flight_id
JOIN Aircraft a    ON f.aircraft_id = a.aircraft_id
JOIN Route r       ON f.route_id    = r.route_id
JOIN Airport ap_from ON r.from_airport_id = ap_from.airport_id
JOIN Airport ap_to   ON r.to_airport_id   = ap_to.airport_id
-- this self-join lets us calculate total assignments per crew
LEFT JOIN Crew_Assignment ca_all
    ON ca_all.crew_id = c.crew_id
WHERE ca.flight_id = :flight_id
ORDER BY c.role, c.name;

--------------------- Task: Top 5 Busiest Routes by Ticket Volume ---------------------

SELECT
  r.route_id,
  ap_from.code        AS origin,
  ap_to.code          AS destination,
  COUNT(t.ticket_id)  AS tickets_sold
FROM Route r
JOIN Flight f
  ON f.route_id = r.route_id
JOIN Ticket t
  ON t.flight_id = f.flight_id
JOIN Airport ap_from
  ON r.from_airport_id = ap_from.airport_id
JOIN Airport ap_to
  ON r.to_airport_id   = ap_to.airport_id
GROUP BY
  r.route_id,
  ap_from.code,
  ap_to.code
ORDER BY tickets_sold DESC
FETCH FIRST 5 ROWS ONLY;


------------------ Task: Daily Flight Status Summary ----------------------

SELECT
  fs.description      AS flight_status,
  COUNT(*)            AS num_flights
FROM Flight f
JOIN Flight_Status fs
  ON f.status_id = fs.status_id
WHERE TRUNC(f.departure_time) = TRUNC(f.departure_time)
GROUP BY fs.description
ORDER BY num_flights DESC;


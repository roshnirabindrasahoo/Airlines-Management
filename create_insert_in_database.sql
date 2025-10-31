-- PASSENGER
CREATE TABLE Passenger (
  passenger_id     INT            NOT NULL,
  name             VARCHAR(100)   NOT NULL,
  email            VARCHAR(100)   NOT NULL,
  passport_number  VARCHAR(50)    NOT NULL,
  phone            VARCHAR(20)    NOT NULL,
  CONSTRAINT pk_passenger PRIMARY KEY (passenger_id),
  CONSTRAINT uq_passport UNIQUE   (passport_number)
);
CREATE INDEX idx_passenger_passport ON Passenger(passport_number);


-- AIRPORT
CREATE TABLE Airport (
  airport_id  INT           NOT NULL,
  name        VARCHAR(100)  NOT NULL,
  city        VARCHAR(50)   NOT NULL,
  country     VARCHAR(50)   NOT NULL,
  code        CHAR(3)       NOT NULL,
  CONSTRAINT pk_airport PRIMARY KEY (airport_id),
  CONSTRAINT uq_airport_code UNIQUE (code)
);


-- ROUTE
CREATE TABLE Route (
  route_id          INT    NOT NULL,
  from_airport_id   INT    NOT NULL,
  to_airport_id     INT    NOT NULL,
  distance_km       DECIMAL(7,2) NOT NULL,
  CONSTRAINT pk_route PRIMARY KEY (route_id),
  CONSTRAINT fk_route_from FOREIGN KEY (from_airport_id) REFERENCES Airport(airport_id),
  CONSTRAINT fk_route_to   FOREIGN KEY (to_airport_id)   REFERENCES Airport(airport_id)
);
CREATE INDEX idx_route_from ON Route(from_airport_id);
CREATE INDEX idx_route_to   ON Route(to_airport_id);


-- AIRCRAFT
CREATE TABLE Aircraft (
  aircraft_id   INT           NOT NULL,
  model         VARCHAR(50)   NOT NULL,
  capacity      INT           NOT NULL,
  manufacturer  VARCHAR(50)   NOT NULL,
  CONSTRAINT pk_aircraft PRIMARY KEY (aircraft_id)
);


-- FLIGHT_STATUS
CREATE TABLE Flight_Status (
  status_id    INT          NOT NULL,
  description  VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_flight_status PRIMARY KEY (status_id)
);


-- FLIGHT (partitioned by departure_time monthly)
CREATE TABLE Flight (
  flight_id       INT         NOT NULL,
  aircraft_id     INT         NOT NULL,
  route_id        INT         NOT NULL,
  departure_time  TIMESTAMP   NOT NULL,
  arrival_time    TIMESTAMP   NOT NULL,
  status_id       INT         NOT NULL,
  CONSTRAINT pk_flight PRIMARY KEY (flight_id),
  CONSTRAINT fk_flight_aircraft FOREIGN KEY (aircraft_id) REFERENCES Aircraft(aircraft_id),
  CONSTRAINT fk_flight_route    FOREIGN KEY (route_id)    REFERENCES Route(route_id),
  CONSTRAINT fk_flight_status   FOREIGN KEY (status_id)   REFERENCES Flight_Status(status_id)
)
PARTITION BY RANGE (departure_time);

--Flight
CREATE TABLE Flight (
  flight_id       INT         NOT NULL,
  aircraft_id     INT         NOT NULL,
  route_id        INT         NOT NULL,
  departure_time  TIMESTAMP   NOT NULL,
  arrival_time    TIMESTAMP   NOT NULL,
  status_id       INT         NOT NULL,
  CONSTRAINT pk_flight PRIMARY KEY (flight_id),
  CONSTRAINT fk_flight_aircraft FOREIGN KEY (aircraft_id)
    REFERENCES Aircraft(aircraft_id),
  CONSTRAINT fk_flight_route    FOREIGN KEY (route_id)
    REFERENCES Route(route_id),
  CONSTRAINT fk_flight_status   FOREIGN KEY (status_id)
    REFERENCES Flight_Status(status_id)
)
PARTITION BY RANGE (departure_time)
(
  PARTITION flight_202501 VALUES LESS THAN (TO_DATE('2025-02-01','YYYY-MM-DD')),
  PARTITION flight_202502 VALUES LESS THAN (TO_DATE('2025-03-01','YYYY-MM-DD')),
  PARTITION flight_future   VALUES LESS THAN (MAXVALUE)
);
--indexes
CREATE INDEX idx_flight_route    ON Flight(route_id);
CREATE INDEX idx_flight_aircraft ON Flight(aircraft_id);

-- SEAT
CREATE TABLE Seat (
  seat_id     INT         NOT NULL,
  aircraft_id INT         NOT NULL,
  seat_number VARCHAR(5)  NOT NULL,
  class       VARCHAR(20) NOT NULL,
  CONSTRAINT pk_seat PRIMARY KEY (seat_id),
  CONSTRAINT fk_seat_aircraft FOREIGN KEY (aircraft_id) REFERENCES Aircraft(aircraft_id)
);
CREATE UNIQUE INDEX uq_aircraft_seat ON Seat(aircraft_id, seat_number);


-- BOOKING
CREATE TABLE Booking (
  booking_id   INT         NOT NULL,
  passenger_id INT         NOT NULL,
  booking_date DATE        NOT NULL,
  status       VARCHAR(20) NOT NULL,
  CONSTRAINT pk_booking PRIMARY KEY (booking_id),
  CONSTRAINT fk_booking_passenger FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id)
);
CREATE INDEX idx_booking_passenger ON Booking(passenger_id);


-- PAYMENT
CREATE TABLE Payment (
  payment_id     INT         NOT NULL,
  booking_id     INT         NOT NULL,
  amount         DECIMAL(10,2) NOT NULL,
  payment_method VARCHAR(20) NOT NULL,
  payment_date   DATE        NOT NULL,
  CONSTRAINT pk_payment PRIMARY KEY (payment_id),
  CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
);
CREATE INDEX idx_payment_booking ON Payment(booking_id);


-- TICKET
CREATE TABLE Ticket (
  ticket_id  INT           NOT NULL,
  booking_id INT           NOT NULL,
  flight_id  INT           NOT NULL,
  seat_id    INT           NOT NULL,
  price      DECIMAL(10,2) NOT NULL,
  CONSTRAINT pk_ticket PRIMARY KEY (ticket_id),
  CONSTRAINT fk_ticket_booking FOREIGN KEY (booking_id) REFERENCES Booking(booking_id),
  CONSTRAINT fk_ticket_flight  FOREIGN KEY (flight_id)  REFERENCES Flight(flight_id),
  CONSTRAINT fk_ticket_seat    FOREIGN KEY (seat_id)    REFERENCES Seat(seat_id)
);
CREATE INDEX idx_ticket_flight ON Ticket(flight_id);


-- CREW
CREATE TABLE Crew (
  crew_id          NUMBER         NOT NULL,
  name             VARCHAR2(100)  NOT NULL,
  role             VARCHAR2(100)  NOT NULL,
  experience_years NUMBER         NOT NULL,
  license_number   VARCHAR2(100)  NOT NULL,
  CONSTRAINT pk_crew PRIMARY KEY (crew_id)
);

SELECT * FROM crew;

-- CREW_ASSIGNMENT
CREATE TABLE Crew_Assignment (
  assignment_id INT NOT NULL,
  crew_id       INT NOT NULL,
  flight_id     INT NOT NULL,
  CONSTRAINT pk_crew_assignment PRIMARY KEY (assignment_id),
  CONSTRAINT fk_ca_crew   FOREIGN KEY (crew_id)   REFERENCES Crew(crew_id),
  CONSTRAINT fk_ca_flight FOREIGN KEY (flight_id) REFERENCES Flight(flight_id)
);
CREATE INDEX idx_ca_flight ON Crew_Assignment(flight_id);
CREATE INDEX idx_ca_crew   ON Crew_Assignment(crew_id);


-- LUGGAGE
CREATE TABLE Luggage (
  luggage_id   INT         NOT NULL,
  passenger_id INT         NOT NULL,
  weight       DECIMAL(6,2) NOT NULL,
  tag_number   VARCHAR(20) NOT NULL,
  CONSTRAINT pk_luggage PRIMARY KEY (luggage_id),
  CONSTRAINT fk_luggage_passenger FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id)
);
CREATE INDEX idx_luggage_passenger ON Luggage(passenger_id);


-- CHECKIN
CREATE TABLE Checkin (
  checkin_id   INT         NOT NULL,
  ticket_id    INT         NOT NULL,
  checkin_time TIMESTAMP   NOT NULL,
  gate         VARCHAR(10) NOT NULL,
  CONSTRAINT pk_checkin PRIMARY KEY (checkin_id),
  CONSTRAINT fk_checkin_ticket FOREIGN KEY (ticket_id) REFERENCES Ticket(ticket_id)
);
CREATE UNIQUE INDEX uq_checkin_ticket ON Checkin(ticket_id);


-- FREQUENT_FLYER
CREATE TABLE Frequent_Flyer (
  ff_id         INT         NOT NULL,
  passenger_id  INT         NOT NULL,
  miles_earned  INT         NOT NULL,
  tier          VARCHAR(20) NOT NULL,
  CONSTRAINT pk_ff PRIMARY KEY (ff_id),
  CONSTRAINT fk_ff_passenger FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id)
);
CREATE UNIQUE INDEX uq_ff_passenger ON Frequent_Flyer(passenger_id);


-- DISCOUNT_CODE
CREATE TABLE Discount_Code (
  code                 VARCHAR(20)   NOT NULL,
  description          VARCHAR(100)  NOT NULL,
  discount_percentage  DECIMAL(5,2)  NOT NULL,
  valid_until          DATE          NOT NULL,
  CONSTRAINT pk_discount PRIMARY KEY (code)
);

--**********************************************************************************--
--                      Inserting Records in the DB Table
--**********************************************************************************--

-- 1) Passenger
INSERT ALL
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 1,'Alice Smith',      'alice@example.com',     'P0001','555-0101')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 2,'Bob Johnson',      'bob@example.com',       'P0002','555-0102')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 3,'Carol Williams',   'carol@example.com',     'P0003','555-0103')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 4,'David Brown',      'david@example.com',     'P0004','555-0104')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 5,'Eva Jones',        'eva@example.com',       'P0005','555-0105')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 6,'Frank Garcia',     'frank@example.com',     'P0006','555-0106')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 7,'Grace Miller',     'grace@example.com',     'P0007','555-0107')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 8,' Henry Davis',      'henry@example.com',     'P0008','555-0108')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES ( 9,'Ivy Martinez',     'ivy@example.com',       'P0009','555-0109')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (10,'Jack Rodriguez',   'jack@example.com',      'P0010','555-0110')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (11,'Kathy Wilson',     'kathy@example.com',     'P0011','555-0111')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (12,'Leo Anderson',     'leo@example.com',       'P0012','555-0112')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (13,'Mona Thomas',      'mona@example.com',      'P0013','555-0113')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (14,'Nick Taylor',      'nick@example.com',      'P0014','555-0114')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (15,'Olive Moore',      'olive@example.com',     'P0015','555-0115')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (16,'Paul Jackson',     'paul@example.com',      'P0016','555-0116')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (17,'Quincy Martin',    'quincy@example.com',    'P0017','555-0117')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (18,'Rita Lee',         'rita@example.com',      'P0018','555-0118')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (19,'Sam Perez',        'sam@example.com',       'P0019','555-0119')
  INTO Passenger(passenger_id,name,email,passport_number,phone) VALUES (20,'Tina White',       'tina@example.com',      'P0020','555-0120')
SELECT * FROM dual;
COMMIT;


-- 2) Crew
INSERT ALL
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (1,'Alice Captain','Pilot',12,'LIC-0001')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (2,'Bob FirstOfficer','Co-Pilot',10,'LIC-0002')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (3,'Carol Stewardess','Flight Attendant',8,'LIC-0003')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (4,'David Crewman','Pilot',15,'LIC-0004')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (5,'Eva FlightAtt','Flight Attendant',11,'LIC-0005')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (6,'Frank CoPilot','Co-Pilot',13,'LIC-0006')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (7,'Grace Attendant','Flight Attendant',14,'LIC-0007')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (8,'Henry Captain','Pilot',20,'LIC-0008')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (9,'Ivy FirstOfficer','Co-Pilot',9,'LIC-0009')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (10,'Jack Stewardess','Flight Attendant',7,'LIC-0010')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (11,'Kathy Pilot','Pilot',16,'LIC-0011')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (12,'Leo Attendant','Flight Attendant',10,'LIC-0012')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (13,'Mona CoPilot','Co-Pilot',12,'LIC-0013')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (14,'Nick Attendant','Flight Attendant',9,'LIC-0014')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (15,'Olive Pilot','Pilot',18,'LIC-0015')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (16,'Paul Stewardess','Flight Attendant',14,'LIC-0016')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (17,'Quincy CoPilot','Co-Pilot',11,'LIC-0017')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (18,'Rita Attendant','Flight Attendant',13,'LIC-0018')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (19,'Sam Captain','Pilot',17,'LIC-0019')
INTO Crew(crew_id,name,role,experience_years,license_number) VALUES (20,'Tina FirstOfficer','Co-Pilot',15,'LIC-0020')
SELECT * FROM dual;
COMMIT;


-- 3) Airport 
INSERT ALL
  INTO Airport(airport_id,name,city,country,code) VALUES (1,'Los Angeles International','Los Angeles','USA','LAX')
  INTO Airport(airport_id,name,city,country,code) VALUES (2,'John F Kennedy Intl'       ,'New York'   ,'USA','JFK')
  INTO Airport(airport_id,name,city,country,code) VALUES (3,'O''Hare International'      ,'Chicago'    ,'USA','ORD')
  INTO Airport(airport_id,name,city,country,code) VALUES (4,'Hartsfield–Jackson Atlanta' ,'Atlanta'    ,'USA','ATL')
  INTO Airport(airport_id,name,city,country,code) VALUES (5,'Dallas/Fort Worth Intl'     ,'Dallas'     ,'USA','DFW')
  INTO Airport(airport_id,name,city,country,code) VALUES (6,'San Francisco Intl'         ,'San Francisco','USA','SFO')
  INTO Airport(airport_id,name,city,country,code) VALUES (7,'Seattle–Tacoma Intl'        ,'Seattle'    ,'USA','SEA')
SELECT * FROM dual;
COMMIT;

-- 4) Aircraft 
INSERT ALL
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (1,'B737' ,180,'Boeing')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (2,'A320' ,150,'Airbus')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (3,'B777' ,300,'Boeing')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (4,'A380' ,500,'Airbus')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (5,'B787' ,250,'Boeing')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (6,'A350' ,280,'Airbus')
  INTO Aircraft(aircraft_id,model,capacity,manufacturer) VALUES (7,'CRJ900',90,'Bombardier')
SELECT * FROM dual;
COMMIT;


-- 5) Flight_Status 
INSERT ALL
  INTO Flight_Status(status_id,description) VALUES (1,'Scheduled')
  INTO Flight_Status(status_id,description) VALUES (2,'Delayed')
  INTO Flight_Status(status_id,description) VALUES (3,'Cancelled')
  INTO Flight_Status(status_id,description) VALUES (4,'Boarding')
  INTO Flight_Status(status_id,description) VALUES (5,'Departed')
  INTO Flight_Status(status_id,description) VALUES (6,'Arrived')
  INTO Flight_Status(status_id,description) VALUES (7,'Diverted')
SELECT * FROM dual;
COMMIT;


-- 6) Route 
INSERT ALL
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (1,1,2,3983)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (2,2,3,1186)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (3,3,4,975)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (4,4,5,1215)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (5,5,6,1991)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (6,6,7,1092)
  INTO Route(route_id,from_airport_id,to_airport_id,distance_km) VALUES (7,7,1,1548)
SELECT * FROM dual;
COMMIT;

-- 7) Flight
INSERT ALL
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 1,1,1,TO_TIMESTAMP('2025-06-01 08:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-01 12:00:00','YYYY-MM-DD HH24:MI:SS'),1)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 2,2,2,TO_TIMESTAMP('2025-06-02 09:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-02 13:00:00','YYYY-MM-DD HH24:MI:SS'),2)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 3,3,3,TO_TIMESTAMP('2025-06-03 10:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-03 14:00:00','YYYY-MM-DD HH24:MI:SS'),3)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 4,4,4,TO_TIMESTAMP('2025-06-04 11:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-04 15:00:00','YYYY-MM-DD HH24:MI:SS'),4)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 5,5,5,TO_TIMESTAMP('2025-06-05 12:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-05 16:00:00','YYYY-MM-DD HH24:MI:SS'),5)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 6,6,6,TO_TIMESTAMP('2025-06-06 13:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-06 17:00:00','YYYY-MM-DD HH24:MI:SS'),6)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 7,7,7,TO_TIMESTAMP('2025-06-07 14:00:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-07 18:00:00','YYYY-MM-DD HH24:MI:SS'),7)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 8,1,2,TO_TIMESTAMP('2025-06-08 08:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-08 12:30:00','YYYY-MM-DD HH24:MI:SS'),1)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES ( 9,2,3,TO_TIMESTAMP('2025-06-09 09:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-09 13:30:00','YYYY-MM-DD HH24:MI:SS'),2)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (10,3,4,TO_TIMESTAMP('2025-06-10 10:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-10 14:30:00','YYYY-MM-DD HH24:MI:SS'),3)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (11,4,5,TO_TIMESTAMP('2025-06-11 11:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-11 15:30:00','YYYY-MM-DD HH24:MI:SS'),4)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (12,5,6,TO_TIMESTAMP('2025-06-12 12:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-12 16:30:00','YYYY-MM-DD HH24:MI:SS'),5)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (13,6,7,TO_TIMESTAMP('2025-06-13 13:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-13 17:30:00','YYYY-MM-DD HH24:MI:SS'),6)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (14,7,1,TO_TIMESTAMP('2025-06-14 14:30:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-14 18:30:00','YYYY-MM-DD HH24:MI:SS'),7)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (15,1,3,TO_TIMESTAMP('2025-06-15 08:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-15 12:45:00','YYYY-MM-DD HH24:MI:SS'),1)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (16,2,4,TO_TIMESTAMP('2025-06-16 09:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-16 13:45:00','YYYY-MM-DD HH24:MI:SS'),2)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (17,3,5,TO_TIMESTAMP('2025-06-17 10:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-17 14:45:00','YYYY-MM-DD HH24:MI:SS'),3)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (18,4,6,TO_TIMESTAMP('2025-06-18 11:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-18 15:45:00','YYYY-MM-DD HH24:MI:SS'),4)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (19,5,7,TO_TIMESTAMP('2025-06-19 12:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-19 16:45:00','YYYY-MM-DD HH24:MI:SS'),5)
  INTO Flight(flight_id,aircraft_id,route_id,departure_time,arrival_time,status_id)
    VALUES (20,6,1,TO_TIMESTAMP('2025-06-20 13:45:00','YYYY-MM-DD HH24:MI:SS'),
                    TO_TIMESTAMP('2025-06-20 17:45:00','YYYY-MM-DD HH24:MI:SS'),6)
SELECT * FROM dual;
COMMIT;

-- 8) Seat
INSERT ALL
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 1,1,'1A','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 2,1,'1B','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 3,1,'1C','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 4,1,'1D','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 5,1,'1E','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 6,1,'1F','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 7,2,'2A','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 8,2,'2B','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES ( 9,2,'2C','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (10,2,'2D','Economy')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (11,2,'2E','Business')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (12,2,'2F','Business')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (13,3,'3A','Business')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (14,3,'3B','Business')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (15,3,'3C','Business')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (16,4,'4A','First')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (17,4,'4B','First')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (18,4,'4C','First')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (19,5,'5A','First')
  INTO Seat(seat_id,aircraft_id,seat_number,class) VALUES (20,5,'5B','First')
SELECT * FROM dual;
COMMIT;


-- 9) Booking 
INSERT ALL
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 1, 1, TO_DATE('2025-05-01','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 2, 2, TO_DATE('2025-05-02','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 3, 3, TO_DATE('2025-05-03','YYYY-MM-DD'),'Pending')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 4, 4, TO_DATE('2025-05-04','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 5, 5, TO_DATE('2025-05-05','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 6, 6, TO_DATE('2025-05-06','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 7, 7, TO_DATE('2025-05-07','YYYY-MM-DD'),'Pending')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 8, 8, TO_DATE('2025-05-08','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES ( 9, 9, TO_DATE('2025-05-09','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (10,10, TO_DATE('2025-05-10','YYYY-MM-DD'),'Pending')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (11,11, TO_DATE('2025-05-11','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (12,12, TO_DATE('2025-05-12','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (13,13, TO_DATE('2025-05-13','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (14,14, TO_DATE('2025-05-14','YYYY-MM-DD'),'Pending')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (15,15, TO_DATE('2025-05-15','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (16,16, TO_DATE('2025-05-16','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (17,17, TO_DATE('2025-05-17','YYYY-MM-DD'),'Pending')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (18,18, TO_DATE('2025-05-18','YYYY-MM-DD'),'Confirmed')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (19,19, TO_DATE('2025-05-19','YYYY-MM-DD'),'Cancelled')
  INTO Booking(booking_id,passenger_id,booking_date,status) VALUES (20,20, TO_DATE('2025-05-20','YYYY-MM-DD'),'Pending')
SELECT * FROM dual;
COMMIT;


-- 10) Payment (20 rows – bigger table)
INSERT ALL
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 1,  1,105.00,'CreditCard',TO_DATE('2025-05-02','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 2,  2,110.00,'PayPal'    ,TO_DATE('2025-05-03','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 3,  3,115.00,'Cash'      ,TO_DATE('2025-05-04','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 4,  4,120.00,'CreditCard',TO_DATE('2025-05-05','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 5,  5,125.00,'PayPal'    ,TO_DATE('2025-05-06','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 6,  6,130.00,'Cash'      ,TO_DATE('2025-05-07','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 7,  7,135.00,'CreditCard',TO_DATE('2025-05-08','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 8,  8,140.00,'PayPal'    ,TO_DATE('2025-05-09','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES ( 9,  9,145.00,'Cash'      ,TO_DATE('2025-05-10','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (10, 10,150.00,'CreditCard',TO_DATE('2025-05-11','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (11, 11,155.00,'PayPal'    ,TO_DATE('2025-05-12','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (12, 12,160.00,'Cash'      ,TO_DATE('2025-05-13','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (13, 13,165.00,'CreditCard',TO_DATE('2025-05-14','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (14, 14,170.00,'PayPal'    ,TO_DATE('2025-05-15','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (15, 15,175.00,'Cash'      ,TO_DATE('2025-05-16','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (16, 16,180.00,'CreditCard',TO_DATE('2025-05-17','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (17, 17,185.00,'PayPal'    ,TO_DATE('2025-05-18','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (18, 18,190.00,'Cash'      ,TO_DATE('2025-05-19','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (19, 19,195.00,'CreditCard',TO_DATE('2025-05-20','YYYY-MM-DD'))
  INTO Payment(payment_id,booking_id,amount,payment_method,payment_date) VALUES (20, 20,200.00,'PayPal'    ,TO_DATE('2025-05-21','YYYY-MM-DD'))
SELECT * FROM dual;
COMMIT;


-- 11) Ticket (20 rows – bigger table)
INSERT ALL
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 1,  1,  1,  1, 210.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 2,  2,  2,  2, 215.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 3,  3,  3,  3, 220.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 4,  4,  4,  4, 225.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 5,  5,  5,  5, 230.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 6,  6,  6,  6, 235.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 7,  7,  7,  7, 240.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 8,  8,  8,  8, 245.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES ( 9,  9,  9,  9, 250.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (10, 10, 10, 10,255.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (11, 11, 11, 11,260.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (12, 12, 12, 12,265.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (13, 13, 13, 13,270.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (14, 14, 14, 14,275.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (15, 15, 15, 15,280.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (16, 16, 16, 16,285.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (17, 17, 17, 17,290.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (18, 18, 18, 18,295.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (19, 19, 19, 19,300.00)
  INTO Ticket(ticket_id,booking_id,flight_id,seat_id,price) VALUES (20, 20, 20, 20,305.00)
SELECT * FROM dual;
COMMIT;



-- 12) Frequent_Flyer (7 rows – small table)
INSERT ALL
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (1,1,15000,'Silver')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (2,2,30000,'Gold')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (3,3,45000,'Platinum')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (4,4,12000,'Silver')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (5,5,25000,'Gold')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (6,6,50000,'Platinum')
  INTO Frequent_Flyer(ff_id,passenger_id,miles_earned,tier) VALUES (7,7,10000,'Silver')
SELECT * FROM dual;
COMMIT;


-- 13) Luggage (7 rows – small table)
INSERT ALL
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (1,1,15.5,'TAG001')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (2,2,12.0,'TAG002')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (3,3,20.3,'TAG003')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (4,4,18.7,'TAG004')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (5,5,22.1,'TAG005')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (6,6,19.4,'TAG006')
  INTO Luggage(luggage_id,passenger_id,weight,tag_number) VALUES (7,7,16.8,'TAG007')
SELECT * FROM dual;
COMMIT;


-- 14) Checkin (7 rows – small table)
INSERT ALL
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (1,1, TO_TIMESTAMP('2025-06-01 07:00:00','YYYY-MM-DD HH24:MI:SS'),'A1')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (2,2, TO_TIMESTAMP('2025-06-02 08:00:00','YYYY-MM-DD HH24:MI:SS'),'B2')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (3,3, TO_TIMESTAMP('2025-06-03 09:00:00','YYYY-MM-DD HH24:MI:SS'),'C3')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (4,4, TO_TIMESTAMP('2025-06-04 10:00:00','YYYY-MM-DD HH24:MI:SS'),'D4')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (5,5, TO_TIMESTAMP('2025-06-05 11:00:00','YYYY-MM-DD HH24:MI:SS'),'E5')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (6,6, TO_TIMESTAMP('2025-06-06 12:00:00','YYYY-MM-DD HH24:MI:SS'),'F6')
  INTO Checkin(checkin_id,ticket_id,checkin_time,gate) VALUES (7,7, TO_TIMESTAMP('2025-06-07 13:00:00','YYYY-MM-DD HH24:MI:SS'),'G7')
SELECT * FROM dual;
COMMIT;


-- 15) Crew_Assignment (7 rows – small table)
INSERT ALL
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (1,1,1)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (2,2,2)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (3,3,3)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (4,4,4)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (5,5,5)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (6,6,6)
  INTO Crew_Assignment(assignment_id,crew_id,flight_id) VALUES (7,7,7)
SELECT * FROM dual;
COMMIT;



-- 16) Discount_Code (7 rows – small table)
INSERT ALL
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('DISC10','10% off promo'   ,10,TO_DATE('2025-12-31','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('SPRING15','Spring sale 15%',15,TO_DATE('2025-11-30','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('SUMMER20','Summer sale 20%',20,TO_DATE('2025-10-31','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('FALL25','Fall sale 25%'    ,25,TO_DATE('2025-09-30','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('WINTER30','Winter sale 30%',30,TO_DATE('2025-08-31','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('VIP35','VIP 35% off'       ,35,TO_DATE('2025-07-31','YYYY-MM-DD'))
  INTO Discount_Code(code,description,discount_percentage,valid_until) VALUES ('NEWUSER40','New user 40%'   ,40,TO_DATE('2025-12-31','YYYY-MM-DD'))
SELECT * FROM dual;
COMMIT;

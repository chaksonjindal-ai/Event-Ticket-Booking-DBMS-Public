-- ================================================================
-- COMPLETE DBMS PROJECT
-- Event Ticket Booking and Management System
-- Database: EventTicketDB | MySQL 8.0.16+
--
-- Run this file from top to bottom in MySQL Workbench.
-- It includes all 13 normalized tables, sample data, verification
-- queries, 2 functions, 2 procedures, 2 cursor programs and 2 triggers.
--
-- WARNING: DROP DATABASE removes an existing EventTicketDB database.
-- Comment out the DROP DATABASE line if you need to preserve existing data.
-- ================================================================

DROP DATABASE IF EXISTS EventTicketDB;
CREATE DATABASE EventTicketDB;
USE EventTicketDB;

-- ================================================================
-- PHASE 3: TABLE CREATION (13 TABLES)
-- ================================================================

CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    GivenName VARCHAR(60) NOT NULL,
    FamilyName VARCHAR(60) NOT NULL,
    CustomerEmail VARCHAR(150) NOT NULL UNIQUE,
    CustomerPhone VARCHAR(20),
    CustomerStreet VARCHAR(150),
    CustomerCity VARCHAR(80),
    CustomerState VARCHAR(80),
    CustomerPostalCode VARCHAR(12),
    AccountStatus VARCHAR(12) NOT NULL DEFAULT 'Active',
    RegistrationDate DATE NOT NULL,
    CHECK (AccountStatus IN ('Active','Suspended'))
);

CREATE TABLE Organizer (
    OrganizerID INT PRIMARY KEY,
    OrganizerName VARCHAR(120) NOT NULL,
    OrganizerContactEmail VARCHAR(150) NOT NULL UNIQUE,
    OrganizerContactPhone VARCHAR(20),
    OrganisationType VARCHAR(40),
    OrganizerStatus VARCHAR(10) NOT NULL DEFAULT 'Active',
    CHECK (OrganizerStatus IN ('Active','Inactive'))
);

CREATE TABLE EventCategory (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(80) NOT NULL UNIQUE,
    CategoryDescription VARCHAR(255),
    CategoryStatus VARCHAR(10) NOT NULL DEFAULT 'Active',
    CHECK (CategoryStatus IN ('Active','Inactive'))
);

CREATE TABLE Venue (
    VenueID INT PRIMARY KEY,
    VenueName VARCHAR(120) NOT NULL,
    VenueStreet VARCHAR(150) NOT NULL,
    VenueCity VARCHAR(80) NOT NULL,
    VenueState VARCHAR(80) NOT NULL,
    VenuePostalCode VARCHAR(12) NOT NULL,
    VenueCapacity INT NOT NULL,
    VenueStatus VARCHAR(10) NOT NULL DEFAULT 'Active',
    CHECK (VenueCapacity > 0),
    CHECK (VenueStatus IN ('Active','Inactive'))
);

CREATE TABLE VenueSection (
    SectionID INT PRIMARY KEY,
    SectionName VARCHAR(80) NOT NULL,
    SectionType VARCHAR(20) NOT NULL,
    SectionCapacity INT NOT NULL,
    VenueID INT NOT NULL,
    UNIQUE (VenueID, SectionName),
    CHECK (SectionType IN ('Reserved','GeneralAdmission')),
    CHECK (SectionCapacity > 0),
    FOREIGN KEY (VenueID) REFERENCES Venue(VenueID)
);

CREATE TABLE Seat (
    SeatID INT PRIMARY KEY,
    RowLabel VARCHAR(10) NOT NULL,
    SeatNumber INT NOT NULL,
    SeatStatus VARCHAR(12) NOT NULL DEFAULT 'Available',
    SectionID INT NOT NULL,
    UNIQUE (SectionID, RowLabel, SeatNumber),
    CHECK (SeatNumber > 0),
    CHECK (SeatStatus IN ('Available','Blocked')),
    FOREIGN KEY (SectionID) REFERENCES VenueSection(SectionID)
);

CREATE TABLE Event (
    EventID INT PRIMARY KEY,
    EventTitle VARCHAR(150) NOT NULL,
    EventDescription TEXT,
    StartDateTime DATETIME NOT NULL,
    EndDateTime DATETIME NOT NULL,
    EventStatus VARCHAR(12) NOT NULL DEFAULT 'Draft',
    OrganizerID INT NOT NULL,
    CategoryID INT NOT NULL,
    VenueID INT NOT NULL,
    CHECK (EndDateTime > StartDateTime),
    CHECK (EventStatus IN ('Draft','Published','Cancelled','Completed')),
    FOREIGN KEY (OrganizerID) REFERENCES Organizer(OrganizerID),
    FOREIGN KEY (CategoryID) REFERENCES EventCategory(CategoryID),
    FOREIGN KEY (VenueID) REFERENCES Venue(VenueID)
);

CREATE TABLE TicketType (
    TicketTypeID INT PRIMARY KEY,
    TicketTypeName VARCHAR(80) NOT NULL,
    BasePrice DECIMAL(10,2) NOT NULL,
    QuantityLimit INT NOT NULL,
    SalesStart DATETIME NOT NULL,
    SalesEnd DATETIME NOT NULL,
    TicketTypeStatus VARCHAR(12) NOT NULL DEFAULT 'OnSale',
    EventID INT NOT NULL,
    SectionID INT NULL,
    CHECK (BasePrice >= 0),
    CHECK (QuantityLimit > 0),
    CHECK (SalesEnd >= SalesStart),
    CHECK (TicketTypeStatus IN ('OnSale','Paused','SoldOut','Closed')),
    FOREIGN KEY (EventID) REFERENCES Event(EventID),
    FOREIGN KEY (SectionID) REFERENCES VenueSection(SectionID)
);

CREATE TABLE Booking (
    BookingID INT PRIMARY KEY,
    BookingDateTime DATETIME NOT NULL,
    BookingStatus VARCHAR(12) NOT NULL DEFAULT 'Pending',
    TotalAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CustomerID INT NOT NULL,
    EventID INT NOT NULL,
    CHECK (BookingStatus IN ('Pending','Confirmed','Cancelled','Expired')),
    CHECK (TotalAmount >= 0),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    FOREIGN KEY (EventID) REFERENCES Event(EventID)
);

CREATE TABLE BookingLine (
    BookingID INT NOT NULL,
    TicketTypeID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPriceAtBooking DECIMAL(10,2) NOT NULL,
    DiscountAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    LineAmount DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (BookingID, TicketTypeID),
    CHECK (Quantity > 0),
    CHECK (UnitPriceAtBooking >= 0),
    CHECK (DiscountAmount >= 0),
    CHECK (LineAmount >= 0),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (TicketTypeID) REFERENCES TicketType(TicketTypeID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY,
    PaymentReference VARCHAR(80) NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod VARCHAR(30) NOT NULL,
    PaymentDateTime DATETIME NOT NULL,
    PaymentStatus VARCHAR(12) NOT NULL,
    BookingID INT NOT NULL UNIQUE,
    CHECK (Amount > 0),
    CHECK (PaymentStatus IN ('Initiated','Successful','Failed','Refunded')),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

CREATE TABLE Ticket (
    TicketID INT PRIMARY KEY,
    TicketCode VARCHAR(80) NOT NULL UNIQUE,
    TicketStatus VARCHAR(12) NOT NULL DEFAULT 'Issued',
    IssueDateTime DATETIME NOT NULL,
    BookingID INT NOT NULL,
    TicketTypeID INT NOT NULL,
    SeatID INT NULL,
    CHECK (TicketStatus IN ('Issued','Used','Cancelled')),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (TicketTypeID) REFERENCES TicketType(TicketTypeID),
    FOREIGN KEY (SeatID) REFERENCES Seat(SeatID)
);

CREATE TABLE CheckIn (
    CheckInID INT PRIMARY KEY,
    CheckInDateTime DATETIME NOT NULL,
    CheckInStatus VARCHAR(10) NOT NULL,
    Gate VARCHAR(30),
    StaffIdentifier VARCHAR(60) NOT NULL,
    TicketID INT NOT NULL UNIQUE,
    CHECK (CheckInStatus IN ('Accepted','Rejected')),
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID)
);

-- ================================================================
-- PHASE 3: SAMPLE DATA
-- ================================================================

INSERT INTO Customer VALUES
(1,'Aarav','Sharma','aarav@example.com','9876500001','12 Park Road','Patiala','Punjab','147001','Active','2026-01-10'),
(2,'Meera','Kapoor','meera@example.com','9876500002','8 Model Town','Patiala','Punjab','147002','Active','2026-02-12');

INSERT INTO Organizer VALUES
(10,'North Star Events','contact@northstar.example','9876500010','Company','Active'),
(11,'Campus Live','hello@campuslive.example','9876500011','Institution','Active');

INSERT INTO EventCategory VALUES
(20,'Music','Live music performances','Active'),
(21,'Education','Talks and learning events','Active');

INSERT INTO Venue VALUES
(30,'City Auditorium','Mall Road','Patiala','Punjab','147001',1000,'Active'),
(31,'College Ground','University Road','Patiala','Punjab','147002',5000,'Active');

INSERT INTO VenueSection VALUES
(40,'Balcony','Reserved',200,30),
(41,'Open Ground','GeneralAdmission',800,30),
(42,'Main Field','GeneralAdmission',5000,31);

INSERT INTO Seat VALUES
(50,'A',1,'Available',40),
(51,'A',2,'Available',40);

INSERT INTO Event VALUES
(60,'Winter Music Night','An evening concert','2026-12-10 18:00:00','2026-12-10 22:00:00','Published',10,20,30),
(61,'Technology Seminar','Student technology seminar','2026-12-15 10:00:00','2026-12-15 16:00:00','Published',11,21,31);

INSERT INTO TicketType VALUES
(70,'Balcony Seat',1200.00,200,'2026-10-01 09:00:00','2026-12-09 23:59:00','OnSale',60,40),
(71,'General Entry',600.00,800,'2026-10-01 09:00:00','2026-12-09 23:59:00','OnSale',60,41),
(72,'Student Pass',0.00,500,'2026-11-01 09:00:00','2026-12-14 23:59:00','OnSale',61,42);

INSERT INTO Booking VALUES
(80,'2026-11-05 12:30:00','Confirmed',1800.00,1,60),
(81,'2026-11-06 14:15:00','Pending',0.00,2,61);

INSERT INTO BookingLine VALUES
(80,70,1,1200.00,0.00,1200.00),
(80,71,1,600.00,0.00,600.00),
(81,72,2,0.00,0.00,0.00);

INSERT INTO Payment VALUES
(90,'PAY-2026-0001',1800.00,'UPI','2026-11-05 12:32:00','Successful',80);

INSERT INTO Ticket VALUES
(100,'TKT-WMN-0001','Issued','2026-11-05 12:33:00',80,70,50),
(101,'TKT-WMN-0002','Issued','2026-11-05 12:33:05',80,71,NULL);

INSERT INTO CheckIn VALUES
(110,'2026-12-10 18:15:00','Accepted','Gate A','STAFF-01',100);

-- ================================================================
-- PHASE 4: STORED PROGRAMS
-- ================================================================

DROP TRIGGER IF EXISTS trg_ticket_validate_before_insert;
DROP TRIGGER IF EXISTS trg_checkin_update_ticket_after_insert;
DROP PROCEDURE IF EXISTS sp_cursor_event_sales_report;
DROP PROCEDURE IF EXISTS sp_cursor_customer_booking_summary;
DROP PROCEDURE IF EXISTS sp_create_booking;
DROP PROCEDURE IF EXISTS sp_record_payment;
DROP FUNCTION IF EXISTS fn_booking_total;
DROP FUNCTION IF EXISTS fn_tickets_remaining;

DELIMITER $$

-- FUNCTION 1: Total amount of a booking from its booking lines.
CREATE FUNCTION fn_booking_total(p_BookingID INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_total = 0.00;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    SELECT COALESCE(SUM(LineAmount), 0.00)
      INTO v_total
      FROM BookingLine
     WHERE BookingID = p_BookingID;

    RETURN v_total;
END$$

-- FUNCTION 2: Remaining inventory, counting Pending and Confirmed bookings.
CREATE FUNCTION fn_tickets_remaining(p_TicketTypeID INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_limit INT DEFAULT NULL;
    DECLARE v_reserved INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_limit = NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

    SELECT QuantityLimit
      INTO v_limit
      FROM TicketType
     WHERE TicketTypeID = p_TicketTypeID;

    IF v_limit IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(bl.Quantity), 0)
      INTO v_reserved
      FROM BookingLine AS bl
      JOIN Booking AS b ON b.BookingID = bl.BookingID
     WHERE bl.TicketTypeID = p_TicketTypeID
       AND b.BookingStatus IN ('Pending','Confirmed');

    RETURN GREATEST(v_limit - v_reserved, 0);
END$$

-- PROCEDURE 1: Create a pending booking and one booking line.
CREATE PROCEDURE sp_create_booking(
    IN p_BookingID INT,
    IN p_CustomerID INT,
    IN p_EventID INT,
    IN p_TicketTypeID INT,
    IN p_Quantity INT,
    IN p_DiscountAmount DECIMAL(10,2),
    OUT p_TotalAmount DECIMAL(10,2)
)
BEGIN
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_unit_price DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_sales_start DATETIME;
    DECLARE v_sales_end DATETIME;
    DECLARE v_type_status VARCHAR(12);
    DECLARE v_remaining INT DEFAULT NULL;
    DECLARE v_subtotal DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_line_amount DECIMAL(10,2) DEFAULT 0.00;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_TotalAmount = NULL;

    IF p_Quantity IS NULL OR p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    IF p_DiscountAmount IS NULL OR p_DiscountAmount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Discount cannot be negative or NULL';
    END IF;

    START TRANSACTION;

    SET v_found = 1;
    SELECT CustomerID INTO @v_customer_check
      FROM Customer
     WHERE CustomerID = p_CustomerID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    SET v_found = 1;
    SELECT BasePrice, SalesStart, SalesEnd, TicketTypeStatus
      INTO v_unit_price, v_sales_start, v_sales_end, v_type_status
      FROM TicketType
     WHERE TicketTypeID = p_TicketTypeID
       AND EventID = p_EventID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket type does not belong to this event or does not exist';
    END IF;

    IF v_type_status <> 'OnSale'
       OR NOW() < v_sales_start
       OR NOW() > v_sales_end THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket type is not currently on sale';
    END IF;

    SET v_remaining = fn_tickets_remaining(p_TicketTypeID);

    IF v_remaining IS NULL OR p_Quantity > v_remaining THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Requested quantity exceeds available ticket inventory';
    END IF;

    SET v_subtotal = v_unit_price * p_Quantity;

    IF p_DiscountAmount > v_subtotal THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Discount cannot exceed the line subtotal';
    END IF;

    SET v_line_amount = v_subtotal - p_DiscountAmount;

    INSERT INTO Booking
        (BookingID, BookingDateTime, BookingStatus, TotalAmount, CustomerID, EventID)
    VALUES
        (p_BookingID, NOW(), 'Pending', 0.00, p_CustomerID, p_EventID);

    INSERT INTO BookingLine
        (BookingID, TicketTypeID, Quantity, UnitPriceAtBooking, DiscountAmount, LineAmount)
    VALUES
        (p_BookingID, p_TicketTypeID, p_Quantity, v_unit_price,
         p_DiscountAmount, v_line_amount);

    UPDATE Booking
       SET TotalAmount = v_line_amount
     WHERE BookingID = p_BookingID;

    SET p_TotalAmount = v_line_amount;
    COMMIT;
END$$

-- PROCEDURE 2: Record successful payment and confirm booking.
CREATE PROCEDURE sp_record_payment(
    IN p_PaymentID INT,
    IN p_PaymentReference VARCHAR(80),
    IN p_BookingID INT,
    IN p_Amount DECIMAL(10,2),
    IN p_PaymentMethod VARCHAR(30),
    OUT p_Result VARCHAR(100)
)
BEGIN
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_total DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_booking_status VARCHAR(12);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_Result = 'Payment not recorded';
    START TRANSACTION;

    SET v_found = 1;
    SELECT TotalAmount, BookingStatus
      INTO v_total, v_booking_status
      FROM Booking
     WHERE BookingID = p_BookingID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;

    IF v_booking_status <> 'Pending' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Pending bookings can be paid';
    END IF;

    IF p_Amount IS NULL OR p_Amount <= 0 OR p_Amount <> v_total THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be positive and equal the booking total';
    END IF;

    INSERT INTO Payment
        (PaymentID, PaymentReference, Amount, PaymentMethod,
         PaymentDateTime, PaymentStatus, BookingID)
    VALUES
        (p_PaymentID, p_PaymentReference, p_Amount, p_PaymentMethod,
         NOW(), 'Successful', p_BookingID);

    UPDATE Booking
       SET BookingStatus = 'Confirmed'
     WHERE BookingID = p_BookingID;

    SET p_Result = 'Payment successful; booking confirmed';
    COMMIT;
END$$

-- CURSOR PROGRAM 1: Event-wise ticket sales and revenue report.
CREATE PROCEDURE sp_cursor_event_sales_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_event_id INT;
    DECLARE v_event_title VARCHAR(150);
    DECLARE v_tickets_sold INT DEFAULT 0;
    DECLARE v_revenue DECIMAL(12,2) DEFAULT 0.00;

    DECLARE cur_events CURSOR FOR
        SELECT EventID, EventTitle FROM Event ORDER BY EventID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_event_sales_report;
    CREATE TEMPORARY TABLE tmp_event_sales_report (
        EventID INT,
        EventTitle VARCHAR(150),
        TicketsSold INT,
        ConfirmedRevenue DECIMAL(12,2)
    );

    OPEN cur_events;

    event_loop: LOOP
        FETCH cur_events INTO v_event_id, v_event_title;

        IF v_done = 1 THEN
            LEAVE event_loop;
        END IF;

        SELECT COALESCE(SUM(bl.Quantity), 0),
               COALESCE(SUM(bl.LineAmount), 0.00)
          INTO v_tickets_sold, v_revenue
          FROM Booking AS b
          JOIN BookingLine AS bl ON bl.BookingID = b.BookingID
         WHERE b.EventID = v_event_id
           AND b.BookingStatus = 'Confirmed';

        INSERT INTO tmp_event_sales_report
            (EventID, EventTitle, TicketsSold, ConfirmedRevenue)
        VALUES
            (v_event_id, v_event_title, v_tickets_sold, v_revenue);
    END LOOP;

    CLOSE cur_events;

    SELECT EventID, EventTitle, TicketsSold, ConfirmedRevenue
      FROM tmp_event_sales_report
     ORDER BY EventID;
END$$

-- CURSOR PROGRAM 2: Customer-wise confirmed booking summary.
CREATE PROCEDURE sp_cursor_customer_booking_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_customer_id INT;
    DECLARE v_given_name VARCHAR(60);
    DECLARE v_family_name VARCHAR(60);
    DECLARE v_booking_count INT DEFAULT 0;
    DECLARE v_confirmed_value DECIMAL(12,2) DEFAULT 0.00;

    DECLARE cur_customers CURSOR FOR
        SELECT CustomerID, GivenName, FamilyName
          FROM Customer
         ORDER BY CustomerID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_customer_booking_summary;
    CREATE TEMPORARY TABLE tmp_customer_booking_summary (
        CustomerID INT,
        CustomerName VARCHAR(125),
        ConfirmedBookings INT,
        ConfirmedBookingValue DECIMAL(12,2)
    );

    OPEN cur_customers;

    customer_loop: LOOP
        FETCH cur_customers
         INTO v_customer_id, v_given_name, v_family_name;

        IF v_done = 1 THEN
            LEAVE customer_loop;
        END IF;

        SELECT COUNT(*), COALESCE(SUM(TotalAmount), 0.00)
          INTO v_booking_count, v_confirmed_value
          FROM Booking
         WHERE CustomerID = v_customer_id
           AND BookingStatus = 'Confirmed';

        INSERT INTO tmp_customer_booking_summary
            (CustomerID, CustomerName, ConfirmedBookings, ConfirmedBookingValue)
        VALUES
            (v_customer_id, CONCAT(v_given_name, ' ', v_family_name),
             v_booking_count, v_confirmed_value);
    END LOOP;

    CLOSE cur_customers;

    SELECT CustomerID, CustomerName, ConfirmedBookings, ConfirmedBookingValue
      FROM tmp_customer_booking_summary
     ORDER BY CustomerID;
END$$

-- TRIGGER 1: Validate ticket before it is inserted.
CREATE TRIGGER trg_ticket_validate_before_insert
BEFORE INSERT ON Ticket
FOR EACH ROW
BEGIN
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_booking_status VARCHAR(12);
    DECLARE v_booking_event INT;
    DECLARE v_ticket_event INT;
    DECLARE v_ticket_section INT;
    DECLARE v_seat_section INT;
    DECLARE v_seat_status VARCHAR(12);
    DECLARE v_payment_count INT DEFAULT 0;
    DECLARE v_seat_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    SET v_found = 1;
    SELECT BookingStatus, EventID
      INTO v_booking_status, v_booking_event
      FROM Booking
     WHERE BookingID = NEW.BookingID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket cannot be issued: booking not found';
    END IF;

    IF v_booking_status <> 'Confirmed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket can only be issued for a Confirmed booking';
    END IF;

    SELECT COUNT(*)
      INTO v_payment_count
      FROM Payment
     WHERE BookingID = NEW.BookingID
       AND PaymentStatus = 'Successful';

    IF v_payment_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket cannot be issued without a successful payment';
    END IF;

    SET v_found = 1;
    SELECT EventID, SectionID
      INTO v_ticket_event, v_ticket_section
      FROM TicketType
     WHERE TicketTypeID = NEW.TicketTypeID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket type does not exist';
    END IF;

    IF v_ticket_event <> v_booking_event THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ticket type event does not match booking event';
    END IF;

    IF NEW.SeatID IS NOT NULL THEN
        SET v_found = 1;
        SELECT SectionID, SeatStatus
          INTO v_seat_section, v_seat_status
          FROM Seat
         WHERE SeatID = NEW.SeatID;

        IF v_found = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Selected seat does not exist';
        END IF;

        IF v_ticket_section IS NULL OR v_seat_section <> v_ticket_section THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Selected seat does not belong to the ticket type section';
        END IF;

        IF v_seat_status <> 'Available' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Selected seat is not available';
        END IF;

        SELECT COUNT(*)
          INTO v_seat_count
          FROM Ticket
         WHERE SeatID = NEW.SeatID
           AND TicketStatus IN ('Issued','Used');

        IF v_seat_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Selected seat is already allocated to an active ticket';
        END IF;
    END IF;
END$$

-- TRIGGER 2: Accepted check-in automatically marks ticket as Used.
CREATE TRIGGER trg_checkin_update_ticket_after_insert
AFTER INSERT ON CheckIn
FOR EACH ROW
BEGIN
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_ticket_status VARCHAR(12);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    SET v_found = 1;
    SELECT TicketStatus
      INTO v_ticket_status
      FROM Ticket
     WHERE TicketID = NEW.TicketID;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Check-in ticket does not exist';
    END IF;

    IF v_ticket_status <> 'Issued' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an Issued ticket can be checked in';
    END IF;

    IF NEW.CheckInStatus = 'Accepted' THEN
        UPDATE Ticket
           SET TicketStatus = 'Used'
         WHERE TicketID = NEW.TicketID;
    END IF;
END$$

DELIMITER ;

-- ================================================================
-- PHASE 4: DEMONSTRATION EVENT AND TICKET TYPE
-- ================================================================

INSERT INTO Event
    (EventID, EventTitle, EventDescription, StartDateTime, EndDateTime,
     EventStatus, OrganizerID, CategoryID, VenueID)
VALUES
    (62, 'Phase 4 Demonstration Event',
     'Event used to demonstrate stored programs',
     '2027-01-20 18:00:00', '2027-01-20 21:00:00',
     'Published', 10, 20, 31);

INSERT INTO TicketType
    (TicketTypeID, TicketTypeName, BasePrice, QuantityLimit,
     SalesStart, SalesEnd, TicketTypeStatus, EventID, SectionID)
VALUES
    (73, 'Phase 4 Demo Pass', 1000.00, 100,
     '2026-12-01 09:00:00', '2027-01-19 23:59:00',
     'OnSale', 62, 42);

-- ================================================================
-- VERIFICATION QUERIES
-- ================================================================

SHOW TABLES;
DESCRIBE Customer;
DESCRIBE BookingLine;
SHOW CREATE TABLE Payment;

SELECT * FROM Customer;
SELECT * FROM Event;
SELECT * FROM BookingLine;
SELECT * FROM Ticket;

-- Bookings with customer and event details.
SELECT b.BookingID, c.GivenName, c.FamilyName,
       e.EventTitle, b.BookingStatus, b.TotalAmount
FROM Booking AS b
JOIN Customer AS c ON c.CustomerID = b.CustomerID
JOIN Event AS e ON e.EventID = b.EventID
ORDER BY b.BookingID;

-- Booking lines with ticket types.
SELECT bl.BookingID, tt.TicketTypeName, bl.Quantity,
       bl.UnitPriceAtBooking, bl.DiscountAmount, bl.LineAmount
FROM BookingLine AS bl
JOIN TicketType AS tt ON tt.TicketTypeID = bl.TicketTypeID
ORDER BY bl.BookingID, tt.TicketTypeID;

-- Tickets and check-in details.
SELECT t.TicketCode, t.TicketStatus, e.EventTitle,
       ci.CheckInDateTime, ci.CheckInStatus, ci.Gate
FROM Ticket AS t
JOIN Booking AS b ON b.BookingID = t.BookingID
JOIN Event AS e ON e.EventID = b.EventID
LEFT JOIN CheckIn AS ci ON ci.TicketID = t.TicketID;

-- Compare stored booking totals with calculated totals.
SELECT b.BookingID, b.TotalAmount,
       COALESCE(SUM(bl.LineAmount), 0) AS CalculatedTotal
FROM Booking AS b
LEFT JOIN BookingLine AS bl ON bl.BookingID = b.BookingID
GROUP BY b.BookingID, b.TotalAmount;

-- ================================================================
-- EXECUTION OF PHASE 4 PROGRAMS
-- ================================================================

-- Cursor 1: event-wise sales report.
CALL sp_cursor_event_sales_report();

-- Cursor 2: customer-wise booking summary.
CALL sp_cursor_customer_booking_summary();

-- Function 1: expected 1800.00 for booking 80.
SELECT fn_booking_total(80) AS Booking80Total;

-- Function 2: expected 100 before booking 82.
SELECT fn_tickets_remaining(73) AS RemainingBeforeBooking;

-- Procedure 1: create booking 82 for two demo passes, discount 100.
SET @new_total = 0;
CALL sp_create_booking(82, 1, 62, 73, 2, 100.00, @new_total);
SELECT @new_total AS CreatedBookingTotal;

-- Procedure 2: record payment and confirm booking 82.
SET @payment_result = '';
CALL sp_record_payment(92, 'PAY-PHASE4-0092', 82, 1900.00, 'UPI', @payment_result);
SELECT @payment_result AS PaymentResult;

-- Trigger 1: issue ticket after successful payment.
INSERT INTO Ticket
    (TicketID, TicketCode, TicketStatus, IssueDateTime,
     BookingID, TicketTypeID, SeatID)
VALUES
    (102, 'TKT-PHASE4-0102', 'Issued', NOW(), 82, 73, NULL);

-- Trigger 2: accepted check-in automatically changes status to Used.
INSERT INTO CheckIn
    (CheckInID, CheckInDateTime, CheckInStatus, Gate, StaffIdentifier, TicketID)
VALUES
    (111, NOW(), 'Accepted', 'Gate Demo', 'STAFF-DEMO', 102);

SELECT TicketID, TicketCode, TicketStatus
FROM Ticket
WHERE TicketID = 102;

-- Final checks: expected booking total 1900.00 and remaining inventory 98.
SELECT fn_booking_total(82) AS Booking82Total;
SELECT fn_tickets_remaining(73) AS RemainingAfterBooking;

SELECT b.BookingID, b.BookingStatus, b.TotalAmount,
       p.PaymentReference, p.PaymentStatus
FROM Booking AS b
JOIN Payment AS p ON p.BookingID = b.BookingID
WHERE b.BookingID = 82;

-- ================================================================
-- OPTIONAL NEGATIVE TESTS (UNCOMMENT AND RUN INDIVIDUALLY)
-- Each statement is expected to raise a business-rule/constraint error.
-- ================================================================

-- Duplicate customer email: UNIQUE constraint should reject.
-- INSERT INTO Customer
-- (CustomerID, GivenName, FamilyName, CustomerEmail, RegistrationDate)
-- VALUES (3, 'Test', 'User', 'aarav@example.com', '2026-11-07');

-- Orphan foreign key: FK should reject.
-- INSERT INTO Booking
-- (BookingID, BookingDateTime, BookingStatus, TotalAmount, CustomerID, EventID)
-- VALUES (999, NOW(), 'Pending', 0, 9999, 60);

-- Invalid event date range: CHECK should reject.
-- INSERT INTO Event
-- (EventID, EventTitle, StartDateTime, EndDateTime, EventStatus,
--  OrganizerID, CategoryID, VenueID)
-- VALUES (999, 'Invalid Event', '2026-12-20 12:00:00',
--         '2026-12-20 10:00:00', 'Draft', 10, 20, 30);

-- Duplicate payment for booking 80: UNIQUE BookingID should reject.
-- INSERT INTO Payment
-- (PaymentID, PaymentReference, Amount, PaymentMethod, PaymentDateTime,
--  PaymentStatus, BookingID)
-- VALUES (91, 'PAY-2026-0002', 100, 'UPI', NOW(), 'Successful', 80);

-- Wrong payment amount: procedure should reject.
-- CALL sp_record_payment(93, 'PAY-BAD-0093', 82, 100.00, 'UPI', @payment_result);

-- Ticket for unconfirmed booking 81: Trigger 1 should reject.
-- INSERT INTO Ticket
-- (TicketID, TicketCode, TicketStatus, IssueDateTime, BookingID, TicketTypeID, SeatID)
-- VALUES (103, 'TKT-BAD-0103', 'Issued', NOW(), 81, 72, NULL);

-- Second check-in for ticket 102: UNIQUE TicketID should reject.
-- INSERT INTO CheckIn
-- (CheckInID, CheckInDateTime, CheckInStatus, Gate, StaffIdentifier, TicketID)
-- VALUES (112, NOW(), 'Accepted', 'Gate Demo', 'STAFF-DEMO', 102);

-- Excessive quantity: inventory validation should reject.
-- SET @bad_total = 0;
-- CALL sp_create_booking(83, 1, 62, 73, 1000, 0.00, @bad_total);

-- ================================================================
-- END OF COMPLETE PROJECT SQL FILE
-- ================================================================

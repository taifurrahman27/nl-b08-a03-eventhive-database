# EventHive — Event Booking System Database

**Assignment:** B8A3 — Assignment 3  
**Batch:** 8  
**Technology:** PostgreSQL

## 1. Project Overview

EventHive is an event booking system database designed to manage users, events, and ticket bookings. The database allows organizers to create events and users to book tickets for events.

The database contains three main tables: `users`, `events`, and `bookings`. These tables are connected through primary keys and foreign keys to maintain data consistency and relationships.

The project focuses on database design, entity relationships, constraints, and SQL queries using PostgreSQL.

## 2. Design Considerations

The following considerations were followed while designing the database:

- Each user has a unique email address.
- Users can have two roles: `attendee` and `organizer`. The default role is `attendee`.
- Both attendees and organizers can book events, but organizers cannot book their own events.
- Each event belongs to exactly one organizer.
- Different events can have the same title.
- Every event starts with all its seats available.
- Event capacity must be greater than zero.
- Available seats cannot be negative or exceed total seats.
- Ticket prices cannot be negative and are stored with two decimal places.
- A booking must contain at least one ticket.
- A booking can have two statuses: `confirmed` and `cancelled`.
- Confirmed bookings reduce available seats.
- Cancelling a booking restores the available seats without deleting the booking record.
- Cancelled bookings are excluded from ticket sales and revenue calculations.
- The booking total is stored at booking time, so later ticket price changes do not affect previous bookings.
- All tables contain automatically populated `created_at` and `updated_at` timestamps. The `updated_at` value is refreshed whenever a record changes.

## 3. Database Tables and Attributes

### 3.1 Users Table

The `users` table stores information about attendees and event organizers.

| Attribute  | Data Type    | Constraints                         |
| ---------- | ------------ | ----------------------------------- |
| id         | INTEGER      | Primary Key, Auto Increment         |
| name       | VARCHAR(100) | NOT NULL                            |
| email      | VARCHAR(150) | NOT NULL, UNIQUE                    |
| password   | VARCHAR(255) | NOT NULL                            |
| role       | VARCHAR(20)  | NOT NULL, DEFAULT 'attendee', CHECK |
| created_at | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()             |
| updated_at | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()             |

**Role constraints:** Only `attendee` and `organizer` are allowed.

### 3.2 Events Table

The `events` table stores event information, including capacity, ticket price, and organizer details.

| Attribute       | Data Type     | Constraints                               |
| --------------- | ------------- | ----------------------------------------- |
| id              | INTEGER       | Primary Key, Auto Increment               |
| title           | VARCHAR(200)  | NOT NULL                                  |
| description     | TEXT          | NOT NULL                                  |
| category        | VARCHAR(50)   | NOT NULL                                  |
| date            | TIMESTAMPTZ   | NOT NULL                                  |
| location        | VARCHAR(255)  | NOT NULL                                  |
| total_seats     | INTEGER       | NOT NULL, CHECK > 0                       |
| available_seats | INTEGER       | NOT NULL, CHECK between 0 and total_seats |
| price           | NUMERIC(10,2) | NOT NULL, CHECK >= 0                      |
| organizer_id    | INTEGER       | Foreign Key, NOT NULL                     |
| created_at      | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()                   |
| updated_at      | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()                   |

**Foreign Key:** `organizer_id` references `users(id)`.

### 3.3 Bookings Table

The `bookings` table stores ticket booking information for each event.

| Attribute      | Data Type     | Constraints                          |
| -------------- | ------------- | ------------------------------------ |
| id             | INTEGER       | Primary Key, Auto Increment          |
| event_id       | INTEGER       | Foreign Key, NOT NULL                |
| attendee_id    | INTEGER       | Foreign Key, NOT NULL                |
| tickets_booked | INTEGER       | NOT NULL, CHECK > 0                  |
| total_price    | NUMERIC(10,2) | NOT NULL, CHECK >= 0                 |
| status         | VARCHAR(20)   | NOT NULL, DEFAULT 'confirmed', CHECK |
| created_at     | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()              |
| updated_at     | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()              |

**Foreign Keys:**

- `event_id` references `events(id)`.
- `attendee_id` references `users(id)`.

**Status constraints:** Only `confirmed` and `cancelled` are allowed.

## 4. Table Relationships

The database contains three one-to-many (1:N) relationships.

### Relationship 1: Users and Events

- One user (organizer) can create multiple events.
- Each event belongs to exactly one organizer.
- `events.organizer_id` references `users.id`.
- Cardinality: Users (1) → Events (N).

### Relationship 2: Users and Bookings

- One user can make multiple bookings.
- Each booking belongs to exactly one user.
- `bookings.attendee_id` references `users.id`.
- Cardinality: Users (1) → Bookings (N).

### Relationship 3: Events and Bookings

- One event can have multiple bookings.
- Each booking belongs to exactly one event.
- `bookings.event_id` references `events.id`.
- Cardinality: Events (1) → Bookings (N).

### Many-to-Many Relationship

Users and events have a many-to-many (M:N) relationship through the `bookings` table.

A user can book multiple events, and an event can receive bookings from multiple users. The `bookings` table resolves this many-to-many relationship.

## 5. Entity Relationship Diagram (ERD)

The EventHive database ERD illustrates the three tables, their attributes, primary keys, foreign keys, constraints, and relationships.

**ERD Viewable Link:**

---//---

## 6. SQL Queries and Explanations

The following four PostgreSQL queries generate reports based on the EventHive database.

### Query 1: Booking History

**Explanation:**

This query retrieves the complete booking history by joining the `users`, `events`, and `bookings` tables using `INNER JOIN`.

It displays the booking ID, attendee name, event ID, event title, number of tickets booked, original booking total, and booking status.

Both confirmed and cancelled bookings are included. Results are ordered by booking ID in ascending order.

### Query 2: Events with No Booking History

**Explanation:**

This query identifies events that have never received any booking.

It uses the `NOT EXISTS` operator to check whether an event has any matching record in the `bookings` table.

An event with only cancelled bookings is not considered an event with no booking history because its booking records still exist.

The results are ordered by event ID in ascending order.

### Query 3: Available Tech Events

**Explanation:**

This query retrieves technology-related events that have available seats and start on or after February 1, 2027, at 09:00 AM Dhaka time.

It uses the `WHERE` clause with multiple conditions and the `AND` operator to filter the records.

The results display the event ID, title, available seats, and ticket price. Events are ordered by starting date and then event ID, both in ascending order.

### Query 4: Ticket Sales and Revenue

**Explanation:**

This query calculates ticket sales and revenue for events that have more than two confirmed bookings.

It uses `COUNT()` to calculate the number of confirmed bookings and `SUM()` to calculate total tickets sold and revenue.

The `WHERE` clause excludes cancelled bookings, while `GROUP BY` groups records by individual events. The `HAVING` clause filters events with more than two confirmed bookings.

Revenue is calculated using the original `total_price` stored in each booking.

The results are ordered by revenue in descending order. If two events have the same revenue, the event with the smaller ID appears first.

## 7. Viva Video

The viva video contains answers to all four assignment questions.

## **Video Link:**

---//---

---//---

---//--

The four questions cover:

1. Primary Keys
2. Foreign Keys
3. WHERE vs HAVING
4. INNER JOIN vs LEFT JOIN

## 8. Conclusion

The EventHive database design demonstrates the practical application of relational database concepts using PostgreSQL. Through three interconnected tables, the system maintains data consistency and supports event management and ticket booking operations.

The four SQL queries demonstrate the use of joins, subqueries, filtering, grouping, and aggregate functions to generate meaningful reports.

This assignment helped strengthen my understanding of database design, relationships, constraints, and SQL query writing.

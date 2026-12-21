# EventHive — Database Design & SQL Queries

**Batch:** 8  
**Assignment:** 3  
**Database:** PostgreSQL

## 1. Project Overview

EventHive is an event booking system database designed to manage users, events, and ticket bookings. It allows organizers to create events and users to book tickets. The database maintains booking history, tracks available seats, and supports ticket sales and revenue reporting.

The database consists of three relational tables: `users`, `events`, and `bookings`.

## 2. Design Considerations

- Each user has a unique email address.
- Users can have two roles: `attendee` and `organizer`. The default role is `attendee`.
- Both attendees and organizers can book tickets.
- An organizer cannot book their own events.
- Each event belongs to exactly one organizer.
- Different events can have the same title.
- Every event starts with all its seats available.
- Event capacity must be greater than zero.
- Available seats must remain between zero and total capacity.
- Ticket prices can be zero but cannot be negative.
- Monetary values use `NUMERIC(10,2)`.
- Every booking must reserve at least one ticket.
- A user can book the same event multiple times.
- A booking starts with `confirmed` status and can change to `cancelled`.
- Only `confirmed` and `cancelled` statuses are allowed.
- Confirmed bookings reduce available seats.
- Cancelling a booking restores the seats without deleting the booking record.
- Cancelled bookings are excluded from ticket sales and revenue.
- Booking totals are calculated using the ticket price at the time of booking. Later price changes do not affect previous bookings.
- All tables have `created_at` and `updated_at` timestamp fields with default values.

**Note:** Rules such as verifying an organizer's role, preventing an organizer from booking their own event, updating seat availability, and preserving the original booking price require appropriate application-level logic. They are not enforced by the foreign keys alone.

## 3. Database Tables and Attributes

### 3.1 Users Table

The `users` table stores information about attendees and event organizers.

| Attribute  | Data Type    | Constraints                         |
| ---------- | ------------ | ----------------------------------- |
| id         | INTEGER      | PK, Identity                        |
| name       | VARCHAR(100) | NOT NULL                            |
| email      | VARCHAR(150) | NOT NULL, UNIQUE                    |
| password   | VARCHAR(255) | NOT NULL, Hashed                    |
| role       | VARCHAR(20)  | NOT NULL, DEFAULT 'attendee', CHECK |
| created_at | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()             |
| updated_at | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()             |

**Role validation:** The role must be either `attendee` or `organizer`.

### 3.2 Events Table

The `events` table stores event details, ticket prices, seat availability, and organizer information.

| Attribute       | Data Type     | Constraints                               |
| --------------- | ------------- | ----------------------------------------- |
| id              | INTEGER       | PK, Identity                              |
| title           | VARCHAR(200)  | NOT NULL                                  |
| description     | TEXT          | NOT NULL                                  |
| category        | VARCHAR(50)   | NOT NULL                                  |
| date            | TIMESTAMPTZ   | NOT NULL                                  |
| location        | VARCHAR(200)  | NOT NULL                                  |
| total_seats     | INTEGER       | NOT NULL, CHECK > 0                       |
| available_seats | INTEGER       | NOT NULL, CHECK between 0 and total_seats |
| price           | NUMERIC(10,2) | NOT NULL, CHECK >= 0                      |
| organizer_id    | INTEGER       | FK, NOT NULL                              |
| created_at      | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()                   |
| updated_at      | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()                   |

**Foreign Key:** `organizer_id` references `users(id)`.

**Business rules:**

- Available seats initially equal total seats.
- Each event must have one organizer.
- The organizer must have the `organizer` role. This role requirement needs application-level validation.

### 3.3 Bookings Table

The `bookings` table stores ticket booking records and payment totals.

| Attribute      | Data Type     | Constraints                          |
| -------------- | ------------- | ------------------------------------ |
| id             | INTEGER       | PK, Identity                         |
| event_id       | INTEGER       | FK, NOT NULL                         |
| attendee_id    | INTEGER       | FK, NOT NULL                         |
| tickets_booked | INTEGER       | NOT NULL, CHECK > 0                  |
| total_price    | NUMERIC(10,2) | NOT NULL, CHECK >= 0                 |
| status         | VARCHAR(20)   | NOT NULL, DEFAULT 'confirmed', CHECK |
| created_at     | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()              |
| updated_at     | TIMESTAMPTZ   | NOT NULL, DEFAULT NOW()              |

**Foreign Keys:**

- `event_id` references `events(id)`.
- `attendee_id` references `users(id)`.

**Status validation:** Only `confirmed` and `cancelled` are allowed.

**Business rules:**

- Both attendees and organizers can make bookings.
- An organizer cannot book their own event.
- Confirmed bookings reduce available seats.
- Cancelled bookings restore available seats.
- The original booking total is preserved even if the event price changes.

These booking rules require application-level logic.

## 4. Table Relationships

The EventHive database has three one-to-many (1:N) relationships.

### 4.1 Users and Events

- One organizer can organize zero or more events.
- Each event belongs to exactly one organizer.
- Foreign Key: `events.organizer_id` references `users.id`.
- Relationship: Users (1) → Events (N).

### 4.2 Users and Bookings

- One user can make zero or more bookings.
- Each booking belongs to exactly one user.
- Foreign Key: `bookings.attendee_id` references `users.id`.
- Relationship: Users (1) → Bookings (N).

### 4.3 Events and Bookings

- One event can receive zero or more bookings.
- Each booking belongs to exactly one event.
- Foreign Key: `bookings.event_id` references `events.id`.
- Relationship: Events (1) → Bookings (N).

### Many-to-Many Relationship

Users and events have a many-to-many (M:N) relationship through the `bookings` table.

A user can attend multiple events, and an event can have multiple attendees. The `bookings` table connects users and events through the two relationships described above.

The organizer relationship is separate from the attendance relationship.

## 5. Entity Relationship Diagram (ERD)

The following ERD illustrates the three database tables, their attributes, primary keys, foreign keys, constraints, and relationships.

## **DrawSQL Viewable Link:**

---

https://drawsql.app/teams/taifur-rahman/diagrams/eventhive-db

---

## 6. SQL Queries and Explanations

The following four PostgreSQL queries generate reports for the EventHive database.

### Query 1: Booking History

**Required columns:** `booking_id`, `attendee_name`, `event_id`, `event_title`, `tickets_booked`, `total_price`, `status`.

**Explanation:**

This query retrieves every booking record, including confirmed and cancelled bookings.

It uses `INNER JOIN` to connect the `bookings`, `users`, and `events` tables. The attendee's name is retrieved from the `users` table, while event information comes from the `events` table.

The query displays the booking ID, attendee name, event ID, event title, number of tickets, original booking total, and booking status.

The results are ordered by booking ID in ascending order.

### Query 2: Events with No Booking History

**Required columns:** `event_id`, `title`, `category`.

**Explanation:**

This query identifies events that have never received any booking.

It uses the `NOT EXISTS` operator to check whether a matching booking record exists for each event.

An event with only cancelled bookings is not considered an event with no booking history because its booking records still exist.

The results are ordered by event ID in ascending order.

### Query 3: Available Tech Events

**Required columns:** `event_id`, `title`, `available_seats`, `price`.

**Explanation:**

This query retrieves technology-related events that have at least one available seat and start on or after February 1, 2027, at 09:00 AM Dhaka time.

It uses the `WHERE` clause with multiple conditions connected by the `AND` operator.

The fixed timestamp ensures that the same cutoff is used regardless of when the query is executed.

The results are sorted by event date and then event ID, both in ascending order.

### Query 4: Ticket Sales and Revenue

**Required columns:** `event_id`, `title`, `confirmed_bookings`, `tickets_sold`, `revenue`.

**Explanation:**

This query generates a ticket sales and revenue report for events with more than two confirmed bookings.

It uses the `WHERE` clause to exclude cancelled bookings before aggregation.

The `COUNT()` function calculates the number of confirmed bookings, while the `SUM()` function calculates total tickets sold and total revenue.

The `GROUP BY` clause groups the results by event ID and title. Grouping by event ID ensures that different events with the same title remain separate.

The `HAVING` clause filters events that have more than two confirmed bookings.

Revenue is calculated using the original `total_price` stored in confirmed bookings.

Finally, the results are ordered by revenue in descending order, followed by event ID in ascending order.

## 7. Viva Video

The viva video contains answers to all four assignment questions.

**Video Link:**

https://drive.google.com/drive/folders/1ndWBjo6dEPTmv4kGCrs2x7-o49KiNP87?usp=sharing

The four questions cover:

1. Primary Keys — Properties and identification of records.
2. Foreign Keys — Referential integrity and table relationships.
3. Filtering — Differences between WHERE and HAVING.
4. Joins — Differences between INNER JOIN and LEFT JOIN.

Each answer is recorded with the camera on and kept within the required 2–4 minute duration.

## 8. Conclusion

The EventHive database demonstrates the practical application of relational database design and PostgreSQL.

The three interconnected tables maintain relationships between users, events, and bookings. The database design also addresses important business rules, including seat availability, booking cancellation, and historical ticket prices.

The four SQL reports demonstrate the use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT, and SUM.

Through this assignment, I strengthened my understanding of database relationships, constraints, and SQL reporting.

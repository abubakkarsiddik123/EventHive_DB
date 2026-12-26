# EventHive – Database Design & SQL Queries

**Assignment:** Programming Hero – Level 2, Assignment 03  
**Database:** PostgreSQL

## 1. Project Overview

EventHive is an event and ticket booking database system designed to manage users, events, and bookings.

The database supports two types of users: `attendee` and `organizer`. Organizers can create and manage events, while users can book tickets for events organized by someone else.

The database also maintains booking history, tracks available seats, and helps generate reports about event bookings, ticket sales, and revenue.

**GitHub Repository:** https://github.com/abubakkarsiddik123/EventHive_DB

## 2. Design Considerations

The database is designed using three relational tables: `users`, `events`, and `bookings`.

The main design considerations are:

- Each user has a unique email address.
- A user can have either the `attendee` or `organizer` role. The default role is `attendee`.
- Each event belongs to exactly one organizer.
- An event must have a positive total seat capacity.
- Available seats must remain between zero and the total seat capacity.
- Ticket prices cannot be negative and may be zero.
- A booking must reserve at least one ticket.
- A booking can have either `confirmed` or `cancelled` status. The default status is `confirmed`.
- A user can book the same event more than once.
- Organizers cannot book their own events.
- Confirmed bookings reduce available seats. Cancelling a booking restores the seats.
- Cancelled bookings remain in booking history but are excluded from ticket sales and revenue calculations.
- The booking total preserves the ticket price at the time of booking, even if the event price changes later.
- All three tables contain automatically populated `created_at` and `updated_at` timestamps.

## 3. Database Tables and Attributes

### 3.1 Users Table

The `users` table stores account information for attendees and organizers.

| Attribute | Description |
|---|---|
| `id` | Primary key; uniquely identifies each user |
| `name` | User's full name |
| `email` | Unique email address |
| `password` | Hashed password |
| `role` | User role: attendee or organizer |
| `created_at` | Record creation timestamp |
| `updated_at` | Last update timestamp |

**Constraints:**
- `id` is the primary key.
- `email` must be unique.
- Required fields cannot contain NULL values.
- `role` defaults to `attendee` and accepts only `attendee` or `organizer`.

### 3.2 Events Table

The `events` table stores event information, seat capacity, ticket prices, and organizer references.

| Attribute | Description |
|---|---|
| `id` | Primary key; uniquely identifies each event |
| `title` | Event title |
| `description` | Event description |
| `category` | Event category |
| `date` | Event date and time |
| `location` | Event location |
| `total_seats` | Total seat capacity |
| `available_seats` | Currently available seats |
| `price` | Price per ticket |
| `organizer_id` | Foreign key referencing `users.id` |
| `created_at` | Record creation timestamp |
| `updated_at` | Last update timestamp |

**Constraints:**
- `id` is the primary key.
- `organizer_id` is a foreign key referencing `users.id`.
- `total_seats` must be greater than zero.
- `available_seats` must be between zero and `total_seats`.
- `available_seats` initially equals `total_seats`.
- `price` must be greater than or equal to zero and supports two decimal places.
- Required fields cannot contain NULL values.

### 3.3 Bookings Table

The `bookings` table stores ticket reservations made by users for events.

| Attribute | Description |
|---|---|
| `id` | Primary key; uniquely identifies each booking |
| `event_id` | Foreign key referencing `events.id` |
| `attendee_id` | Foreign key referencing `users.id` |
| `tickets_booked` | Number of tickets booked |
| `total_price` | Total booking amount at the time of booking |
| `status` | Booking status: confirmed or cancelled |
| `created_at` | Record creation timestamp |
| `updated_at` | Last update timestamp |

**Constraints:**
- `id` is the primary key.
- `event_id` is a foreign key referencing `events.id`.
- `attendee_id` is a foreign key referencing `users.id`.
- `tickets_booked` must be at least one.
- `total_price` must be greater than or equal to zero.
- `status` defaults to `confirmed` and accepts only `confirmed` or `cancelled`.
- Required fields cannot contain NULL values.

## 4. Table Relationships

The database contains three main relationships:

### 4.1 Users and Events (One-to-Many)

One organizer can create multiple events, but each event belongs to exactly one organizer.

**Foreign Key:** `events.organizer_id` references `users.id`.

### 4.2 Users and Bookings (One-to-Many)

One user can make multiple bookings, but each booking belongs to exactly one user.

**Foreign Key:** `bookings.attendee_id` references `users.id`.

### 4.3 Events and Bookings (One-to-Many)

One event can receive multiple bookings, but each booking belongs to exactly one event.

**Foreign Key:** `bookings.event_id` references `events.id`.

### 4.4 Many-to-Many Relationship

Users and events have a conceptual many-to-many relationship through the `bookings` table.

A user can book multiple events, and an event can receive bookings from multiple users. The `bookings` table acts as the junction table connecting them.

## 5. Entity Relationship Diagram (ERD)

The ERD illustrates the three database tables, their attributes, primary keys, foreign keys, constraints, and relationships.

**ERD Link:** https://drawsql.app/draw?t=908bba18-9c20-46d9-8f83-6cc61b6c44ce&view=1

## 6. SQL Queries and Explanations

The following four PostgreSQL queries are included in `queries.sql`.

### Query 1: INNER JOIN – Booking History

**Requirement:**

Show every booking with the attendee's name and event title, ordered by booking ID from lowest to highest.

**Explanation:**

The `bookings` table is joined with the `users` table through `attendee_id` and with the `events` table through `event_id`, using `INNER JOIN`.

The query retrieves the booking ID, attendee name, event ID, event title, number of tickets booked, original booking total, and booking status.

Both confirmed and cancelled bookings are included because the query does not filter by booking status. The results are sorted by booking ID in ascending order.

### Query 2: NOT EXISTS – Events with No Booking History

**Requirement:**

Find events that have never received a booking.

**Explanation:**

The inner query checks whether any booking exists for each event.

`NOT EXISTS` returns an event only when no matching booking record is found.

An event with cancelled bookings is not included because cancelled bookings still remain in the booking history.

The results are ordered by event ID in ascending order.

### Query 3: WHERE – Available Tech Events

**Requirement:**

Find events in the `tech` category that have at least one available seat and start on or after February 1, 2027, at 09:00 in Dhaka.

**Explanation:**

The query uses three conditions combined with `AND`:

- The event category must be `tech`.
- The number of available seats must be at least one.
- The event date must be on or after `2027-02-01 09:00:00+06`.

All three conditions must be satisfied for an event to appear in the result.

The results are sorted by event date in ascending order, followed by event ID in ascending order.

### Query 4: GROUP BY and HAVING – Ticket Sales and Revenue

**Requirement:**

Find events with more than two confirmed bookings and show the number of confirmed bookings, total tickets sold, and revenue from confirmed bookings.

**Explanation:**

The `bookings` table is joined with the `events` table to retrieve event information.

The `WHERE` clause filters out cancelled bookings before grouping, keeping only confirmed bookings.

`GROUP BY` groups the records by event ID and event title. Grouping by event ID ensures that different events with the same title remain separate.

The aggregate functions are used as follows:

- `COUNT(*)` calculates the number of confirmed bookings.
- `SUM(b.tickets_booked)` calculates the total number of tickets sold.
- `SUM(b.total_price)` calculates the revenue from confirmed bookings.

The `HAVING` clause keeps only events with more than two confirmed bookings.

Finally, the results are sorted by revenue in descending order. If two events have the same revenue, the smaller event ID appears first.

## 7. Viva Video

The viva video contains answers to all four assignment questions.

Each answer is recorded with the camera on, face visible, and without screen sharing. Each answer follows the required duration of 2–4 minutes.

**Viva Video Link:** https://drive.google.com/drive/folders/1kI-qxVrMO1IQefKMwIe8ggIvxWMApruI

## 8. Conclusion

This project demonstrates relational database design and PostgreSQL query writing through the EventHive event booking system.

It covers primary keys, foreign keys, constraints, one-to-many and many-to-many relationships, `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, and aggregate functions.

Through this assignment, the database structure and SQL reports demonstrate how event booking information, booking history, available seats, ticket sales, and revenue can be organized and queried efficiently. 
 

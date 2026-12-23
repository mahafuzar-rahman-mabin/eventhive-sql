# EventHive: Event Booking Database System

A PostgreSQL database for managing events, ticket bookings, seat availability and revenue.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [Database Tables](#database-tables)
- [Table Relationships](#table-relationships)
- [Business Rules](#business-rules)
- [SQL Queries](#sql-queries)
- [Viva Video](#viva-video)
- [Conclusion](#conclusion)

---

## Project Overview

**EventHive** is a PostgreSQL database project for managing events and ticket bookings. It stores **users**, **events** and **bookings**.

| Role          | What they can do                                   |
| ------------- | -------------------------------------------------- |
| **Organizer** | Create events, and book events organized by others |
| **Attendee**  | Book tickets for available events                  |

The database also manages available seats, booking cancellations and ticket revenue. SQL queries show booking history, events without bookings, upcoming tech events and event sales reports.

---

## Key Features

- ✅ Three-table relational design with primary and foreign keys
- ✅ Unique email and role validation
- ✅ Organizer-only event creation
- ✅ Automatic initialization of available seats
- ✅ Booking validation and seat management using triggers
- ✅ Ticket price snapshot at booking time
- ✅ Booking cancellation with seat restoration
- ✅ Automatic `created_at` and `updated_at` timestamps
- ✅ Queries checked against sample data (**5 users, 7 events, 15 bookings**)

---

## Entity Relationship Diagram

| Diagram                | Link                                                                                                                                                                                                                                                                                      |
| ---------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| EventHive Database ERD | 🔗 [View the EventHive ERD](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Untitled%20Diagram.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1FlsA7E-iFhJkOgIGOg947lRNaBw6omwz%26export%3Ddownload) |

---

## Database Tables

### 👤 `users`

Stores the people who use the EventHive system.

| Column                     | Rules                                           |
| -------------------------- | ----------------------------------------------- |
| `id`                       | Primary key, auto-generated                     |
| `name`                     | Required                                        |
| `email`                    | Required, unique                                |
| `password`                 | Required, hashed value                          |
| `role`                     | `attendee` or `organizer` (default: `attendee`) |
| `created_at`, `updated_at` | Filled automatically                            |

### 📅 `events`

Stores events created by organizers.

| Column                     | Rules                         |
| -------------------------- | ----------------------------- |
| `id`                       | Primary key, auto-generated   |
| `title`                    | Required                      |
| `description`              | Event details                 |
| `category`                 | Event category                |
| `date`                     | Event date and time           |
| `location`                 | Event venue                   |
| `total_seats`              | Greater than 0                |
| `available_seats`          | Between 0 and `total_seats`   |
| `price`                    | 0 or more, two decimal places |
| `organizer_id`             | Foreign key → `users`         |
| `created_at`, `updated_at` | Filled automatically          |

### 🎫 `bookings`

Stores every ticket booking and connects users with events.

| Column                     | Rules                                             |
| -------------------------- | ------------------------------------------------- |
| `id`                       | Primary key, auto-generated                       |
| `event_id`                 | Foreign key → `events`                            |
| `attendee_id`              | Foreign key → `users`                             |
| `tickets_booked`           | At least 1                                        |
| `total_price`              | 0 or more, two decimal places                     |
| `status`                   | `confirmed` or `cancelled` (default: `confirmed`) |
| `created_at`, `updated_at` | Filled automatically                              |

---

## Table Relationships

| Relationship      | Type  | Meaning                                                                               |
| ----------------- | :---: | ------------------------------------------------------------------------------------- |
| Users → Events    | 1 : N | One organizer can create many events. Each event has one organizer.                   |
| Users → Bookings  | 1 : N | One user can make many bookings. Each booking belongs to one user.                    |
| Events → Bookings | 1 : N | One event can have many bookings. Each booking belongs to one event.                  |
| Users ↔ Events    | M : N | Users can book many events, and events can have many users. `bookings` connects them. |

---

## Business Rules

### Users and Events

- Only organizers can create events.
- An organizer **cannot** book their own event.
- One user can book the same event multiple times.

### Seats

- Available seats start equal to the total seats.
- The available count can never be negative or exceed the total.
- A confirmed booking reduces the available seats.

### Bookings and Pricing

- A booking requires at least one ticket and is `confirmed` by default.
- The total price is calculated from the event's current ticket price.
- Later price changes do not affect existing bookings.
- Cancelling a confirmed booking restores its seats, and the record is kept.
- Cancelled bookings are excluded from ticket sales and revenue.

### Conventions

- Passwords are stored as hashed values.
- Triggers update `updated_at` whenever a row changes.
- SQL keywords are uppercase, and table aliases keep queries readable.

---

## SQL Queries

All four queries are in [`queries.sql`](queries.sql), in order, each labelled with a comment.

|  #  | Concept               | Purpose                                         |
| :-: | --------------------- | ----------------------------------------------- |
|  1  | `INNER JOIN`          | Booking history with attendee and event details |
|  2  | `NOT EXISTS`          | Events that have never been booked              |
|  3  | `WHERE`               | Upcoming tech events with available seats       |
|  4  | `GROUP BY` + `HAVING` | Sales report for popular events                 |

### Query 1: INNER JOIN

> Show every booking with the attendee's name and event information, including cancelled bookings, sorted by booking ID (ascending).

The `bookings` table is joined with `users` on `attendee_id` and with `events` on `event_id`. Both confirmed and cancelled bookings are displayed.

### Query 2: NOT EXISTS

> Find events that have never been booked.

`NOT EXISTS` checks whether an event has any matching booking record. An event with only cancelled bookings is **not** included, because it still has booking history. Results are sorted by event ID (ascending).

### Query 3: WHERE

> List tech events that still have available seats and start on or after `2027-02-01 09:00:00+06`.

Three conditions are combined with `AND`:

1. The category is `tech`.
2. Available seats are greater than zero.
3. The event date is on or after the cutoff time (inclusive).

Results are sorted by event date, then event ID (ascending).

### Query 4: GROUP BY and HAVING

> Find events with more than two confirmed bookings, showing the booking count, tickets sold and revenue.

1. `WHERE` removes cancelled bookings before grouping.
2. `GROUP BY` creates one group per event using its ID and title.
3. `COUNT` gives the number of bookings, and `SUM` gives tickets sold and revenue.
4. `HAVING` keeps only events with more than two confirmed bookings.

Results are sorted by revenue (descending), then event ID (ascending).

---

## Viva Video

🎥 **[Watch the Viva Video](https://drive.google.com/drive/folders/1V__72E_G3UF1PJKUwfxAa6D_TEXrefb6?usp=sharing)** _(Google Drive or YouTube, public or unlisted)_

---

## Conclusion

EventHive shows how users, events and bookings can be connected through relational database design. Constraints, functions and triggers manage event creation, bookings, seats and cancellations, while four SQL queries report booking history, unbooked events, upcoming tech events and confirmed sales.

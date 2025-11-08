# 🧮 Database Normalization – Airbnb Clone Project

## 🎯 Objective

Apply normalization principles to ensure the database schema is in **Third Normal Form (3NF)** by eliminating redundancies and ensuring data integrity across all tables.

---

## 🧱 Entities and Attributes

### **User**

| Attribute       | Description                          |
| --------------- | ------------------------------------ |
| `user_id`       | Primary Key, UUID, Indexed           |
| `first_name`    | VARCHAR, NOT NULL                    |
| `last_name`     | VARCHAR, NOT NULL                    |
| `email`         | VARCHAR, UNIQUE, NOT NULL            |
| `password_hash` | VARCHAR, NOT NULL                    |
| `phone_number`  | VARCHAR, NULL                        |
| `role`          | ENUM (guest, host, admin), NOT NULL  |
| `created_at`    | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP |

---

### **Property**

| Attribute         | Description                            |
| ----------------- | -------------------------------------- |
| `property_id`     | Primary Key, UUID, Indexed             |
| `host_id`         | Foreign Key → `User(user_id)`          |
| `name`            | VARCHAR, NOT NULL                      |
| `description`     | TEXT, NOT NULL                         |
| `location`        | VARCHAR, NOT NULL                      |
| `price_per_night` | DECIMAL, NOT NULL                      |
| `created_at`      | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP   |
| `updated_at`      | TIMESTAMP, ON UPDATE CURRENT_TIMESTAMP |

---

### **Booking**

| Attribute     | Description                                   |
| ------------- | --------------------------------------------- |
| `booking_id`  | Primary Key, UUID, Indexed                    |
| `property_id` | Foreign Key → `Property(property_id)`         |
| `user_id`     | Foreign Key → `User(user_id)`                 |
| `start_date`  | DATE, NOT NULL                                |
| `end_date`    | DATE, NOT NULL                                |
| `total_price` | DECIMAL, NOT NULL                             |
| `status`      | ENUM (pending, confirmed, canceled), NOT NULL |
| `created_at`  | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP          |

---

### **Payment**

| Attribute        | Description                                  |
| ---------------- | -------------------------------------------- |
| `payment_id`     | Primary Key, UUID, Indexed                   |
| `booking_id`     | Foreign Key → `Booking(booking_id)`          |
| `amount`         | DECIMAL, NOT NULL                            |
| `payment_date`   | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP         |
| `payment_method` | ENUM (credit_card, paypal, stripe), NOT NULL |

---

### **Review**

| Attribute     | Description                           |
| ------------- | ------------------------------------- |
| `review_id`   | Primary Key, UUID, Indexed            |
| `property_id` | Foreign Key → `Property(property_id)` |
| `user_id`     | Foreign Key → `User(user_id)`         |
| `rating`      | INTEGER (1–5), CHECK CONSTRAINT       |
| `comment`     | TEXT, NOT NULL                        |
| `created_at`  | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP  |

---

### **Message**

| Attribute      | Description                          |
| -------------- | ------------------------------------ |
| `message_id`   | Primary Key, UUID, Indexed           |
| `sender_id`    | Foreign Key → `User(user_id)`        |
| `recipient_id` | Foreign Key → `User(user_id)`        |
| `message_body` | TEXT, NOT NULL                       |
| `sent_at`      | TIMESTAMP, DEFAULT CURRENT_TIMESTAMP |

---

## 🧩 Normalization Process

### **1️⃣ First Normal Form (1NF)**

**Goal:** Eliminate repeating groups and ensure atomicity of values.
✅ Each table has a **primary key**.
✅ All columns hold **atomic values** (no multiple values in a single field).
✅ No repeating columns (e.g., `phone_1`, `phone_2`, etc.).

**Example:**

* `User(email)` is unique and atomic.
* `Property(location)` stores one location per property.

---

### **2️⃣ Second Normal Form (2NF)**

**Goal:** Remove partial dependencies (no non-key attribute depends on part of a composite key).
✅ Every non-key attribute depends entirely on the primary key.
✅ No composite primary keys exist in this schema (only single-column UUIDs).

**Example:**

* In `Booking`, attributes like `start_date`, `end_date`, and `status` all depend on `booking_id` — not partially on any other attribute.

---

### **3️⃣ Third Normal Form (3NF)**

**Goal:** Eliminate transitive dependencies (no non-key attribute depends on another non-key attribute).
✅ All non-key attributes depend directly on the primary key only.
✅ Relationships between entities are handled via **foreign keys**, not embedded data.

**Examples:**

* `Property.host_id` references `User(user_id)` instead of duplicating host details (avoids redundancy).
* `Booking.user_id` and `Booking.property_id` link to their respective tables instead of repeating user or property info.
* `Payment.booking_id` ensures each payment is tied to a valid booking without duplicating booking details.
* `Review.user_id` and `Review.property_id` enforce relationships rather than storing names or emails redundantly.

✅ **No transitive dependencies remain.**
✅ The schema is fully normalized up to **3NF**.

---

## 🧠 Key Benefits of 3NF Design

* **Reduces redundancy:** User and property data appear only once.
* **Improves data integrity:** Changes in one place propagate correctly.
* **Simplifies maintenance:** Each table has a clear, single purpose.
* **Ensures scalability:** Relationships are explicit and easily extendable.

---

## 🧷 Constraints & Indexing Summary

* **Primary Keys:** Automatically indexed for fast lookups.
* **Unique Constraints:** Applied to `User.email` to prevent duplicates.
* **Foreign Keys:** Maintain referential integrity between related tables.
* **Additional Indexes:**

  * `User.email`
  * `Property.property_id`
  * `Booking.booking_id`, `Booking.property_id`
  * `Payment.booking_id`

---

✅ **Conclusion:**
After applying normalization steps, the **Airbnb Clone Database Schema** meets the requirements for **Third Normal Form (3NF)** — ensuring data is consistent, non-redundant, and logically structured for scalability.



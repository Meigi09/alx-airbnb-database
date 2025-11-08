# 🏠 Airbnb Clone Database Schema

## 📘 Overview
This script defines the **Airbnb Clone Project** database schema in **PostgreSQL**.  
It ensures data consistency, normalization up to **Third Normal Form (3NF)**, and optimal performance using proper constraints and indexing.

---

## 🧱 Tables Defined

| Table | Description |
|--------|--------------|
| **users** | Stores user information including roles (guest, host, admin). |
| **properties** | Lists properties hosted by users. |
| **bookings** | Manages reservation details between users and properties. |
| **payments** | Records payment transactions for bookings. |
| **reviews** | Stores feedback and ratings for properties. |
| **messages** | Enables communication between users. |

---

## ⚙️ Constraints & Relationships
- **Primary Keys:** All tables use UUIDs.
- **Foreign Keys:** Maintain referential integrity between users, properties, bookings, payments, and reviews.
- **Check Constraints:** Enforce valid statuses, roles, and rating ranges.
- **Unique Constraints:** `users.email` ensures no duplicate accounts.
- **Indexes:** Improve query performance for frequently accessed columns.

---

## 🧩 Relationships Summary
- A **user (host)** can own many **properties**.
- A **user (guest)** can make many **bookings**.
- A **booking** belongs to one **property** and one **user**.
- A **payment** belongs to one **booking**.
- A **review** links one **user** and one **property**.
- A **message** links two users (sender → recipient).

---

## 🚀 Usage

### **1. Run the Script**
To create the schema in PostgreSQL:
```bash
psql -U <username> -d <database_name> -f schema.sql

# 🏠 Airbnb Clone Sample Data

## 📘 Overview
This script provides **realistic sample data** for the Airbnb Clone Project database.  
It populates all main tables: `users`, `properties`, `bookings`, `payments`, `reviews`, and `messages`.

---

## 🧱 Tables Populated

| Table | Sample Data |
|--------|-------------|
| **users** | Hosts, guests, and admin users with emails, roles, and contact info. |
| **properties** | Different types of properties hosted by users. |
| **bookings** | Reservations linking guests to properties with dates, total prices, and statuses. |
| **payments** | Payment records linked to bookings using different payment methods. |
| **reviews** | Feedback from guests on properties with ratings and comments. |
| **messages** | User-to-user messages to simulate communication between guests and hosts. |

---

## 🚀 Usage

### **1. Run the Seed Script**
```bash
psql -U <username> -d <database_name> -f seed.sql

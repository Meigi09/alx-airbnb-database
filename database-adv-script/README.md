# Advanced SQL Queries for Airbnb Clone Database

This repository contains complex SQL JOIN queries designed for an Airbnb clone database system. These queries demonstrate various types of JOIN operations and their practical applications in a property booking system.

## Query Types

### 1. Booking Details with User Information
- Uses INNER JOIN to combine booking and user data
- Retrieves complete booking information with associated user details
- Sorted by booking creation date in descending order
- Includes: booking ID, dates, price, status, and user contact information

### 2. Property Reviews Listing
- Implements LEFT JOIN to show all properties and their reviews
- Shows all properties, even those without reviews
- Includes: property details, ratings, and review comments
- Ordered by property creation date

### 3. User Booking Overview
- Utilizes FULL OUTER JOIN to display all users and their bookings
- Shows complete user-booking relationships
- Captures all users (even without bookings) and all bookings
- Sorted by user creation date

### 4. Multi-table Complex Query
- Combines multiple tables (bookings, users, properties, payments)
- Provides comprehensive booking information
- Includes:
    - Guest details
    - Property information
    - Booking dates and prices
    - Payment information

## Usage

These queries can be executed in any SQL environment that supports standard JOIN operations. Make sure you have the following tables in your database:
- users
- bookings
- properties
- reviews
- payments

## Schema Requirements

The queries assume the following key fields exist:
- `user_id` in users table
- `booking_id` in bookings table
- `property_id` in properties table
- `payment_id` in payments table

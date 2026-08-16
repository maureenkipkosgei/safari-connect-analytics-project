# Safari Connect Analytics Project

Data Cleaning, PostgreSQL Analysis, and Power BI Dashboard Development for a Kenyan Bus and Matatu Booking Platform

## Quick Access
**Power BI Live Dashboard** - https://app.powerbi.com/links/x7e9L05zMN?ctid=c95984e8-6a70-4512-a440-1c79bca9cc37&pbi_source=linkShare


## Project Overview 

Safari Connect is a Nairobi-based bus and matatu booking company that stores booking information from passengers, routes, drivers and payments.

The company faced challenges understanding:
 
- Most profitable routes
- Driver performance
- Revenue trends
- Passenger demographics
- Cancellation impacts
- Operational peak periods
 
This project involved loading data into PostgreSQL, cleaning messy booking data,  performing business analysis using SQL, and building an executive Power BI dashboard.

## Business Objectives

The analysis was answer six key business questions:

1. Which routes generate the highest revenue and are most popular?
2. Which drivers perform best?
3. How does revenue trend over time?
4. Where do passengers come from and what seat class do they prefer?
5. What is the impact of cancellations?
6. What operational patterns exist by day and time?

## Dataset

Source: safari_connect_dirty.csv

Records: ~290 booking transactions

Attributes include:

- Booking id
- Passenger details
- Routes
- Vehicles
- Drivers
- Travel dates
- Seat details
- Fare information
- Payment methods
- Booking status
- Customer rating

## Data Cleaning

The data contained multiple quality issues including:

- Inconsistent capitalization 
- Leading and trailing spaces
- Invalid phone formats
- Multiple date formats
- Missing values
- Duplicate records
- Negative seat bookings
- Invalid trip ratings
- Inconsistent payment methods
- Inconsistent booking statues

### Issues Resolved 

- Standardized passenger names
- Removed leading/trailing spaces
- Fixed phone numbers with dashes and +254 prefixes
- Standardized date formats
- Normalized city names
- Standardized gender values
- Standardized payment methods
- Standardized booking statuses
- Converted fare fields to numeric values
- Normalized seat classes
- Corrected driver names
- Removed invalid ratings
- Removed negative seat bookings
- Removed duplicate booking IDs

### SQL Techniques Used

- INITCAP(), TRIM()
- Alter to change data type
- Delete to remove a column
- Comparison Operators
- Regular expression (Regexp_replace)
- CASE statements
- Common Table Expressions (CTEs)
- Window Functions 
     - RANK()
     - LAG()
     - NTILE()
- Aggregate functions
- Indexing
- Views

## Database Architecture

PostgreSQL was used for cleaning and analysis

Objects created:

- raw table
- staging table for cleaning
- Analytical views
- Performances Indexes
- Views to export clean dataset to Power BI

## Business Analysis

The following SQL analysis were developed:

### Route Performance
- Revenue by route
- Bookings by route
- Revenue per seat
- Vehicle type performance

### Driver Performance 
- Average driver rating
- Revenue contribution
- Passenger satisfaction

### Revenue Trends
- Monthly trend
- Month-over-month growth
- Best and worst months

### Passenger Insights
- Passenger city distribution
- Gender analysis
- Seat class preferences
- Satisfaction breakdown

### Cancellation Analysis
- Cancellation rate
- Revenue loss

### Operational Insights
- Peak booking times
- Busiest travel days

## PowerBI Dashboard

The final deliverable was an interactive Power BI dashboard designed for executive decision-making.

### Dashboard Features

- Route profitability analysis
- Driver performance metrics
- Passenger demographic insights
- Revenue trend analysis
- Cancellation analysis
- Vehicle utilization analysis

### Key Metrics

- Total Revenue: KES 227.81K
- Total Bookings: 253
- Total Seats Booked: 452
- Active Drivers: 8

### Filters

Users can interactively filter results by:

- Route Code
- Seat Class
- Payment Method
- Passenger Gender

## Dashboard Preview
![Dashboard Preview](<dashboard overview.png>)

## Dashboard Demo
<video controls src="dashboard_demo.mp4" title="Dashboard Demo"></video>

## Live Dashboard

Power BI Dashboard: https://app.powerbi.com/links/x7e9L05zMN?ctid=c95984e8-6a70-4512-a440-1c79bca9cc37&pbi_source=linkShare

## Key Findings

### Route Analysis
- RT001 (Nairobi–Mombasa) generated the highest revenue(KES 51,600).
- RT005 (Nairobi–Thika) was the most popular route(30 bookings).
- Most efficient seat sold is RT001 (nairobi - Mombasa) with (KES 1,259).
- Matatu generated the highest revenue (KES 87,925).

### Driver Performance 
- Isaac Korir generated the highest revenue (KES 33,045) across 33 trips.
- Moses Kipchoge is the top rated driver at 4.8/5.0
- Driver ratings did not strongly correlate with passenger satisfaction.

### Revenue Trends
- October 2024 was the highest revenue month(KES 23,680).
- January 2025 was the lowest revenue month(KES 1,685).

### Passenger Insights
- Nairobi contributed the largest share of passenger bookings(113) and revenue(KES 112,000).
- Female passengers generated the highest revenue (KES 120,885).
- Economy class was best preferred

### Cancellations
- Total revenue lost due to cancellations and no-shows was KES 32,150.
- RT006 (Mombasa-Malindi) had the highest cancellation rate 18.5%.

### Operations 
- 09:00 was the busiest departure time.
- Monday generated the highest revenue.

## Recommendations
- Deploy more vehicles during peak 06:00 - 09:00 peak demand window.
- Focus on high value routes by increasing capacity and premium offerings.
- Improve customer satisfaction by enhancing punctuality, vehicle comfort, and trip experience.
- No refund for cancellations/ no shows on the travel day.
- 50% refund for cancellations made two or more days before departure.
- Send automated travel reminders via SMS to reduce no-shows.
- Recognize and reward top-performing drivers.
- Offer customer service training on the drivers.
- Investigate factors that contributed to October's strong performace and replicate successful strategies.
- Develop seasonal marketing campaigns during low demand periods.
- Expand Economy-class capacity since it drives the majority of bookings.

## Tools Used 

- PostgreSQL
- Power BI
- Microsoft Excel
- GitHub

## How To Run

1. Clone repository

git clone https://github.com/maureenkipkosgei/safari-connect-analytics-project.git

2. Create PostgreSQL database

3. Run Scripts in order:
 
safari_connect_ddel.sql
safari_connect_business_questions.sql


create schema safari_connect;

set search_path to safari_connect;

create table safari_connect.bookings_raw(
booking_id text,
passenger_name text,
passenger_phone text,
passenger_gender text,
passenger_city text,
route_code text,
route_from text,
route_to text,
vehicle_plate text,
vehicle_type text,
driver_name text,
driver_rating text,
departure_date text,
departure_time text,
seat_class text,
seats_booked text,
fare_per_seat text,
total_fare text,
payment_method text,
booking_status text,
trip_rating text
);

---Sanity Check--------------------------------------
select * from safari_connect.bookings_raw;
--=========================================================================================
--Create a staging table from the raw table (Incase of data loass we can retrieve the data)
create table safari_connect.bookings_staging as 
select * from safari_connect.bookings_raw;

--====================Cleaning the Staging Table===========================================
--====================Passenger Name=======================================================
--Check number of rows that require cleaning
select
	count(*)
from safari_connect.bookings_staging
where passenger_name != initcap(TRIM(passenger_name));

--Update passenger_name column
update safari_connect.bookings_staging
set passenger_name = initcap(TRIM(passenger_name))
where passenger_name != initcap(TRIM(passenger_name));

--=====================Passenger Phone=====================================================
-- Check number of rows that require cleaning
select 
	count(*)
from safari_connect.bookings_staging 
where passenger_phone is not null and passenger_phone !~ '^0[0-9]{9}$';

-- Remove dashes and special characters
update safari_connect.bookings_staging 
set passenger_phone = regexp_replace(passenger_phone, '[^0-9+]','','g')
where passenger_phone is not null and passenger_phone !~ '^0[0-9]{9}$';

-- Remove +254 and swap with 0
update safari_connect.bookings_staging 
set passenger_phone = regexp_replace(passenger_phone, '^\+254','0')
where passenger_phone like '+254%';

-- Convert empty strings to null
update safari_connect.bookings_staging 
set passenger_phone = coalesce(nullif(passenger_phone,''),null)
where passenger_phone = '';

--=====================Departure Date======================================================
-- Update DD/MM/YYYY
update safari_connect.bookings_staging 
set departure_date = to_char(to_date(departure_date,'DD/MM/YYYY'), 'YYYY-MM-DD')
where departure_date ~ '^\d{2}/\d{2}/\d{4}$';

-- Update MM-DD-YYYY
update safari_connect.bookings_staging 
set departure_date = to_char(to_date(departure_date, 'MM-DD-YYYY'), 'YYYY-MM-DD')
where departure_date ~ '^\d{2}-\d{2}-\d{4}$';

-- Update DD-MM-YY
update safari_connect.bookings_staging 
set departure_date = to_char(to_date(departure_date, 'DD-MM-YY'), 'YYYY-MM-DD')
where departure_date ~ '^\d{2}-\d{2}-\d{2}$';

-- Change data type to date
alter table safari_connect.bookings_staging 
alter column departure_date type date using departure_date::date;

--=====================Passenger City======================================================
--Update Passenger City casing
update safari_connect.bookings_staging
set passenger_city = initcap(trim(passenger_city))
where passenger_city != initcap(TRIM(passenger_city));

--Replace null/empty city in passenger city with 'Unknown'
update safari_connect.bookings_staging
set passenger_city = coalesce(nullif(passenger_city,''),'Unknown');

--=====================Vehicle Type=======================================================
-- Update vehicle type casing
update safari_connect.bookings_staging 
set vehicle_type = initcap(TRIM(vehicle_type))
where vehicle_type != initcap(TRIM(vehicle_type));

--=====================Passenger Gender====================================================
update safari_connect.bookings_staging
set passenger_gender = case
	when trim(passenger_gender) = 'F' then 'Female'
	when trim(passenger_gender) = 'M' then 'Male'
	else initcap(trim(passenger_gender)) 
end
where passenger_gender not in ('Male','Female');

--=====================Payment Method======================================================
--Check number of rows that require cleaning
select
	count(*)
from safari_connect.bookings_staging
where  payment_method != initcap(TRIM(payment_method));

update safari_connect.bookings_staging
set payment_method = case
	when lower(trim(payment_method)) like '%pesa%' then 'M-Pesa'
	when lower(trim(payment_method)) = 'cash' then 'Cash'
	when lower(trim(payment_method)) = 'card' then 'Card'
	else payment_method
end
where payment_method not in ('M-Pesa','Cash','Card');

--=====================Booking Status=======================================================
--Check number of rows that require cleaning
select
	count(*)
from safari_connect.bookings_staging
where  booking_status != initcap(TRIM(booking_status));
	
update safari_connect.bookings_staging
set booking_status = case
	when lower(trim(booking_status)) = 'completed' then 'Completed'
	when lower(trim(booking_status)) = 'cancelled' then 'Cancelled'
	when lower(trim(booking_status)) = 'no show' then 'No Show'
	else booking_status
end
where booking_status not in ('Completed','Cancelled','No Show');

--============Total Fare======================================================================
--Remove 'KES' and change data type to numeric
alter table safari_connect.bookings_staging 
alter column total_fare type numeric
using  cast(regexp_replace(total_fare,'[^0-9.]','','g') as numeric);

--============Fare Per Seat===================================================================
--Remove 'KES' and change data type to numeric
alter table safari_connect.bookings_staging 
alter column fare_per_seat type numeric
using cast(regexp_replace(fare_per_seat,'[^0-9.]','','g') as numeric);

--============Seat Class======================================================================
update safari_connect.bookings_staging
set seat_class = case
	when upper(left(trim(seat_class),1)) = 'E' then 'Economy'
	when upper(left(trim(seat_class),1)) = 'B' then 'Business'
	else seat_class
end
where seat_class not in ('Economy','Business');

--=============Driver Name==============================================
update safari_connect.bookings_staging
set driver_name = initcap(TRIM(driver_name))
where driver_name != initcap(TRIM(driver_name));

--=============Driver Rating============================================
-- Change data type to numeric
alter table safari_connect.bookings_staging 
alter column driver_rating type numeric using nullif(driver_rating,'')::numeric;

--=============Trip Rating==============================================
update safari_connect.bookings_staging
set trip_rating = null 
where trip_rating is not null
and trip_rating != '' and trip_rating::int not between 1 and 5;

-- Change data type to integer
alter table safari_connect.bookings_staging
alter column trip_rating type integer using nullif(trip_rating,'')::integer;

--=============Seats Booked=============================================
select * from safari_connect.bookings_staging
where seats_booked::numeric < 0;

--delete negative rows
delete from safari_connect.bookings_staging
where seats_booked::numeric < 0;

-- Change data type to integer
alter table safari_connect.bookings_staging
alter column seats_booked type integer using nullif(seats_booked, '')::integer;

--=============Booking Id===============================================
-- Check Rows which are duplicates
select booking_id,
	count(*) 
from safari_connect.bookings_staging
group by booking_id 
having count(*) > 1;

--delete the duplicate
delete from safari_connect.bookings_staging 
where ctid not in 
	(select min(ctid) 
	from safari_connect.bookings_staging
	group by booking_id
);

--===================Convert Loose TEXT columns to sized VARCHAR=================================
alter table safari_connect.bookings_staging
	alter column booking_id type varchar(10),
	alter column passenger_name type varchar(100),
	alter column passenger_phone type varchar(10),
	alter column passenger_gender type varchar(10),
	alter column passenger_city type varchar(50),
	alter column route_code type varchar(10),
	alter column route_from type varchar(50),
	alter column route_to type varchar(50),
	alter column vehicle_plate type varchar(15),
	alter column vehicle_type type varchar(20),
	alter column driver_name type varchar(100),
	alter column seat_class type varchar(20),
	alter column payment_method type varchar(20),
	alter column booking_status type varchar(20);

-- Change booking id to primary key--------------------------------------------------------------
alter table safari_connect.bookings_staging 
	add constraint pk_bookings_staging primary key (booking_id);

--Quick Sanity Check--------------------------------------------------------------
select * from safari_connect.bookings_staging;


--===================Create v clean trips View and add columns======================
create or replace view v_clean_trips as 
select *,
		to_char(departure_date, 'YYYY-MM') as travel_month,
		to_char(departure_date, 'Month YYYY') as month_label,
		to_char(departure_date, 'Day') as day_name,
		extract(month from departure_date) as month_num,
		extract(dow from departure_date) as day_of_week,
		(fare_per_seat * seats_booked) as calculated_fare,
		case
			when trip_rating between 4 and 5 then 'Satisfied'
			when trip_rating = 3 then 'Neutral'
			when trip_rating between 1 and 2 then 'Unsatisfied'
			else 'No Rating'
		end as satisfaction
from safari_connect.bookings_staging
where booking_status = 'Completed';

--====================================================================================================
--Quick Sanity Check
select * from v_clean_trips;


		

























	
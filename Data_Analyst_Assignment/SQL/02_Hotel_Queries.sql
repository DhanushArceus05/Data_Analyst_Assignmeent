-- Q1: Get user_id and last booked room_no
WITH RankedBookings AS (
    SELECT user_id, room_no, ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY booking_date DESC) as rn
    FROM bookings
)
SELECT user_id, room_no AS last_booked_room_no FROM RankedBookings WHERE rn = 1;

-- Q2: Booking_id and total billing amount for Nov 2021
SELECT b.booking_id, SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id;

-- Q3: Bill_id and amount for bills > 1000 in Oct 2021
SELECT bc.bill_id, SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

-- Q4: Most and least ordered item of each month in 2021
WITH MonthlyItem AS (
    SELECT EXTRACT(MONTH FROM bill_date) as billing_month, item_id, SUM(item_quantity) as qty
    FROM booking_commercials WHERE EXTRACT(YEAR FROM bill_date) = 2021
    GROUP BY EXTRACT(MONTH FROM bill_date), item_id
),
RankedItems AS (
    SELECT billing_month, item_id, qty,
        RANK() OVER(PARTITION BY billing_month ORDER BY qty DESC) as rank_most,
        RANK() OVER(PARTITION BY billing_month ORDER BY qty ASC) as rank_least
    FROM MonthlyItem
)
SELECT billing_month, item_id, 
    CASE WHEN rank_most = 1 THEN 'Most Ordered' WHEN rank_least = 1 THEN 'Least Ordered' END AS status
FROM RankedItems WHERE rank_most = 1 OR rank_least = 1;

-- Q5: Customers with 2nd highest bill value of each month in 2021
WITH MonthlyBills AS (
    SELECT EXTRACT(MONTH FROM bc.bill_date) as billing_month, b.user_id, SUM(bc.item_quantity * i.item_rate) as val
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id JOIN items i ON bc.item_id = i.item_id
    WHERE EXTRACT(YEAR FROM bc.bill_date) = 2021
    GROUP BY EXTRACT(MONTH FROM bc.bill_date), b.user_id
),
RankedCust AS (
    SELECT billing_month, user_id, val, DENSE_RANK() OVER(PARTITION BY billing_month ORDER BY val DESC) as rnk
    FROM MonthlyBills
)
SELECT billing_month, user_id, val FROM RankedCust WHERE rnk = 2;

-- Q1: Revenue from each sales channel (Year 2021)
SELECT sales_channel, SUM(amount) AS total_revenue 
FROM clinic_sales WHERE EXTRACT(YEAR FROM datetime) = 2021 GROUP BY sales_channel;

-- Q2: Top 10 most valuable customers (Year 2021)
SELECT c.uid, c.name, SUM(cs.amount) AS total_value
FROM clinic_sales cs JOIN customer c ON cs.uid = c.uid
WHERE EXTRACT(YEAR FROM cs.datetime) = 2021
GROUP BY c.uid, c.name ORDER BY total_value DESC LIMIT 10;

-- Q3: Month-wise revenue, expense, profit, status (Year 2021)
WITH Rev AS (
    SELECT EXTRACT(MONTH FROM datetime) as m, SUM(amount) as revenue FROM clinic_sales 
    WHERE EXTRACT(YEAR FROM datetime) = 2021 GROUP BY EXTRACT(MONTH FROM datetime)
),
Exp AS (
    SELECT EXTRACT(MONTH FROM datetime) as m, SUM(amount) as expense FROM expenses 
    WHERE EXTRACT(YEAR FROM datetime) = 2021 GROUP BY EXTRACT(MONTH FROM datetime)
)
SELECT COALESCE(r.m, e.m) AS month, COALESCE(r.revenue, 0) AS rev, COALESCE(e.expense, 0) AS exp,
    (COALESCE(r.revenue, 0) - COALESCE(e.expense, 0)) AS profit,
    CASE WHEN (COALESCE(r.revenue, 0) - COALESCE(e.expense, 0)) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM Rev r FULL OUTER JOIN Exp e ON r.m = e.m;

-- Shared CTE for Q4 and Q5 (Month 9, Year 2021)
WITH ProfitData AS (
    SELECT cl.state, cl.city, cl.cid, 
           (COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(ex.amount), 0)) AS profit
    FROM clinics cl
    LEFT JOIN clinic_sales cs ON cl.cid = cs.cid AND EXTRACT(MONTH FROM cs.datetime) = 9 AND EXTRACT(YEAR FROM cs.datetime) = 2021
    LEFT JOIN expenses ex ON cl.cid = ex.cid AND EXTRACT(MONTH FROM ex.datetime) = 9 AND EXTRACT(YEAR FROM ex.datetime) = 2021
    GROUP BY cl.state, cl.city, cl.cid
)
-- Q4: Most profitable clinic per city
SELECT city, cid, profit FROM (
    SELECT city, cid, profit, RANK() OVER(PARTITION BY city ORDER BY profit DESC) as rnk FROM ProfitData
) x WHERE rnk = 1;

-- Q5: Second least profitable clinic per state
SELECT state, cid, profit FROM (
    SELECT state, cid, profit, RANK() OVER(PARTITION BY state ORDER BY profit ASC) as rnk FROM ProfitData
) y WHERE rnk = 2;

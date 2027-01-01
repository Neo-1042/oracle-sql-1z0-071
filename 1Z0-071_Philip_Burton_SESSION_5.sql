---------------------------------------------------------------------------------------------------
-- 1Z0-071 Oracle SQL Database
-- SESSION 5
-- START = 20261028
-- LAST REVIEW = 20261028
---------------------------------------------------------------------------------------------------
-- GROUP FUNCTIONS
-- SUBQUERIES
-- SELF JOIN
---------------------------------------------------------------------------------------------------
-- ADDING TOTALS
-- Original query:
SELECT
	department
	,employee_number
	,attendance_month
	,sum(number_attendance) AS number_attendance -- total = 35366
FROM tbl_employee JOIN tbl_attendance
USING (employee_number) -- Oracle SQL syntax
GROUP BY department, employee_number, attendance_month
ORDER BY department, employee_number, attendance_month
;

-- Adding a Total per employee
SELECT
	department
	,employee_number
	,attendance_month AS attendance_month -- TIMESTAMP: must match
	,sum(number_attendance) AS number_attendance
FROM tbl_employee JOIN tbl_attendance
USING (employee_number)
GROUP BY department, employee_number, attendance_month
	UNION -- to add total per employee with the 'null' field
SELECT
	department
	,employee_number
	,null -- Gives you the TOTAL
	-- ,TO_DATE('2999-01-01','YYYY-MM-DD')
	,sum(number_attendance) AS number_attendance
FROM tbl_employee JOIN tbl_attendance
USING (employee_number)
GROUP BY department, employee_number -- NOTICE: no 'attendance_month' in here
ORDER BY department, employee_number, attendance_month
	UNION -- to add
SELECT
	department
	,null
	,null
	,sum(number_attendance) AS number_attendance
FROM tbl_employee JOIN tbl_attendance
USING (employee_number)
GROUP BY department -- NOTICE: no 'attendance_month', nor 'employee_number' in here.
ORDER BY department, employee_number, attendance_month
;

-- ROLLUP
-- Add ... GROUP BY ROLLUP (a,b,c,d)
SELECT department, employee_number, attendance_month, sum(number_attendance) AS number_attendance
, GROUPING(attendance_month) AS is_grouping_attendance_month -- 0 FALSE, 1 TRUE
, GROUPING_ID(department, employee_number, attendance_month) AS my_grouping_id -- 1, 2, 4, 8, 16, 32,...
FROM tbl_employee
	INNER JOIN tbl_attendance
GROUP BY ROLLUP(department, employee_number, attendance_month)
ORDER BY department, employee_number, attendance_month
;
-- ROLLUP is an extension of the GROUP BY clause used to generate SUBTOTALS and a GRAND TOTAL
-- directly in your query results without writing multiple UNION ALL statements.
-- ROLLUP works hierarchically from RIGHT to LEFT: it groups by all listed columns, then progressively
-- removes the rightmost column to calculate subtotals, finishing with a grand total across all rows.

-- EXAMPLE with a SALES TABLE:
SELECT region, departament, SUM(sales) AS total_sales
FROM sales_data
GROUP BY ROLLUP(region, department)
;
-- What it returns:
-- For ROLLUP(a, b), Oracle calculates 3 levels of grouping:
-- 1. (region, department) -> Individual totals for each department inside each region
-- 2. (region) -> A subtotal for each region (the department column will show NULL)
-- 3. () -> A grand total for the entire table (both region and department will show NULL)

-- Result: Returns the exact same 4 rows as the same query without ROLLUP
-- plus the subtotals for each region and the final grand total (marked with NULL).
-- | REGION | DEPARTMENT | TOTAL_SALES | Row Type |
-- | ---  |   ---       | --- |       ---    |
-- | East | Electronics | 100 | Standard row |
-- | East | Clothing    | 50  | Standard row |
-- | East | NULL        | 150 | Subtotal for East |
-- | West | Electronics | 200 | Standard row |
-- | West | Clothing    | 80  | Standard row |
-- | West | NULL        | 280 | Subtotal for West |
-- | NULL | NULL        | 430 | Grand Total |
-- (Note: Oracle doesn't automatically guarantee the exact row order shown above unless you add an ORDER BY, though it often displays them grouped together like this.)

-- CUBE(a,b,c) function: get all of the different permutations of groupings
SELECT department, employee_number, attendance_month, sum(number_attendance) AS number_attendance
, GROUPING(attendance_month) AS is_grouping_attendance_month -- 0 FALSE, 1 TRUE
, GROUPING_ID(department, employee_number, attendance_month) AS my_grouping_id -- 1, 2, 4, 8, 16, 32,...
FROM tbl_employee
	INNER JOIN tbl_attendance
GROUP BY CUBE (department, employee_number, attendance_month)
ORDER BY department, employee_number, attendance_month
;

-- GROUPING SETS
SELECT department, employee_number, attendance_month, sum(number_attendance) AS number_attendance
, GROUPING(attendance_month) AS is_grouping_attendance_month -- 0 FALSE, 1 TRUE
, GROUPING_ID(department, employee_number, attendance_month) AS my_grouping_id -- 1, 2, 4, 8, 16, 32,...
FROM tbl_employee
	INNER JOIN tbl_attendance
-- Mind the brackets around each group
-- All of the totals are put at the bottom
GROUP BY GROUPING SETS ((department, employee_number, attendance_month), (department), (employee_number), ())
ORDER BY department, employee_number, attendance_month
;

-- ORDER BY 1 NULLS FIRST
-- GROUPING SETS
SELECT department, employee_number, attendance_month, sum(number_attendance) AS number_attendance
, GROUPING(attendance_month) AS is_grouping_attendance_month -- 0 FALSE, 1 TRUE
, GROUPING_ID(department, employee_number, attendance_month) AS my_grouping_id -- 1, 2, 4, 8, 16, 32,...
FROM tbl_employee
	INNER JOIN tbl_attendance
-- Mind the brackets around each group
-- All of the totals are put at the bottom
GROUP BY GROUPING SETS ((department, employee_number, attendance_month), (department), (employee_number), ())
ORDER BY department NULLS FIRST, employee_number NULLS FIRST, attendance_month NULLS FIRST
;

-- SUMMARY:
-- SELECT section:
-- GROUPING ---> Measure if a particular line uses a total for a particular column
-- GROUPING_ID ---> Measure if a particular line uses a total for a particular set of columns
-- GROUP BY section:
-- ROLLUP ---> Progressive totals
-- CUBE   ---> Every single combination
-- GROUPING SETS ---> Custom combinations

-- Practice Activity 20
-- 1. Add subtotals for each category_name and a grand_total.
-- 2. One of the category_name is NULL. Add a column which shows whether this row is a subtotal, a grand total or part of the original data.

SELECT category_name, subcategory_name
	, SUM(actual_cost) AS total_actual_cost
	, CASE GROUPING_ID(category_name, subcategory_name)
		WHEN 0 THEN 'Original Data'
		WHEN 1 THEN 'Subtotal'
		WHEN 3 THEN 'Grand total' END AS my_group
FROM ptbl_transaction
NATURAL LEFT JOIN ptbl_product
NATURAL LEFT JOIN ptbl_subcategory
NATURAL LEFT JOIN ptbl_category
GROUP BY ROLLUP (category_name, subcategory_name)
ORDER BY category_name, subcategory_name
;
---------------------------------------------------------------------------------------------------
-- SUBQUERIES

-- We want employees whose last name starts with 'Y'
SELECT *
FROM tbl_transaction t
INNER JOIN tbl_employee e
	ON t.employee_number = e.employee_number
WHERE UPPER(employee_last_name) LIKE 'Y%'
ORDER BY employee_number
;

SELECT *
FROM tbl_transaction t
WHERE employee_number IN (126, 127, 128, 129) -- Not a good idea to hard-code this
ORDER BY employee_number
;

-- Better:
-- Embed this query:
SELECT *
FROM tbl_employee
WHERE employee_last_name LIKE 'Y%'
;

SELECT *
FROM tbl_transaction t
WHERE employee_number IN (
	SELECT employee_number
	FROM tbl_employee
	WHERE employee_last_name LIKE 'Y%'
)
ORDER BY employee_number
;

UPDATE tbl_employee
SET employee_last_name = 'Married'
WHERE employee_number = '127'
;
COMMIT; -- This changes the result of the subquery

-- WHERE and NOT
SELECT *
FROM tbl_transaction t
WHERE employee_number IN (
	SELECT employee_number
	FROM tbl_employee
	WHERE employee_last_name NOT LIKE 'Y%'
)
ORDER BY employee_number
;
-- FK constraint: ENABLE NO VALIDATE -> This means that we might still have
-- existing transactions with no employee + employee_number.

-- Thus, the 'NOT' is correctly put in here:
SELECT *
FROM tbl_transaction t
WHERE employee_number NOT IN (
	SELECT employee_number
	FROM tbl_employee
	WHERE employee_last_name LIKE 'Y%'
)
ORDER BY employee_number
;

-- ANY, SOME and ALL
SELECT *
FROM tbl_transaction t
WHERE employee_number = ANY (
	SELECT employee_number
	FROM tbl_employee
	WHERE UPPER(employee_last_name) LIKE 'Y%'
) ORDER BY employee_number
;
/*
ANY = SOME (I don't like that they both do the same, but ok)
employee_number = ANY (126,127,128,129,130) -- OR (inclusive)
employee_number = SOME (126,127,128,129,130) 
employee_number <> ALL (126,127,128,129,130) ---> Different to ALL in this list. This is what you normall want
*/

-- Subqueries in the FROM clause
-- Derived tables -> You can (and should) name them
SELECT *
FROM tbl_transaction
NATURAL JOIN (
	SELECT * FROM tbl_employee WHERE UPPER(employee_last_name) LIKE 'Y%'
) ORDER BY employee_number
;

SELECT T.*, E.*
FROM tbl_transaction T
INNER JOIN (SELECT * FROM tbl_employee WHERE UPPER(employee_last_name) LIKE 'Y%') E -- Name the subquery
ON E.employee_number = T.employee_number
ORDER BY T.employee_number
;


---------------------------------------------------------------------------------------------------
-- END OF SESSION 5
---------------------------------------------------------------------------------------------------
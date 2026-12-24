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



---------------------------------------------------------------------------------------------------
-- END OF SESSION 5
---------------------------------------------------------------------------------------------------
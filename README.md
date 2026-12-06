# SQL Calculator

A calculator built in MySQL using a stored procedure, a trigger, and a cursor.

## Components
- **Procedure `calculate`**: performs +, -, *, /, % and handles divide-by-zero and invalid operators.
- **Trigger `before_calc_insert`**: automatically computes the result when a new row is inserted.
- **Cursor in `calculation_summary`**: reads every saved calculation row by row and returns totals, success/failure counts, and the average.

## How to run
1. Open `calculator.sql` in MySQL Workbench.
2. Run the whole script.
3. Insert a calculation: `INSERT INTO calculations (num1, num2, operator) VALUES (10, 5, '+');`
4. View the summary: `CALL calculation_summary();`

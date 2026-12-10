# Snowpark notes 
1. What is a Session?
A Session is the connection between Python and Snowflake. It allows the access to the Snowflake database, read tables, run queries and work with the data from Python.

2. Laziness Snowpark
Snowpark uses lazy evaluation. This means that when I write something like a filter, it doesn't immediately execute the query in Snowflake. It just builds a description of what I want to do. The actual query runs when I ask for the results, for example with .show(), .collect() or .count().

3. How does Snowpark work?
 e.g. I write a filter in Python, Snowpark generates the corresponding SQL query and executes it in Snowflake


### SQL vs. Snowpark (Python)

| SQL | Snowpark (Python) |
|---|---|
| `SELECT column1, column2` | `.select(col("column1"), col("column2"))` |
| `SELECT DISTINCT` | `.select(...).distinct()` |
| `WHERE` | `.filter(...)` / `.where(...)` |
| `IS NULL` | `.is_null()` |
| `IS NOT NULL` | `.is_not_null()` |
| `COALESCE()` | `coalesce(...)` |
| `CASE WHEN ... THEN ... ELSE ... END` | `when(...).otherwise(...)` |
| `GROUP BY` | `.group_by(...).agg(...)` |
| `HAVING` | `.filter(...)` after aggregation |
| `JOIN` | `.join(...)` |
| `LEFT JOIN` | `.join(..., how="left")` |
| `UNION ALL` | `.union_all(...)` |
| `UNION` | `.union(...)` |
| `ORDER BY` | `.sort(...)` / `.order_by(...)` |
| `LIMIT` | `.limit(...)` |
| `WITH` (CTE) | A variable holding an earlier DataFrame |
| `COUNT(DISTINCT column)` | `count_distinct(...)` |


>Some SQL queries (Q4-Q6-Q7) from 05_analysis.sql are translated into Snowpark in python/01_snowpark_translations.py
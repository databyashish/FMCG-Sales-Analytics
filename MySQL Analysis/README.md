# MySQL Analysis

Database setup and analysis phase for the FMCG project. Built a 5-table relational database (955 rows) from the cleaned Power Query outputs.

## What was done
- Created the schema, set up primary/foreign keys, and loaded CSVs using `LOAD DATA LOCAL INFILE`.
- Checked row counts and made sure there were no broken links between tables.
- Wrote 6 SQL scripts covering sales, products, retailers, and profitability.
- Found a 23.84% overall margin, with 26% of SKUs recording zero sales.
- Q4 drove nearly 40% of annual revenue.
- Margins drop sharply from 31% to 18.9% as discounts increase.

## File Deliverables
- SQL Scripts: `01_Setup.sql` to `06_Benchmark.sql`
- ERD: `erd.png` 

Simulated 2025 FMCG dataset. Next stage: Excel MIS reporting.
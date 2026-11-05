Power Query ETL | FMCG Sales Analytics

Data preparation for end-to-end FMCG business analysis

Overview

The ETL stage prepares simulated FMCG business data for downstream analysis across MySQL, Excel and Power BI.

955 source records | 5 source datasets | 6 Power Query outputs**

Data Transformation Highlights

- Standardized product, retailer, city and sales representative datasets.
- Mapped manufacturing plant locations to standardized plant codes.
- Integrated retailer records with the City Master reference.
- Created separate reporting-ready and normalized retailer outputs.
- Recalculated transaction-level sales, discount, GST, invoice and profitability metrics.
- Prepared consistent data structures for relational database development and business reporting.

Business Calculations

| Metric | Business logic |
|---|---|
| Sales Amount | Gross Amount − Discount |
| Invoice Amount | Sales Amount + GST |
| Cost Amount | Quantity × Manufacturing Cost |
| Profit | Sales Amount − Cost Amount |
| Profit Margin | Profit / Sales Amount |

Data Validation

- Reviewed missing values, duplicate records and column quality.
- Checked identifier uniqueness and dataset relationships.
- Validated retailer-to-city mapping.
- Checked sales-to-product matching.
- Reconciled source sales amounts against recalculated taxable amounts.

Most sales amount comparisons resulted in zero difference, with small decimal-level rounding differences observed in a limited number of records.

 Deliverables

- Six Power Query M-code files.
- Raw source datasets.
- Processed analytical datasets.
- ETL validation and transformation evidence.

Role in the Overall Project

Power Query ETL → MySQL → Excel & Power BI → Integrated Business Insights**

This stage establishes the data foundation for subsequent sales, product, retailer and profitability analysis.

Dataset: Simulated FMCG sales data covering January–December 2025. No actual business or individual records are represented.*

Project status:** ETL stage completed. Downstream analytics stages are part of the ongoing project.
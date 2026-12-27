# PostgreSQL Data Warehouse & Analytics Project

A hands-on **Data Engineering portfolio project** demonstrating how to design and implement a modern SQL data warehouse using **PostgreSQL** and the **Medallion Architecture (Bronze, Silver, Gold)**.

The project integrates CRM and ERP datasets, cleans and standardizes source records, and produces a **star-schema analytical model** ready for SQL-based analysis and downstream business intelligence tools.

> **Scope:** This repository focuses on **data warehouse engineering and analytical data modeling**. A Power BI dashboard is intentionally **not part of this project**.

## Data Architecture

![Data Warehouse Architecture](docs/data_architecture.png)

The architecture is organized into three PostgreSQL schemas:

| Layer | Purpose | Implementation |
| --- | --- | --- |
| **Bronze** | Preserve raw CRM and ERP data | Tables loaded from CSV files |
| **Silver** | Clean, standardize, validate, and enrich data | Transformed PostgreSQL tables |
| **Gold** | Provide business-ready data for analytics | SQL views organized as a star schema |

### Bronze: Raw Data
- Ingest six CSV files from the CRM and ERP source systems.
- Preserve source column names and raw business values.
- Use a **full-refresh** strategy (`TRUNCATE` followed by `COPY`).
- Centralize ingestion in the `bronze.load_bronze()` stored procedure.

### Silver: Cleaned and Standardized Data
- Remove unwanted duplicates and extra whitespace.
- Standardize customer attributes, product classifications, and country names.
- Harmonize identifiers across CRM and ERP systems.
- Validate and convert dates, and apply defined business rules.
- Load transformed records through `silver.load_silver()`.

### Gold: Business-Ready Data
Create three SQL views for a **star schema**:

| View | Role | Main content |
| --- | --- | --- |
| `gold.dim_customers` | Customer dimension | Customer details, demographics, and location |
| `gold.dim_products` | Product dimension | Current products, categories, and attributes |
| `gold.fact_sales` | Sales fact | Orders, dimension keys, dates, quantities, and sales amounts |

The fact view links sales to the customer and product dimensions using surrogate keys. **Gold uses ordinary views**, so no separate Gold loading procedure is required.

## Project Objectives

1. **Data Architecture:** Design a layered PostgreSQL data warehouse.
2. **Data Ingestion:** Import CRM and ERP CSV datasets into Bronze.
3. **Data Transformation:** Build reusable SQL procedures for Silver cleansing and standardization.
4. **Data Integration:** Combine source systems into consistent business entities.
5. **Dimensional Modeling:** Build customer and product dimensions with a sales fact view.
6. **Data Quality:** Check duplicates, missing keys, date validity, and fact-to-dimension relationships.
7. **Documentation:** Maintain architecture diagrams, data flow diagrams, data models, and SQL documentation.

## Technology Stack

| Technology | Use |
| --- | --- |
| [PostgreSQL](https://www.postgresql.org/) | Database and SQL processing |
| [pgAdmin 4](https://www.pgadmin.org/) | Database administration and SQL execution |
| SQL / PL/pgSQL | Data loading, transformation, and analytical views |
| CSV | Source datasets |
| [Draw.io](https://www.drawio.com/) | Architecture and data model diagrams |
| Git & GitHub | Version control and project publication |

## Data Sources

The warehouse integrates two source systems:

**CRM**
- `cust_info.csv`: customer information
- `prd_info.csv`: product information and versions
- `sales_details.csv`: sales transactions

**ERP**
- `CUST_AZ12.csv`: customer birth dates and gender
- `LOC_A101.csv`: customer location information
- `PX_CAT_G1V2.csv`: product categories and subcategories

The initial scope uses **full refreshes** and **current-state reporting**; historical tracking with SCD Type 2 is not implemented.

## Repository Structure

```text
sql-data-warehouse-project/
├── datasets/                 # CRM and ERP source CSV datasets
├── docs/                     # Architecture, data flow, and modeling diagrams
├── scripts/
│   ├── init_database.sql     # PostgreSQL schema initialization
│   ├── bronze/
│   │   ├── ddl_bronze.sql
│   │   └── load_bronze.sql
│   ├── silver/
│   │   ├── ddl_silver.sql
│   │   └── load_silver.sql
│   └── gold/
│       └── ddl_gold.sql
├── tests/                    # Silver and Gold data quality checks
├── README.md
└── LICENSE
```

See the `docs/` directory for the project diagrams and supporting documentation.

## How to Run the Project

**Prerequisites:** PostgreSQL, pgAdmin 4 (or another SQL client), and access to the source CSV files.

1. Create a PostgreSQL database named `datawarehouse` and connect to it.
2. Run `scripts/init_database.sql` to initialize the `bronze`, `silver`, and `gold` schemas.
3. Run `scripts/bronze/ddl_bronze.sql` to create the Bronze tables.
4. Ensure the CSV file paths inside `scripts/bronze/load_bronze.sql` match paths accessible to the **PostgreSQL server**. The script uses `COPY`, not client-side `\copy`.
5. Run `scripts/bronze/load_bronze.sql` to create the ingestion procedure, then execute:

   ```sql
   CALL bronze.load_bronze();
   ```

6. Run `scripts/silver/ddl_silver.sql`, followed by `scripts/silver/load_silver.sql`, then execute:

   ```sql
   CALL silver.load_silver();
   ```

7. Run `scripts/gold/ddl_gold.sql` to create the analytical views.
8. Run the quality-check SQL scripts in `tests/` and review any reported anomalies.

> **Note:** `TRUNCATE` replaces existing Bronze and Silver records. Back up important data before rerunning full loads. Some scripts assume the source CSV layout used in this project.

## Example Analytical Query

**Sales by customer country:**

```sql
SELECT
    c.country,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales AS f
JOIN gold.dim_customers AS c
    ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
```

Other potential analytical questions include product performance, customer contribution to sales, and monthly sales trends. These queries illustrate how the Gold model can be consumed; a dashboard is outside this repository's scope.

## Data Quality and Validation

Quality-check scripts are maintained in `tests/`. They are designed to help inspect:

- Duplicate customer and product business keys.
- Missing or invalid dates and inconsistent sales measures.
- Missing customer or product lookups in the sales fact.
- Unexpected row multiplication after joins.
- Referential consistency between Gold facts and dimensions.

The presence of these checks does **not** by itself guarantee that all datasets pass them; results should be reviewed after each load.

## Project Documentation

The `docs/` directory contains diagrams illustrating the warehouse architecture, the flow of data across layers, and the dimensional model. These materials help explain the data lineage and design decisions behind the SQL scripts.

## Project Status

**Data warehouse implementation and repository documentation completed; validation and improvements remain ongoing.**

This repository is a learning and portfolio implementation, not a production deployment. Future improvements may include stronger automated tests, incremental loading, and persistent surrogate keys.

## Acknowledgments

This project is **inspired by the educational SQL Data Warehouse project from [Data with Baraa](https://www.youtube.com/@DataWithBaraa)**. I adapted the implementation to PostgreSQL and documented it as part of my Data Engineering learning journey. Credit for the original educational project and datasets belongs to their respective creators.

## License

See the [LICENSE](LICENSE) file for the repository's license. Any third-party datasets or resources remain subject to their own applicable terms.

## About Me

**Cheick Oumar DOUMBIA**  
Engineering Student, Data & Artificial Intelligence  
**École Supérieure Multinationale des Télécommunications (ESMT)**, Dakar, Senegal

Interested in **Data Engineering, Data Science, Artificial Intelligence, and Database Systems**.

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Profile-blue?logo=linkedin)](https://www.linkedin.com/in/cheick-oumar-doumbia-77991b3a0)  
[![GitHub](https://img.shields.io/badge/GitHub-cdoumb-black?logo=github)](https://github.com/cdoumb)

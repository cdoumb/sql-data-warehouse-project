# PostgreSQL Data Warehouse & Analytics Project

Welcome to my **PostgreSQL Data Warehouse & Analytics Project**!

This project demonstrates the design and implementation of a modern
Data Warehouse using PostgreSQL, covering the complete data engineering
workflow, from raw data ingestion and transformation to data modeling
and analytical reporting.

Developed as a hands-on portfolio project, it aims to apply industry
best practices in SQL development, data engineering, data architecture,
and business intelligence.

The project follows the Medallion Architecture, organizing data into
three layers: Bronze, Silver, and Gold.

---

## Data Architecture

The Data Warehouse follows the **Medallion Architecture**, consisting
of three layers:

![Data Architecture](docs/data_architecture.png)

### Bronze Layer: Raw Data

The Bronze Layer stores raw data ingested from the source systems.

- Data sources: CRM and ERP.
- Source format: CSV files.
- Storage: PostgreSQL tables within the `bronze` schema.
- Loading strategy: Full Load.
- Data transformations: None.

**Purpose:** Preserve source data for traceability and debugging.

### Silver Layer: Cleaned & Standardized Data

The Silver Layer contains cleaned, validated, and standardized data.

Main transformations include:

- Data cleansing.
- Handling missing values.
- Removing duplicates.
- Data type conversions.
- Data standardization.
- Data normalization.
- Data enrichment.
- Data quality checks.

**Purpose:** Prepare reliable and consistent datasets for downstream
analytical processing.

### Gold Layer: Business-Ready Data

The Gold Layer provides business-ready datasets optimized for
analytics and reporting.

This layer includes:

- Data integration.
- Business transformations.
- Dimensional modeling.
- Fact and dimension models.
- Star schema design.
- Analytical SQL views.

**Purpose:** Provide structured datasets for business intelligence,
reporting, and analytical queries.

---

## Project Overview

This project covers four main areas:

### 1. Data Architecture

Designing a modern Data Warehouse using PostgreSQL and the
Medallion Architecture.

### 2. Data Engineering

Developing SQL-based data pipelines to:

- Extract data from CSV files.
- Load raw data into PostgreSQL.
- Clean and transform datasets.
- Integrate CRM and ERP data.
- Prepare data for analytical consumption.

### 3. Data Modeling

Designing analytical data models using:

- Fact tables.
- Dimension tables.
- Star schema modeling.
- Business-oriented relationships.

### 4. Data Analytics & Reporting

Developing SQL queries to analyze:

- Customer behavior.
- Product performance.
- Sales trends.
- Business performance indicators.

---

## Technology Stack

| Technology | Purpose |
|------------|---------|
| PostgreSQL | Database Management System |
| SQL | Data transformation and analytics |
| pgAdmin / DBeaver | Database administration and SQL development |
| Git | Version control |
| GitHub | Source code management and portfolio |
| Draw.io | Data architecture and modeling diagrams |
| Notion | Project planning and task management |
| CSV | Source data format |

---

## Important Links & Tools

The project uses free and open-source tools whenever possible.

- **[Datasets](datasets/):**
  Source datasets containing CRM and ERP data.

- **[PostgreSQL](https://www.postgresql.org/download/):**
  Open-source relational database management system.

- **[pgAdmin](https://www.pgadmin.org/download/):**
  PostgreSQL administration and development interface.

- **[DBeaver Community](https://dbeaver.io/download/):**
  Database management and SQL development tool.

- **[GitHub](https://github.com/):**
  Platform for source code management and collaboration.

- **[Draw.io](https://www.drawio.com/):**
  Tool for designing data architecture and data models.

- **[Notion](https://www.notion.so/):**
  Project planning and task management.

---

## Project Requirements

### Building the Data Warehouse (Data Engineering)

#### Objective

Develop a modern Data Warehouse using PostgreSQL to consolidate
sales data from multiple source systems, enabling analytical
reporting and data-driven decision-making.

#### Specifications

**Data Sources**

Import data from two source systems:

- Enterprise Resource Planning (ERP).
- Customer Relationship Management (CRM).

Both sources are provided as CSV files.

**Data Quality**

Identify and resolve data quality issues before analytical processing.

**Data Integration**

Combine CRM and ERP data into a unified analytical data model.

**Data Modeling**

Develop fact and dimension models to support business analytics.

**Scope**

Focus on the latest available datasets.

Historical tracking using Slowly Changing Dimensions (SCD Type 2)
is outside the initial project scope.

**Documentation**

Provide clear documentation covering:

- Data architecture.
- Data flow.
- Data models.
- Naming conventions.
- Data catalog.
- Data quality checks.

---

## Analytics & Reporting

### Objective

Develop SQL-based analytics to generate actionable business insights.

### Key Analysis Areas

#### Customer Analytics

- Customer purchasing behavior.
- Customer segmentation.
- Customer contribution to sales.

#### Product Analytics

- Product sales performance.
- Best-performing products.
- Product category analysis.

#### Sales Analytics

- Sales trends over time.
- Revenue analysis.
- Business performance indicators.

---

## Repository Structure

```text
postgresql-data-warehouse/
|
|-- datasets/
|   |-- crm/
|   |-- erp/
|
|-- docs/
|   |-- data_architecture.drawio
|   |-- data_architecture.png
|   |-- data_flow.drawio
|   |-- data_models.drawio
|   |-- data_catalog.md
|   |-- naming-conventions.md
|   |-- requirements.md
|
|-- scripts/
|   |-- init_database.sql
|   |
|   |-- bronze/
|   |-- silver/
|   |-- gold/
|
|-- tests/
|
|-- README.md
|-- LICENSE
|-- .gitignore
```

---

## PostgreSQL Database Architecture

The project uses PostgreSQL schemas to organize the different
layers of the Data Warehouse.

### Database Initialization

```sql
CREATE DATABASE datawarehouse;
```

Connect to the `datawarehouse` database before creating the schemas.

```sql
CREATE SCHEMA IF NOT EXISTS bronze;

CREATE SCHEMA IF NOT EXISTS silver;

CREATE SCHEMA IF NOT EXISTS gold;
```

### Schema Responsibilities

| Schema | Responsibility |
|--------|----------------|
| bronze | Raw data ingestion |
| silver | Data cleansing and standardization |
| gold | Analytical models and business-ready views |

---

## Data Loading Strategy

The initial implementation follows a batch-oriented approach.

### Bronze Layer

- Full data extraction.
- CSV file ingestion.
- Full table reload.
- No transformations.

### Silver Layer

- Full data processing.
- Data cleansing.
- Data standardization.
- Data validation.

### Gold Layer

- Business transformations.
- Dimensional modeling.
- SQL analytical views.

The project initially focuses on current-state data using
an SCD Type 1 approach where applicable.

---

## Project Workflow

The project follows these main phases:

1. Requirements Analysis
2. Data Architecture Design
3. Project Initialization
4. Bronze Layer Implementation
5. Silver Layer Implementation
6. Gold Layer Implementation
7. Data Quality Testing
8. Data Analytics
9. Documentation

---

## Learning Objectives

Through this project, I aim to strengthen my skills in:

- Advanced SQL development.
- PostgreSQL database management.
- Data Warehouse architecture.
- ETL/ELT concepts.
- Data integration.
- Data cleansing and transformation.
- Dimensional data modeling.
- SQL-based analytics.
- Data quality validation.
- Git and GitHub workflows.
- Technical documentation.

---

## Project Status

**Status: In Progress**

This project is being developed progressively as part of my
practical learning journey in Data Engineering and Analytics.

---

## Acknowledgments

This project is inspired by the SQL Data Warehouse portfolio
project and educational resources created by
[Data with Baraa](https://www.youtube.com/@DataWithBaraa).

The implementation is being adapted to PostgreSQL for
learning and portfolio development purposes.

---

## License

This project is intended to be released under the MIT License.

See the [LICENSE](LICENSE) file for details once the license
has been added to the repository.

---

## About Me

**Cheick Oumar DOUMBIA**

Data & Artificial Intelligence Engineering Student  
École Supérieure Multinationale des Télécommunications (ESMT)  
Dakar, Senegal

Interested in:

- Data Engineering
- Data Science
- Artificial Intelligence
- Database Systems
- Software Development

### Connect With Me

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Profile-blue?logo=linkedin)](https://www.linkedin.com/in/cheick-oumar-doumbia-77991b3a0)

[![GitHub](https://img.shields.io/badge/GitHub-cdoumb-black?logo=github)](https://github.com/cdoumb)

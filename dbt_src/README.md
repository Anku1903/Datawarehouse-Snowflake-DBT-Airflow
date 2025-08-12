
# Coffee Data Warehouse (DBT + Snowflake)

This project builds a scalable data warehouse for coffee shop transactions using DBT and Snowflake. It processes millions of daily records and supports analytics for sales, customer behavior, product performance, and more.

## Table of Contents
| Folder/File         | Description                                                      |
|--------------------|------------------------------------------------------------------|
| dbt_project.yml    | Main DBT project configuration                                   |
| models/            | All DBT models (SQL files) organized by layer                    |
| ├─ staging/        | Cleans and standardizes raw data from source files               |
| ├─ intermediate/   | Aggregates and enriches data for analytics                       |
| ├─ marts/          | Business-ready tables: dimensions (dim) and facts (fact)         |
| ├─ core/           | Advanced analytics: CLV, store/product analytics                 |
| macros/            | Custom DBT macros for schema, model naming, pivots, etc.         |
| tests/             | Data quality tests (generic and singular)                        |
| ├─ generic/        | Uniqueness, not-null, positive amounts tests                     |
| ├─ singular/       | Referential integrity and business logic tests                   |
| seeds/             | Static data (date spine, holidays) for models                    |
| snapshots/         | SCD Type 2 snapshots for historical tracking                     |
| analyses/          | SQL files for business analysis and reporting                    |

## How It Works
- **Raw Data**: Located in `coffe-raw-data/` (CSV files for transactions, users, stores, etc.)
- **Staging Models**: Clean and prepare raw data for further processing.
- **Intermediate Models**: Aggregate and enrich data for analytics.
- **Mart Models**: Create business-ready tables for reporting and dashboards.
- **Core Models**: Advanced analytics (customer lifetime value, store/product performance).
- **Macros**: Reusable SQL logic for schema/model naming, pivots, incremental loads, etc.
- **Tests**: Automated checks for data quality and integrity.
- **Snapshots**: Track historical changes in key dimensions (customers, stores, products).
- **Analyses**: Ready-to-use SQL for business insights and segmentation.

## Getting Started
1. Install DBT and configure your Snowflake connection.
2. Place raw data in the `coffe-raw-data/` folder.
3. Run DBT models: `dbt run`
4. Run tests: `dbt test`
5. Run snapshots: `dbt snapshot`
6. Explore analyses for business insights.

## Project Highlights
- Scalable processing of 2M+ daily records
- 30+ DBT models with automated tests
- SCD Type 2 dimensions for historical accuracy
- Advanced analytics and business reporting

For more details, see each folder and file above.

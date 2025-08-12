# Coffee Data Warehouse Project

This repository contains an end-to-end data warehouse solution for coffee shop transactions, built using DBT, Snowflake, and orchestrated with Apache Airflow. It is designed to process millions of daily records and deliver actionable business insights.

## Table of Contents
| Section/Folders         | Description                                                      |
|------------------------|------------------------------------------------------------------|
| coffe-raw-data/        | Raw CSV data for transactions, users, stores, products, etc.      |
| dbt_src/               | DBT project: models, macros, tests, snapshots, analyses           |
| ├─ models/             | DBT models organized by layer (staging, intermediate, marts, core)|
| ├─ macros/             | Custom DBT macros for reusable SQL logic                          |
| ├─ tests/              | Data quality and integrity tests                                  |
| ├─ seeds/              | Static data for models (date spine, holidays)                     |
| ├─ snapshots/          | SCD Type 2 snapshots for historical tracking                      |
| ├─ analyses/           | SQL files for business analysis and reporting                     |
| └─ README.md           | DBT project documentation                                         |
| airflow/               | Airflow DAGs for pipeline orchestration                          |
| logs/                  | DBT and pipeline logs                                             |

## Project Overview
- **Raw Data**: Synthetic coffee shop transactions, users, stores, products, payment methods, and vouchers. Located in `coffe-raw-data/`.
- **DBT Models**: Clean, transform, and aggregate data into business-ready tables. Organized by layers for best practices.
- **Macros & Seeds**: Reusable SQL logic and static data to support models.
- **Tests**: Automated checks for data quality, uniqueness, referential integrity, and business rules.
- **Snapshots**: Track historical changes in key dimensions using SCD Type 2.
- **Analyses**: Ready-to-use SQL for customer segmentation, store performance, and product popularity.
- **Airflow Orchestration**: Automated pipeline for running DBT models, tests, snapshots, and analyses on schedule.

## How to Use
1. **Prepare Environment**
   - Install DBT, Snowflake connector, and Apache Airflow.
   - Configure your Snowflake account and Airflow environment.
2. **Load Raw Data**
   - Place all CSV files in the `coffe-raw-data/` folder.
3. **Run DBT Pipeline**
   - Navigate to `dbt_src/` and run:
     - `dbt run` to build models
     - `dbt test` to validate data
     - `dbt snapshot` to track history
     - Explore analyses for insights
4. **Orchestrate with Airflow**
   - Use the DAG in `airflow/coffee_dbt_pipeline_dag.py` to automate the pipeline
   - Schedule, monitor, and manage pipeline runs
5. **Review Logs**
   - Check the `logs/` folder for DBT and pipeline execution details

## Key Features
- Scalable processing of 2M+ daily records
- 30+ DBT models with automated tests and business logic
- SCD Type 2 dimensions for historical accuracy
- Advanced analytics: customer lifetime value, store/product performance, segmentation
- Automated orchestration and monitoring with Airflow

## Folder Structure
```
coffe-raw-data/         # Raw CSV data
  dbt_src/             # DBT project (models, macros, tests, etc.)
  airflow/             # Airflow DAGs for orchestration
  logs/                # Pipeline and DBT logs
```

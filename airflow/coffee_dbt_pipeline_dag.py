"""
Airflow DAG for orchestrating the Coffee Data Warehouse DBT + Snowflake pipeline
"""
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.utils.dates import days_ago
from datetime import timedelta

# Default arguments for the DAG
default_args = {
    'owner': 'data-engg-team',
    'depends_on_past': False,
    'email_on_failure': True,
    'email': ['data-team@example.com'],
    'retries': 2,
    'retry_delay': timedelta(minutes=10),
}

db_project_dir = '/home/airflow/data-warehouse-snowflake-dbt/dbt_src'  # Update path as needed

db_env = 'prod'  # Change to 'dev' or 'staging' as needed

with DAG(
    'coffee_dbt_pipeline',
    default_args=default_args,
    description='Orchestrates DBT models, tests, snapshots, and analyses for Coffee DW',
    schedule_interval='0 2 * * *',  # Daily at 2 AM
    start_date=days_ago(1),
    catchup=False,
    tags=['dbt', 'snowflake', 'coffee', 'etl'],
) as dag:

    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command=f"cd {db_project_dir} && dbt run --target {db_env}"
    )

    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command=f"cd {db_project_dir} && dbt test --target {db_env}"
    )

    dbt_snapshot = BashOperator(
        task_id='dbt_snapshot',
        bash_command=f"cd {db_project_dir} && dbt snapshot --target {db_env}"
    )

    dbt_analyses = BashOperator(
        task_id='dbt_analyses',
        bash_command=f"cd {db_project_dir} && dbt run-operation run_analyses --args '{{}}' --target {db_env}"
    )

    dbt_run >> dbt_test >> dbt_snapshot >> dbt_analyses

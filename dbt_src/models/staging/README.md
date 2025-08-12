# Staging Models

This folder contains the staging models for the Coffee Shop Data Warehouse. Staging models are the first layer of transformation in our DBT project and serve as a clean, standardized interface to the raw data.

## Purpose

Staging models perform the following functions:
- **Data Type Standardization**: Convert all data types to appropriate formats
- **Data Cleaning**: Remove leading/trailing spaces, standardize text fields
- **Basic Calculations**: Add simple derived fields and business logic
- **Data Quality Flags**: Add flags to identify potential data quality issues
- **Metadata Tracking**: Add audit fields for tracking data lineage

## Models Overview

### Core Transaction Models
- **`stg_transactions`**: Main transaction data with monetary calculations and discount analysis
- **`stg_transaction_items`**: Individual items within transactions with price validation

### Customer & User Models
- **`stg_users`**: Customer demographics with age calculations and lifecycle stages

### Location & Store Models
- **`stg_stores`**: Store information with geographic classifications and area categories

### Product Models
- **`stg_menu_items`**: Product catalog with pricing tiers and seasonal availability tracking

### Payment & Promotion Models
- **`stg_payment_methods`**: Payment methods with channel and type classifications
- **`stg_vouchers`**: Promotional vouchers with status tracking and campaign classifications

## Key Features

### Data Quality Monitoring
Each staging model includes data quality flags to identify:
- Invalid coordinates
- Price accuracy discrepancies
- Invalid date ranges
- Missing required fields

### Business Logic
- **Customer Segmentation**: Age groups and lifecycle stages
- **Store Classification**: Geographic areas and state abbreviations
- **Product Tiers**: Budget, Standard, and Premium pricing categories
- **Payment Channels**: Physical vs Digital payment methods
- **Voucher Status**: Active, Expired, and Future voucher tracking

### Calculated Fields
- Discount percentages
- Age calculations
- Geographic validations
- Seasonal duration calculations
- Customer registration metrics

## Usage

These staging models serve as the foundation for all downstream transformations. They should be referenced by:
- Intermediate models for business logic
- Dimension tables for SCD Type 2 tracking
- Fact tables for transaction analysis

## Testing

All staging models include comprehensive testing:
- **Generic Tests**: Not null, unique, positive values
- **Custom Tests**: Business logic validation
- **Data Quality Flags**: Automated quality monitoring

## Dependencies

- Raw data sources defined in `sources.yml`
- Custom generic tests in `tests/generic/`
- Environment variables for database and schema configuration

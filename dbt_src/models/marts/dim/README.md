# Dimension Tables (marts/dim)

## Overview

The dimension layer contains the core dimension tables that form the foundation of our dimensional data model. These tables provide the descriptive attributes and context needed for analyzing business metrics in the fact tables.

## Purpose

- **Dimensional Modeling**: Implement star schema design with well-defined dimensions
- **SCD Type 2 Support**: Track historical changes in customer attributes over time
- **Business Intelligence**: Provide rich, descriptive attributes for analysis and reporting
- **Performance Optimization**: Optimize query performance with proper indexing and materialization
- **Data Quality**: Ensure data integrity through comprehensive testing and validation

## Dimension Tables

### 1. dim_customers
**Purpose**: Customer dimension with SCD Type 2 support for tracking customer changes over time.

**Key Features**:
- **SCD Type 2**: Tracks historical changes in customer attributes
- **RFM Segmentation**: Recency, Frequency, Monetary analysis
- **Behavioral Attributes**: Customer preferences, engagement metrics
- **Demographic Data**: Age, gender, lifecycle stage
- **Performance Metrics**: Total transactions, spending patterns

**Business Value**:
- Customer lifecycle analysis
- Segmentation for targeted marketing
- Customer retention strategies
- Behavioral pattern analysis

### 2. dim_products
**Purpose**: Product catalog with performance metrics and classifications.

**Key Features**:
- **Product Catalog**: Complete product information
- **Performance Metrics**: Sales volume, revenue, customer reach
- **Classifications**: Product type, price tier, category
- **Seasonal Attributes**: Availability periods, seasonal flags
- **Performance Scoring**: Product health and performance indicators

**Business Value**:
- Product performance analysis
- Inventory optimization
- Pricing strategy insights
- Category performance comparison

### 3. dim_stores
**Purpose**: Store information with geographic and performance attributes.

**Key Features**:
- **Geographic Data**: Location, coordinates, area classification
- **Performance Metrics**: Revenue, transactions, customer count
- **Operational Insights**: Payment methods, product mix, time patterns
- **Health Scoring**: Store performance and health status
- **Segmentation**: Revenue, volume, efficiency classifications

**Business Value**:
- Store performance comparison
- Geographic expansion analysis
- Operational optimization
- Market penetration insights

### 4. dim_time
**Purpose**: Comprehensive time dimension for temporal analysis.

**Key Features**:
- **Standard Attributes**: Year, month, day, quarter, week
- **Business Intelligence**: Business days, holidays, weekends
- **Fiscal Periods**: Fiscal year, quarter, month calculations
- **Seasonal Analysis**: Seasons, promotional periods
- **Relative Dates**: Days ago/ahead, period comparisons

**Business Value**:
- Time-series analysis
- Seasonal trend identification
- Holiday impact analysis
- Period-over-period comparisons

### 5. dim_payment_methods
**Purpose**: Payment method classifications with usage statistics.

**Key Features**:
- **Payment Classifications**: Type, channel, group classifications
- **Usage Statistics**: Transaction volume, revenue, customer reach
- **Performance Metrics**: Average transaction value, usage frequency
- **Status Tracking**: Active, recently used, rarely used status
- **Trend Analysis**: Usage patterns over time

**Business Value**:
- Payment preference analysis
- Transaction cost optimization
- Customer payment behavior
- Payment method performance

### 6. dim_vouchers
**Purpose**: Voucher information with redemption and performance metrics.

**Key Features**:
- **Voucher Attributes**: Discount type, value, validity periods
- **Usage Statistics**: Redemption count, revenue impact
- **Performance Metrics**: ROI, effective discount percentage
- **Status Tracking**: Active, expired, fully redeemed status
- **Campaign Analysis**: Campaign type, redemption rates

**Business Value**:
- Campaign effectiveness analysis
- Discount strategy optimization
- Customer acquisition insights
- Revenue impact measurement

## Key Design Principles

### 1. Surrogate Keys
- All dimensions use surrogate keys for optimal performance
- Generated using `dbt_utils.generate_surrogate_key()`
- Ensures uniqueness and stability

### 2. SCD Type 2 Implementation
- **dim_customers** implements SCD Type 2 for historical tracking
- `effective_date` and `expiry_date` fields track validity periods
- `is_current` flag identifies current records

### 3. Performance Optimization
- **Materialization**: All dimensions materialized as tables
- **Indexing**: Strategic indexes on key columns for query performance
- **Clustering**: Optimized for common query patterns

### 4. Data Quality
- **Comprehensive Testing**: Not null, unique, positive values, accepted values
- **Business Rules**: Enforced through accepted_values tests
- **Data Validation**: Accuracy flags for data quality monitoring

## Dependencies

### Upstream Dependencies
- **staging/**: All staging models provide base data
- **intermediate/**: Customer behavior, store performance, product analytics, time dimension

### Downstream Dependencies
- **marts/fact/**: Fact tables will reference these dimensions
- **analyses/**: Business intelligence queries and reports

## Usage Examples

### Customer Analysis
```sql
-- Customer segmentation analysis
SELECT 
    rfm_segment,
    age_group,
    value_segment,
    COUNT(*) as customer_count,
    AVG(total_spent) as avg_spending
FROM dim_customers
WHERE is_current = true
GROUP BY rfm_segment, age_group, value_segment
ORDER BY avg_spending DESC;
```

### Product Performance
```sql
-- Product performance by category
SELECT 
    category,
    product_type,
    COUNT(*) as product_count,
    SUM(total_revenue) as total_revenue,
    AVG(performance_score) as avg_performance
FROM dim_products
GROUP BY category, product_type
ORDER BY total_revenue DESC;
```

### Store Analysis
```sql
-- Store performance by geographic area
SELECT 
    state,
    store_area_category,
    COUNT(*) as store_count,
    AVG(performance_score) as avg_performance,
    SUM(total_revenue) as total_revenue
FROM dim_stores
GROUP BY state, store_area_category
ORDER BY total_revenue DESC;
```

### Time Intelligence
```sql
-- Monthly trend analysis
SELECT 
    year,
    month,
    month_name,
    COUNT(*) as days_in_month,
    SUM(CASE WHEN is_holiday THEN 1 ELSE 0 END) as holiday_count
FROM dim_time
WHERE year >= 2023
GROUP BY year, month, month_name
ORDER BY year, month;
```

## Testing Strategy

### Generic Tests
- **not_null**: Ensures required fields are populated
- **unique**: Prevents duplicate records
- **positive_values**: Validates numeric fields are positive
- **accepted_values**: Enforces business rules and classifications

### Custom Tests
- **SCD Type 2 Validation**: Ensures proper historical tracking
- **Date Range Validation**: Validates date fields are within expected ranges
- **Performance Score Validation**: Ensures scores are within valid ranges

## Performance Considerations

### Indexing Strategy
- **Primary Keys**: Surrogate keys for fast lookups
- **Business Keys**: For natural key joins
- **Common Filters**: Frequently used filter columns
- **Sort Keys**: For ordered queries

### Materialization
- **Tables**: All dimensions materialized as tables for optimal performance
- **Incremental**: Not applicable for dimensions (full refresh)
- **Clustering**: Optimized for common query patterns

### Query Optimization
- **Star Schema**: Optimized for dimensional queries
- **Denormalization**: Reduces joins for better performance
- **Pre-aggregation**: Includes calculated metrics to reduce runtime computation

## Business Metrics

### Customer Metrics
- Customer count by segment
- Average customer lifetime value
- Customer acquisition and retention rates
- RFM distribution analysis

### Product Metrics
- Product performance by category
- Revenue contribution by product
- Product popularity trends
- Seasonal product analysis

### Store Metrics
- Store performance comparison
- Geographic performance analysis
- Operational efficiency metrics
- Market penetration rates

### Time Metrics
- Seasonal trend analysis
- Holiday impact measurement
- Business day performance
- Period-over-period growth

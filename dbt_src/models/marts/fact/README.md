# Fact Tables (marts/fact)

## Overview

The fact layer contains the core fact tables that form the heart of our dimensional data model. These tables store the measurable business events and metrics that can be analyzed across various dimensions to provide actionable business insights.

## Purpose

- **Dimensional Analysis**: Enable complex analytical queries across multiple dimensions
- **Business Intelligence**: Provide comprehensive metrics for reporting and dashboards
- **Performance Optimization**: Optimize query performance with incremental processing and partitioning
- **Data Integrity**: Ensure referential integrity with proper foreign key relationships
- **Scalability**: Handle large volumes of transactional data efficiently

## Fact Tables

### 1. fact_sales
**Purpose**: Main sales fact table with comprehensive sales metrics and dimension keys.

**Key Features**:
- **Granular Sales Data**: Individual line-item sales with quantity, price, and revenue metrics
- **Multi-Dimensional Analysis**: Links to all major dimensions (customer, store, product, time, payment, voucher)
- **Incremental Processing**: Optimized for daily incremental updates
- **Partitioning**: Monthly partitioning for optimal query performance
- **Rich Context**: Includes customer preferences, store attributes, and temporal patterns

**Business Value**:
- Sales performance analysis by any dimension combination
- Product performance tracking and optimization
- Customer behavior analysis and segmentation
- Store performance comparison and optimization
- Temporal trend analysis and forecasting

### 2. fact_customer_behavior
**Purpose**: Customer behavior fact table with behavioral metrics and interactions.

**Key Features**:
- **Behavioral Tracking**: Daily customer activity and engagement metrics
- **RFM Analysis**: Recency, Frequency, Monetary segmentation data
- **Lifecycle Management**: Customer lifecycle stage and health indicators
- **Preference Analysis**: Product, price, schedule, and discount preferences
- **Engagement Scoring**: Customer engagement and health scores

**Business Value**:
- Customer lifecycle management and retention strategies
- Behavioral segmentation for targeted marketing
- Customer health monitoring and intervention
- Preference-based product recommendations
- Customer lifetime value analysis

### 3. fact_store_performance
**Purpose**: Store performance fact table with operational metrics and insights.

**Key Features**:
- **Operational Metrics**: Revenue, transactions, customer count, and efficiency metrics
- **Geographic Analysis**: Store performance by location and area classification
- **Payment Analysis**: Breakdown by payment methods and channels
- **Product Mix**: Performance by product categories and types
- **Temporal Patterns**: Performance by time periods and business days

**Business Value**:
- Store performance comparison and benchmarking
- Geographic expansion analysis and site selection
- Operational efficiency optimization
- Payment method optimization and cost analysis
- Product mix optimization and inventory planning

### 4. fact_product_performance
**Purpose**: Product performance fact table with sales metrics and analysis.

**Key Features**:
- **Sales Metrics**: Quantity sold, revenue, and performance indicators
- **Customer Reach**: Unique customers and stores reached
- **Performance Segmentation**: Revenue, volume, customer, and distribution segments
- **Category Context**: Performance ranking within categories and price tiers
- **Seasonal Analysis**: Performance patterns for seasonal vs. regular products

**Business Value**:
- Product performance optimization and portfolio management
- Inventory planning and demand forecasting
- Pricing strategy development and optimization
- Category performance analysis and optimization
- Seasonal product planning and marketing

### 5. fact_campaign_performance
**Purpose**: Campaign performance fact table with voucher and marketing metrics.

**Key Features**:
- **Campaign Tracking**: Daily voucher redemption and performance metrics
- **ROI Analysis**: Return on investment calculations and effectiveness measures
- **Customer Reach**: Unique customers and stores reached by campaigns
- **Temporal Analysis**: Performance by holidays, weekends, and business days
- **Status Tracking**: Campaign status and lifecycle management

**Business Value**:
- Campaign effectiveness analysis and optimization
- Marketing budget allocation and ROI optimization
- Customer acquisition and retention strategies
- Seasonal campaign planning and execution
- Discount strategy development and optimization

## Key Design Principles

### 1. Star Schema Design
- **Central Fact Tables**: Each fact table serves as the center of a star schema
- **Dimension Keys**: Proper foreign key relationships to dimension tables
- **Denormalization**: Reduces joins for optimal query performance
- **Surrogate Keys**: Ensures stability and performance

### 2. Incremental Processing
- **Daily Increments**: All fact tables support incremental processing
- **Partitioning**: Monthly partitioning for optimal storage and query performance
- **Efficient Updates**: Only process new or changed data
- **Performance Optimization**: Minimizes processing time and resource usage

### 3. Data Quality
- **Referential Integrity**: Foreign key relationships ensure data consistency
- **Business Rules**: Enforced through accepted_values tests
- **Data Validation**: Comprehensive testing and validation
- **Accuracy Flags**: Data quality indicators for monitoring

### 4. Performance Optimization
- **Strategic Indexing**: Indexes on key columns for fast lookups
- **Partitioning Strategy**: Monthly partitioning for large fact tables
- **Clustering**: Optimized for common query patterns
- **Materialization**: Tables for optimal query performance

## Dependencies

### Upstream Dependencies
- **staging/**: All staging models provide base data
- **intermediate/**: Enriched data and business logic
- **marts/dim/**: All dimension tables for foreign key relationships

### Downstream Dependencies
- **analyses/**: Business intelligence queries and reports
- **dashboards/**: Visualization and reporting tools
- **data_marts/**: Subject-specific data marts (planned)

## Usage Examples

### Sales Analysis
```sql
-- Sales performance by customer segment and product category
SELECT 
    dc.rfm_segment,
    dp.category,
    dt.month_name,
    COUNT(*) as sales_count,
    SUM(fs.quantity) as total_quantity,
    SUM(fs.final_amount) as total_revenue,
    AVG(fs.final_amount) as avg_transaction_value
FROM fact_sales fs
JOIN dim_customers dc ON fs.customer_key = dc.customer_key
JOIN dim_products dp ON fs.product_key = dp.product_key
JOIN dim_time dt ON fs.time_key = dt.time_key
WHERE fs.sale_date >= '2023-01-01'
GROUP BY dc.rfm_segment, dp.category, dt.month_name
ORDER BY total_revenue DESC;
```

### Customer Behavior Analysis
```sql
-- Customer engagement by age group and activity status
SELECT 
    fcb.age_group,
    fcb.activity_status,
    fcb.engagement_level,
    COUNT(*) as customer_count,
    AVG(fcb.total_spent) as avg_lifetime_value,
    AVG(fcb.engagement_score) as avg_engagement_score
FROM fact_customer_behavior fcb
WHERE fcb.behavior_date >= '2023-01-01'
GROUP BY fcb.age_group, fcb.activity_status, fcb.engagement_level
ORDER BY avg_lifetime_value DESC;
```

### Store Performance Analysis
```sql
-- Store performance by geographic area and performance level
SELECT 
    fsp.state,
    fsp.store_area_category,
    fsp.performance_level,
    COUNT(*) as store_count,
    AVG(fsp.total_revenue) as avg_revenue,
    AVG(fsp.performance_score) as avg_performance_score,
    SUM(fsp.unique_customers) as total_customers
FROM fact_store_performance fsp
WHERE fsp.performance_date >= '2023-01-01'
GROUP BY fsp.state, fsp.store_area_category, fsp.performance_level
ORDER BY avg_revenue DESC;
```

### Product Performance Analysis
```sql
-- Product performance by category and performance level
SELECT 
    fpp.category,
    fpp.performance_level,
    fpp.revenue_level,
    COUNT(*) as product_count,
    SUM(fpp.total_revenue) as total_revenue,
    AVG(fpp.performance_score) as avg_performance_score,
    SUM(fpp.unique_customers) as total_customers
FROM fact_product_performance fpp
WHERE fpp.performance_date >= '2023-01-01'
GROUP BY fpp.category, fpp.performance_level, fpp.revenue_level
ORDER BY total_revenue DESC;
```

### Campaign Performance Analysis
```sql
-- Campaign performance by ROI level and temporal performance
SELECT 
    fcp.roi_level,
    fcp.temporal_performance_type,
    COUNT(*) as campaign_count,
    SUM(fcp.total_revenue_with_voucher) as total_revenue,
    SUM(fcp.total_discount_given) as total_discount,
    AVG(fcp.campaign_roi) as avg_roi,
    SUM(fcp.unique_customers) as total_customers
FROM fact_campaign_performance fcp
WHERE fcp.performance_date >= '2023-01-01'
GROUP BY fcp.roi_level, fcp.temporal_performance_type
ORDER BY avg_roi DESC;
```

## Testing Strategy

### Generic Tests
- **not_null**: Ensures required fields are populated
- **unique**: Prevents duplicate records
- **positive_values**: Validates numeric fields are positive
- **accepted_values**: Enforces business rules and classifications
- **relationships**: Ensures referential integrity with dimension tables

### Custom Tests
- **Incremental Logic**: Validates incremental processing logic
- **Date Range Validation**: Ensures dates are within expected ranges
- **Performance Score Validation**: Ensures scores are within valid ranges
- **Business Logic Validation**: Validates calculated metrics and indicators

## Performance Considerations

### Incremental Processing
- **Daily Updates**: Process only new or changed data
- **Efficient Filtering**: Use date-based filtering for incremental logic
- **Partition Pruning**: Leverage partitioning for optimal performance
- **Parallel Processing**: Enable parallel execution for faster processing

### Query Optimization
- **Star Schema**: Optimized for dimensional queries
- **Indexing Strategy**: Strategic indexes on key columns
- **Partitioning**: Monthly partitioning for large fact tables
- **Clustering**: Optimized for common query patterns

### Storage Optimization
- **Compression**: Data compression for storage efficiency
- **Partitioning**: Logical partitioning for better management
- **Archiving**: Historical data archiving strategies
- **Cleanup**: Regular cleanup of obsolete data

## Business Metrics

### Sales Metrics
- Revenue by customer, store, product, time period
- Transaction volume and average transaction value
- Product performance and category analysis
- Geographic performance and market penetration

### Customer Metrics
- Customer lifetime value and retention rates
- Behavioral segmentation and engagement scores
- RFM analysis and customer health indicators
- Preference analysis and recommendation engines

### Store Metrics
- Store performance comparison and benchmarking
- Operational efficiency and cost analysis
- Geographic performance and expansion analysis
- Payment method optimization and cost reduction

### Product Metrics
- Product performance and portfolio optimization
- Inventory planning and demand forecasting
- Pricing strategy and margin analysis
- Category performance and seasonal analysis

### Campaign Metrics
- Campaign effectiveness and ROI analysis
- Customer acquisition and retention impact
- Marketing budget allocation and optimization
- Seasonal campaign performance and planning

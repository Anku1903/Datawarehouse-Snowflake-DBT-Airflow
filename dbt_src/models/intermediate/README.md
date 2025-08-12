# Intermediate Models

This folder contains the intermediate models for the Coffee Shop Data Warehouse. Intermediate models serve as the business logic layer, combining data from multiple staging models and applying complex business rules and analytics.

## Purpose

Intermediate models perform the following functions:
- **Data Enrichment**: Combine multiple staging models with dimensional attributes
- **Business Logic**: Apply complex business rules and calculations
- **Analytics Preparation**: Create aggregated metrics and KPIs
- **Segmentation**: Implement customer, store, and product segmentation
- **Performance Scoring**: Calculate engagement and health scores
- **Time Intelligence**: Provide comprehensive time dimension with business context

## Models Overview

### Core Analytics Models
- **`int_transactions_enriched`**: Enriched transaction data with all dimensional attributes and business classifications
- **`int_customer_behavior`**: Customer behavior analytics with RFM segmentation and behavioral patterns
- **`int_store_performance`**: Store performance analytics with comprehensive metrics and segmentation
- **`int_product_analytics`**: Product performance analytics with market share and behavioral insights
- **`int_time_dimension`**: Comprehensive time dimension with business-relevant attributes and Malaysian context

## Key Features

### Advanced Business Logic
- **RFM Segmentation**: Recency, Frequency, Monetary customer segmentation
- **Performance Scoring**: 0-100 scores for engagement, health, and performance
- **Behavioral Patterns**: Time preferences, product preferences, payment patterns
- **Market Share Analysis**: Category and price tier market share calculations
- **Efficiency Metrics**: Revenue and transaction efficiency ratios

### Customer Analytics
- **Customer Lifecycle**: First visit, last visit, lifetime value calculations
- **Behavioral Segmentation**: Coffee enthusiasts, premium buyers, discount seekers
- **Engagement Scoring**: Multi-factor engagement and health scores
- **Preference Analysis**: Product, price, time, and payment preferences

### Store Analytics
- **Performance Metrics**: Daily averages, revenue per transaction, customer retention
- **Geographic Analysis**: Store area categories, state performance
- **Operational Efficiency**: Peak performance tracking, efficiency ratios
- **Customer Mix**: Member vs non-member transaction analysis

### Product Analytics
- **Performance Tracking**: Daily averages, revenue per unit, customer penetration
- **Market Share**: Category and price tier market share analysis
- **Behavioral Insights**: Time preferences, basket analysis, payment patterns
- **Lifecycle Analysis**: Product lifecycle days, health status tracking

### Time Intelligence
- **Comprehensive Date Spine**: 3-year date range (2023-2025)
- **Malaysian Context**: Local holidays, promotional periods, academic calendar
- **Business Periods**: Fiscal years, business seasons, weather patterns
- **Special Days**: Holiday and promotional period indicators

## Business Metrics

### Customer Metrics
- Customer Lifetime Value (CLV)
- Customer Acquisition Cost (CAC)
- Customer Retention Rate
- Average Order Value (AOV)
- Purchase Frequency
- Engagement Score
- Health Score

### Store Metrics
- Daily Average Revenue
- Daily Average Transactions
- Customer Retention Rate
- Member Transaction Percentage
- Digital Payment Percentage
- Performance Score
- Efficiency Ratio

### Product Metrics
- Daily Average Quantity Sold
- Daily Average Revenue
- Customer Penetration Rate
- Store Penetration Rate
- Market Share (Category & Price Tier)
- Performance Score
- Price Volatility

### Time Metrics
- Business Day Indicators
- Holiday and Promotional Periods
- Seasonal Classifications
- Fiscal Periods
- Academic Calendar

## Segmentation Frameworks

### Customer Segmentation
- **RFM Segments**: Champions, Loyal Customers, Recent Customers, Promising, At Risk, Churned
- **Value Segments**: VIP, High Value, Medium Value, Low Value
- **Behavioral Segments**: Coffee Enthusiast, Premium Buyer, Weekend Customer, Discount Seeker

### Store Segmentation
- **Revenue Segments**: High Revenue, Medium Revenue, Low Revenue
- **Volume Segments**: High Volume, Medium Volume, Low Volume
- **Customer Segments**: Member Focused, Balanced, Non-Member Focused
- **Efficiency Segments**: High Efficiency, Medium Efficiency, Low Efficiency

### Product Segmentation
- **Revenue Segments**: High Revenue, Medium Revenue, Low Revenue
- **Volume Segments**: High Volume, Medium Volume, Low Volume
- **Customer Segments**: Member Preferred, Balanced, Non-Member Preferred
- **Time Segments**: Morning Product, Weekend Product, All Day Product

## Usage

These intermediate models serve as the foundation for:
- **Dimension Tables**: SCD Type 2 tracking with historical changes
- **Fact Tables**: Transaction analysis with dimensional keys
- **Core Models**: Advanced analytics and reporting
- **Business Intelligence**: Dashboard and report development

## Dependencies

- Staging models from `models/staging/`
- Custom generic tests in `tests/generic/`
- Environment variables for database configuration

## Performance Considerations

- **Materialization**: All models are materialized as tables for performance
- **Incremental Processing**: Designed to support incremental updates
- **Partitioning**: Optimized for date-based partitioning
- **Clustering**: Structured for efficient query performance

## Testing Strategy

All intermediate models include comprehensive testing:
- **Generic Tests**: Not null, unique, positive values, accepted values
- **Business Logic Tests**: Segmentation validation, score range validation
- **Data Quality Tests**: Relationship integrity, calculation accuracy

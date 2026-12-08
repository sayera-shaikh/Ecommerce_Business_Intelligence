# E-Commerce Business Intelligence Dashboard

An end-to-end e-commerce analytics project built with the **Olist Brazilian E-Commerce dataset**. The project combines Python-based data preparation and exploratory analysis, SQL business queries, and an interactive Power BI dashboard.

## Project objectives
- Understand overall e-commerce business performance.
- Analyze sales, orders, product categories, payment methods, customers, reviews, and delivery.
- Explore monthly and quarterly business trends.
- Present key metrics and findings in an interactive dashboard.

## Tools and technologies
- **Python:** Pandas, NumPy, Matplotlib, Seaborn, scikit-learn
- **SQL:** data loading support, data quality checks, joins, aggregations, and business analysis
- **Power BI:** interactive reports, KPI cards, charts, slicers, and geographic visualization

## Repository structure
```text
Ecommerce_Business_Intelligence/
├── images/
│   ├── 01_Business_Overview.png
│   ├── 02_Sales_Performance.png
│   └── 03_Time_Series_Analysis.png
├── notebooks/
│   └── 01_Data_Loading_and_Profiling.ipynb
├── powerbi/
│   └── Ecommerce_Business_Intelligence.pbix
├── sql/
│   └── Ecommerce_Analytics_SQL_Analysis.sql
└── README.md
```

## Power BI dashboard pages

### 1. Business Overview
Provides a high-level view of key performance indicators, customer segments, review scores, order status, average customer spending, and the top product categories by revenue.

![Business Overview](images/01_Business_Overview.png)

### 2. Sales Performance
Explores freight cost by product category, payment value by payment method, state-wise revenue, and product-category sales contribution. Includes a customer-state slicer.

![Sales Performance](images/02_Sales_Performance.png)

### 3. Time Series Analysis
Shows revenue trends, average delivery days, monthly cancelled orders, and quarterly order volumes.

![Time Series Analysis](images/03_Time_Series_Analysis.png)

## Python analysis
The notebook covers data loading and profiling across the Olist datasets, data quality checks, cleaning and preparation, exploratory analysis, customer RFM/segmentation analysis, and business-focused analysis. Dataset files are not included in this repository; place the downloaded CSV files in the expected `data/raw/` folder and update the notebook's `data_path` if your local folder differs.

## SQL analysis
The SQL script contains table setup/loading examples, validation checks, and business queries for monthly sales, product categories, customers, payment methods, order status, reviews, delivery performance, and state-level performance.

**Important:** Update each `LOAD DATA LOCAL INFILE` path to the location of your cleaned CSV files before running the script. Create/select the `ecommerce_analytics` database and create the required tables first. Some SQL statements depend on the corresponding cleaned CSV files being available locally.

## Dataset
This project uses the public **Brazilian E-Commerce Public Dataset by Olist**. Download it from Kaggle:
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The original dataset is not bundled here. Please follow the dataset provider's terms when downloading and using it.

## How to view the Power BI report
1. Download `powerbi/Ecommerce_Business_Intelligence.pbix`.
2. Open it in Microsoft Power BI Desktop.
3. If Power BI asks for data-source credentials or file paths, reconnect the report to the dataset files on your machine.

## Notes
- The repository intentionally excludes raw customer-level data and machine-specific file paths.
- KPI values and visual results are based on the dataset and report version used when the dashboard was built.
- Revenue calculations may differ by analysis depending on whether freight charges are included. Check the relevant SQL query definition before comparing values across visuals.

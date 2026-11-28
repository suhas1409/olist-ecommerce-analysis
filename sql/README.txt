SQL scripts for the Olist e-commerce project (MySQL 8.0)

How to use
- Run the scripts in number order, one file per MySQL Workbench tab.
- In 01_load_data.sql, change the file paths to the folder where you saved the Kaggle CSV files.
- Every analysis file has its results as comments next to each query.

What each group does
- 00 to 05: setup, loading, cleaning and validation. Run these once.
- 06 to 14: analysis queries (revenue, categories, states, repeat customers, delivery, reviews, RFM segments, cohort retention, revenue concentration).
- 15 to 23: views and tables that feed the Power BI dashboard.

Which view definitions replace earlier ones
- 15  vw_fact_sales (first version)
- 16  vw_dim_customer, vw_dim_product, vw_dim_seller (first versions)
- 17  geo_clean (table)
- 18  vw_customer_rfm
- 19  vw_dim_customer (adds zip prefix and RFM segment); replaces the customer view in 16
- 20  vw_fact_sales (adds review_score); replaces the view in 15
- 21  vw_dim_customer (adds frequency, monetary, spend_decile); replaces the view in 19. Needs 18.
- 22  vw_cohort_retention
- 23  vw_fact_sales (adds promised_days); replaces the view in 20. This is the final fact view.

Every view uses CREATE OR REPLACE VIEW, so those files are safe to run again.
Scripts 01 and 04 change data and are meant to be run once. Their risky lines are commented out.
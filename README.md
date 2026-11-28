# Olist E-commerce Analysis

An end-to-end e-commerce analytics project using **MySQL 8.0** and
**Power BI** to understand revenue drivers, customer retention, product
performance, regional sales, and delivery experience.

> **Business question:** Which customers, products, and regions drive
> revenue, and where are we losing customers?

I analysed approximately 100K orders from the Olist Brazilian E-Commerce
Public Dataset using SQL (CTEs, joins, window functions, views, and
indexes), then modelled the data into a star schema for a three-page
Power BI dashboard.

## Power BI dashboard

The dashboard contains three pages: Overview, Customers, and Delivery.
The SQL fact view reconciles to **96,478 delivered orders** and
**R\$13,221,498.11 in delivered item revenue**.

---

Overview Customers Delivery

---

![Overview                             ![Customers                             ![Delivery
  dashboard](screenshots/overview.png)   dashboard](screenshots/customers.png)   dashboard](screenshots/delivery.png)

---

- **Power BI file:** `powerbi/olist_dashboard.pbix`
- **Dashboard PDF:** `powerbi/olist_dashboard.pdf`

## Dataset

- **Source:** [Olist Brazilian E-Commerce Public Dataset]
  (https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle
- **Source files:** 9 CSV files
- **Dataset period:** 4 September 2016 to 17 October 2018
- **Trend analysis period:** January 2017 to August 2018, using the full months available
- **Currency:** Brazilian real (BRL)
- **Revenue definition:** Sum of item price for delivered orders; freight is excluded
- **Tools:** MySQL 8.0, MySQL Workbench, Power BI, Power Query, and DAX

## Key findings

---

Business question Finding

---

Revenue trend Delivered item revenue was
**R\$13.22M**. Monthly revenue grew
through 2017, peaked at **R\$987.8K
in November 2017**, then generally
ranged from approximately R\$830K
to R\$980K per month in 2018.

Products The top 15 product categories
contribute 76% of revenue.
`health_beauty` is the leading
category at 9.3%.

Regions São Paulo contributes 38.3% of
revenue; the top three states (SP,
RJ, and MG) contribute 63.3%.

Repeat purchase Only **3.0%** of 93,358 customers
placed more than one order.

Retention Approximately 0.5% of new customers
purchased again after one month,
and approximately 0.2% after six
months.

Delivery Average delivery time was **12.5
days**, compared with **24.4
promised days**. **8.1%** of orders
were delivered late.

Reviews Late orders received an average
review score of **2.57**, compared
with **4.29** for on-time orders.
Late orders represented 8% of
orders but 33.8% of low-rated
orders (4,136 of 12,236).

Customer segments The **Lapsed Big Spenders** segment
contains 20,735 customers and
accounts for 42% of revenue.

Revenue concentration The top 10% of customers generate
41% of revenue; the top 20%
generate 57%.

---

### Business recommendation

The low repeat-purchase rate suggests that customer acquisition is
important to growth, while customer retention is a major opportunity. A
win-back campaign focused on lapsed high-value customers, combined with
efforts to reduce late deliveries, could help improve customer value and
experience.

## Data cleaning and preparation

---

Data issue Action taken

---

GUI import loaded only part of some Switched to
files (including products and `LOAD DATA LOCAL INFILE` for
reviews) and was very slow on the faster, complete imports
geolocation file

Blank cells in numeric and date Converted blanks to `NULL`
columns

ID columns were imported as `TEXT` Changed relevant ID columns to
`VARCHAR(50)` and added 14 indexes
on join columns

Dates were stored as text Converted six date columns to
`DATETIME`; blank values became
`NULL`

A hidden BOM character in a CSV Renamed the affected column
header interfered with a join

Product categories were missing Added two missing translations;
from the translation table products without a category were
grouped as `unknown`

775 orders had no order items Checked their statuses: 603
unavailable, 164 canceled, and 8
other; none were delivered

Eight delivered orders had no Excluded them from delivery-time
delivery date metrics

278 customer records had no Excluded them from the map; revenue
matching ZIP prefix totals were unaffected

---

The final fact view returns **96,478 delivered orders** and
**R\$13,221,498.11** in item revenue, matching the corresponding SQL
analysis.

## Data model

The SQL views prepare the data for a star-schema model in Power BI.

---

View / table Grain Key fields

---

`vw_fact_sales` One row per order item `order_id`,
`order_date`,
`customer_unique_id`,
`product_id`,
`seller_id`, `price`,
`freight_value`,
`delivery_days`,
`is_late`

`vw_dim_customer` One row per customer `customer_unique_id`,
city, state, ZIP
prefix, RFM segment

`vw_dim_product` One row per product `product_id`, English
product category

`vw_dim_seller` One row per seller `seller_id`, city,
state

`geo_clean` One row per ZIP prefix `zip_prefix`, latitude,
longitude

---

The geolocation data was reduced from approximately 1,000,163 raw rows
to 19,015 cleaned ZIP-prefix records.

A date table was created in Power BI. Customer counts use
`customer_unique_id`, because `customer_id` can change between orders
placed by the same customer.

## Repository structure

```text
olist-ecommerce-analysis/
├── sql/                       # SQL scripts, numbered 00–23
├── powerbi/
│   ├── olist_dashboard.pbix
│   └── olist_dashboard.pdf    # optional, if included
├── screenshots/
│   ├── overview.png
│   ├── customers.png
│   └── delivery.png
└── README.md
```

Run the SQL scripts in numerical order. Scripts 00--04 cover initial
setup and data preparation. The raw CSV files are not included; download
them from the Kaggle source linked above.

## Limitations

- The dataset covers approximately two years. Customers acquired near
  the end of the period had less time to make another purchase, so the
  observed repeat-purchase rate may understate their eventual repeat
  behaviour.
- Late delivery is associated with lower review scores, but this
  analysis does not establish that late delivery caused the lower
  scores.
- RFM segment thresholds are relative to this dataset and should not
  be treated as universal business thresholds.
- Revenue is attributed using the customer's state and excludes
  freight charges.
- Dashboard totals cover September 2016 to August 2018. The Year
  slicer offers 2017 and 2018 because 2016 contains only 267 orders.
- Review-based analysis uses the 95,824 delivered orders that have
  both a review and a delivery date.
- The buy-again chart covers customers whose first order was between
  January 2017 and February 2018. It does not respond to the dashboard
  slicers.
- Cohort groups are small (1--40 customers), so differences between
  individual cohorts should be interpreted cautiously.

## Data source and licence

The data comes from the [Olist Brazilian E-Commerce Public Dataset on
Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
Review the dataset page and its licence terms before reusing the data.
Raw CSV files are not included in this repository.

## Author

**Suhas Bhavsar**

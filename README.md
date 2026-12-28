# E-Commerce Profitability & Discount Impact Analysis

An end-to-end retail data analysis project using **Python (Pandas)**, **MySQL**, and **Power BI Desktop** to diagnose profitability leakage, quantify the impact of discounting on margins, and deliver actionable pricing recommendations for leadership.

<img width="655" height="711" alt="dashboard_preview" src="https://github.com/user-attachments/assets/07cb9ba4-9a60-4436-b706-4008acc1cef7" />

## Project Overview

Despite generating **\$2.30M** in total sales and **\$286.2K** in net profit (**12.47%** overall margin), nearly **1 in 5 transactions (18.73%)** loses money. This project audits the raw retail transaction data, cleans and standardizes it in Python, runs structured root-cause queries in MySQL, and surfaces the findings in a one-page interactive Power BI executive dashboard.

**Core Finding:** Uncontrolled discounting above **20%** is the primary driver of profitability leakage, wiping out **\$135,357.76** in profit across just **1,391** line items.

## Tech Stack & Repository Structure

- **Data Audit & Cleaning:** Python 3, Pandas
- **Database & Root-Cause Analysis:** MySQL, MySQL Workbench
- **BI & Visualization:** Power BI Desktop (Power Query, DAX, Conditional Formatting)

```text
ecommerce-profitability-analysis/
├── README.md
├── data/
│   ├── raw/SampleSuperstore.csv
│   └── clean/superstore_clean.csv
├── notebooks/
│   └── 01_audit_and_clean.py
├── sql/
│   └── 02_root_cause_analysis.sql
└── powerbi/
    ├── superstore_profit_dashboard.pbix
    └── dashboard_preview.png
```

## 1. Raw Data & Initial Audit (What We Had)

The starting file (`SampleSuperstore.csv`) contains **9,994** transaction line items across **13** columns:

`Ship Mode`, `Segment`, `Country`, `City`, `State`, `Postal Code`, `Region`, `Category`, `Sub-Category`, `Sales`, `Quantity`, `Discount`, `Profit`

**Key Audit Findings:**
- **Missing Values:** `0` nulls across all 13 columns.
- **Exact Duplicates:** `17` fully duplicated rows inflating aggregate sales and profit totals.
- **Data Type Risk:** `Postal Code` is stored as numeric values, which strips leading zeros on East Coast ZIP codes unless forced to text.
- **Schema Scope:** Because this 13-column version excludes order dates and order IDs, analysis focuses on line-item profitability, discount tiers, product mix, and geographic performance rather than time-series trends.

## 2. Data Cleaning & Feature Engineering (Python)

In `notebooks/01_audit_and_clean.py`, the raw CSV was cleaned and prepared for SQL and BI reporting:

1. **Safe Ingestion:** Loaded `SampleSuperstore.csv` with `encoding="latin1"` and `dtype={"Postal Code": str}` to preserve leading zeros.
2. **Deduplication:** Removed all `17` exact duplicate rows, reducing the dataset from `9,994` to `9,977` verified line items.
3. **Feature Engineering (13 → 17 Columns):**
   - `line_id`: Surrogate unique row identifier for SQL primary-key integrity.
   - `profit_margin_pct`: Line-level profit margin (`Profit / Sales * 100`).
   - `is_loss`: Binary indicator (`1` if `Profit < 0`, else `0`) to track loss frequency.
   - `discount_bucket`: Business-friendly discount tiers (`0% (No Discount)`, `1-20%`, `21-40%`, `>40% (Heavy)`).
4. **Export:** Saved the cleaned table to `data/clean/superstore_clean.csv` and printed control totals for downstream verification.

## 3. Cross-Tool Reconciliation (Python → MySQL → Power BI)

Before drawing conclusions, every headline metric was reconciled across all three tools to ensure zero import errors, truncation, or aggregation drift:

| Control Metric | Python (Pandas) | MySQL (`superstore_clean`) | Power BI (DAX) |
| :--- | ---: | ---: | ---: |
| Clean Row Count | 9,977 | 9,977 | 9,977 |
| Total Sales | \$2,296,195.59 | \$2,296,195.59 | \$2.3M |
| Total Profit | \$286,241.42 | \$286,241.42 | \$286K |
| Overall Profit Margin % | 12.47% | 12.47% | 12.5% |
| Loss-Making Rows | 1,869 (18.73%) | 1,869 (18.73%) | 18.73% |

## 4. Root-Cause Analysis (MySQL)

The cleaned CSV was imported into MySQL (`ecommerce_project.superstore_clean`) and analyzed via four structured queries in `sql/02_root_cause_analysis.sql`.

### Finding 1: The 20% Discount Cliff
Orders at `0%` discount earn a healthy **29.51%** margin with zero losses, and `1-20%` discounts remain profitable (**11.90%** margin). Crossing the **20%** threshold causes immediate margin collapse, generating **-\$135,357.76** in combined losses:

| Discount Bucket | Rows | Total Sales | Total Profit | Profit Margin % | Loss Row % |
| :--- | ---: | ---: | ---: | ---: | ---: |
| 0% (No Discount) | 4,787 | \$1,087,277.56 | \$320,844.41 | +29.51% | 0.0% |
| 1-20% | 3,799 | \$846,432.82 | \$100,754.78 | +11.90% | 13.8% |
| 21-40% | 459 | \$233,856.53 | -\$35,805.41 | -15.31% | 90.2% |
| >40% (Heavy) | 932 | \$128,628.69 | -\$99,552.35 | -77.40% | 100.0% |

### Finding 2: Furniture Sub-Categories Lead Product Losses
Out of 17 sub-categories, only three are net unprofitable—led overwhelmingly by Furniture (**Tables** and **Bookcases**):

| Category | Sub-Category | Rows | Total Sales | Total Profit | Profit Margin % | Avg Discount |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| Furniture | Tables | 319 | \$206,965.53 | -\$17,725.48 | -8.56% | 26.1% |
| Furniture | Bookcases | 228 | \$114,880.00 | -\$3,472.56 | -3.02% | 21.1% |
| Office Supplies | Supplies | 190 | \$46,673.54 | -\$1,189.10 | -2.55% | 7.7% |

### Finding 3: Five States Drive \$78.4K in Net Losses
Losses are heavily concentrated in five states where average discounts run between **28.4%** and **38.9%**:

| Rank | State | Region | Rows | Total Sales | Total Profit | Profit Margin % | Avg Discount |
| :---: | :--- | :--- | ---: | ---: | ---: | ---: | ---: |
| 1 | Texas | Central | 983 | \$170,124.54 | -\$25,750.98 | -15.14% | 37.1% |
| 2 | Ohio | East | 468 | \$77,976.76 | -\$16,959.32 | -21.75% | 32.5% |
| 3 | Pennsylvania | East | 586 | \$116,496.36 | -\$15,565.40 | -13.36% | 32.9% |
| 4 | Illinois | Central | 491 | \$80,162.54 | -\$12,601.65 | -15.72% | 38.9% |
| 5 | North Carolina | South | 249 | \$55,603.16 | -\$7,490.91 | -13.47% | 28.4% |

### Finding 4: Central × Furniture Is the Only Loss-Making Region-Category Pair
Cross-tabulating `Region × Category` confirms that **Central × Furniture** is the sole net-negative segment (**\$163,407.19** sales, **-\$2,906.15** profit, **-1.78%** margin, **29.8%** average discount), while **East × Furniture** is barely profitable (**1.47%** margin).

## 5. Interactive Power BI Dashboard

Built in `powerbi/superstore_profit_dashboard.pbix` as a single-page executive view:

- **Power Query Modeling:** Preserved `Postal Code` as Text and added a numeric `discount_sort` conditional column (`1` to `4`) using **Sort by Column** so `discount_bucket` displays in logical ascending order rather than alphabetically.
- **Core DAX Measures:**
  ```dax
  Total Sales = SUM(superstore_clean[Sales])
  Total Profit = SUM(superstore_clean[Profit])
  Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)
  Loss Row % = DIVIDE(SUM(superstore_clean[is_loss]), COUNTROWS(superstore_clean), 0)
  Avg Discount % = AVERAGE(superstore_clean[Discount])
  ```
- **Visual Design:**
  - **Top Banner:** Interactive dropdown slicers for `Region`, `Category`, and `Segment`.
  - **KPI Strip:** Four executive cards (`Total Sales`, `Total Profit`, `Profit Margin %`, `Loss Row %`).
  - **Four Action-Title Visuals:** Sub-Category profit bar chart, Discount Bucket column chart, Bottom-5 Loss States bar chart, and a Region × Category margin heatmap matrix—with consistent red/blue conditional formatting to isolate losses instantly.

## 6. Business Recommendations

1. **Implement a 20% Standard Discount Cap:** Require manager approval for any discount above 20%, prioritizing **Texas, Ohio, Pennsylvania, Illinois, and North Carolina** first. Even cutting `>20%` discount volume in half could recover **\$60K+** in annual profit.
2. **Audit Furniture Pricing & Promo Rules:** Revisit list pricing, shipping cost pass-through, and promotional stacking on **Tables** and **Bookcases**—especially in the **Central** region, where a 29.8% average discount turns \$163K in Furniture revenue into a net loss.

## 7. How to Reproduce Locally

1. **Clean the Data:** Run `python notebooks/01_audit_and_clean.py` to generate `data/clean/superstore_clean.csv` and verify control totals.
2. **Run SQL Analysis:** Import `data/clean/superstore_clean.csv` into MySQL (`ecommerce_project.superstore_clean`) and execute `sql/02_root_cause_analysis.sql`.
3. **Open the Dashboard:** Launch `powerbi/superstore_profit_dashboard.pbix` in Power BI Desktop and point the CSV source path to your local `superstore_clean.csv` if prompted.

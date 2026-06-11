# 📊 End-to-End Sales Analytics: Python ETL, PostgreSQL Database & Power BI Dashboard

An end-to-end data analytics project that integrates database engineering, advanced SQL business intelligence, and interactive reporting to analyze retail sales operations (9,900+ transactions). This project designs a normalized relational database schema, builds a Python-automated ETL pipeline, runs advanced queries to solve retail challenges, and deploys an executive-ready Power BI dashboard.

---

## 🏗️ Analytics Workflow & Architecture
```mermaid
graph LR
    A[Raw CSV Data] -->|Python ETL / Pandas / Psycopg2| B[(PostgreSQL Database)]
    B -->|Advanced SQL Queries| C[Business & Churn Insights]
    B -->|Direct Data Connection| D[Power BI Dashboard]
```

1. **Extraction & Transformation (Python):** Cleans headers, formats dates, and normalizes flat transaction records.
2. **Database Normalization (SQL):** Loads data into 5 relational tables (`regions`, `customers`, `products`, `orders`, `order_items`) to eliminate redundancy.
3. **Advanced Querying (SQL):** Implements window functions, CTEs, and conditional aggregation to uncover retail insights.
4. **Data Visualization (Power BI):** Visualizes performance, profit margins, and segment dynamics in an interactive dashboard.

---

## 📈 Key Business Insights & Analytical Discoveries

### 1. The Impact of Discounts on Profitability
* **The Insight:** A deep-dive query on discount brackets revealed that **High Discounts (>40%) result in immediate net losses**, with over **94% of transactions in this bracket being unprofitable**. 
* **Strategic Recommendation:** Recommend that the business set a hard discount cap of **20%** for standard retail sales to protect margins, reserving larger discounts exclusively for clear-out campaigns on slow-moving inventory.

### 2. Year-over-Year (YoY) Growth & Revenue Trends
* **The Insight:** Using SQL window functions (`LAG`), I calculated that while overall revenue grew consistently year-over-year, month-over-month (MoM) performance is highly seasonal, peaking sharply in **November and December** (Q4).
* **Strategic Recommendation:** Shift promotional budgets and warehouse stocking preparation to early Q3 to capitalize on Q4 demand spikes and avoid inventory stockouts.

### 3. Customer Churn & Retention Analytics
* **The Insight:** Isolated historical customer groups (e.g., customers who purchased in 2016 but had **zero activity in 2017**) to identify churn risk.
* **Strategic Recommendation:** The marketing team can use this list of churned customers to trigger targeted win-back email campaigns with custom, low-discount incentives.

### 4. Product Category Profitability Analysis
* **The Insight:** Although the **Furniture** category accounts for a significant portion of total revenue, it suffers from the lowest profit margins due to high shipping costs and heavy discounting. **Technology** and **Office Supplies** drive the highest net profits.
* **Strategic Recommendation:** Focus marketing campaigns on high-margin categories (Technology/Office Supplies) and review the shipping fee structure for bulky furniture items.

---

## 🛠️ Tools & Advanced Technical Competencies

### 1. Database Engineering (Python & SQL)
* **ETL Pipeline:** Built a Python script (`load_data.py`) using `pandas` and `psycopg2` to automate cleaning, data type casting, and table insertions.
* **Relational Schema Design:** Designed a normalized database layout, establishing primary/foreign keys and conflict handling (`ON CONFLICT DO NOTHING`) to ensure transactional integrity.

### 2. Advanced SQL Queries (PostgreSQL)
* **Window Functions:** Utilized `LAG()` and `LEAD()` to calculate MoM and YoY growth rates, and `RANK() OVER (ORDER BY SUM(sales) DESC)` to identify top customers.
* **Complex Aggregations:** Used conditional aggregation (`COUNT(*) FILTER (WHERE profit < 0)`) to isolate loss-making transactions.
* **Common Table Expressions (CTEs):** Structured multi-stage queries for complex customer retention tracking.

### 3. Data Visualization & Dashboard Design (Power BI)
* **Executive Dashboard:** Built an interactive dashboard (`sales_executive_dashboard.pbix`) with clear KPIs: Total Sales, Profit Margin, Quantities Sold, and Segment Performance.
* **Data Modeling:** Modeled table relationships and wrote custom DAX measures for profit margin tracking.

---

## 🧠 What I Learned (Data Analyst Competencies)
* **Data Pipeline Integrity:** Understood the importance of data validation at the ETL stage—handling null fields and formatting column names prevents database failures later.
* **Translating SQL to Strategy:** Learned how to turn SQL outputs (like growth metrics or churn lists) into concrete business recommendations for executive stakeholders.
* **Visualization Hierarchy:** Designed the Power BI dashboard layout starting with high-level summaries (KPIs) at the top, transitioning into trend overviews, and ending with detailed categorical tables.

---

## 🚀 How to Run & Explore
1. **Set up the Relational Database:**
   * Create a PostgreSQL database named `sales_analytics`.
   * Configure database credentials inside [load_data.py](load_data.py) and run it to perform ETL:
     ```bash
     python load_data.py
     ```
2. **Execute Business Queries:**
   * Open [sales_insights.sql](sales_insights.sql) in your SQL client (e.g., pgAdmin, DBeaver) and run the queries to view analytical findings.
3. **Open the Dashboard:**
   * Open [sales_executive_dashboard.pbix](sales_executive_dashboard.pbix) in **Power BI Desktop** to view the interactive visualizations.

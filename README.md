# Credit Card Customer Analytics Project  
## Python + SQL Server + Power BI | Customer Segmentation, Risk Analysis & Profitability Dashboard

## Project Overview

This project analyzes credit card customer behavior using Python, SQL Server, and Power BI.  
The goal was to convert raw customer-level credit card data into actionable business insights around customer segmentation, spending behavior, credit utilization, delinquency risk, revenue contribution, and profitability.

The analysis covers the complete data analytics workflow:

- Data cleaning and feature engineering using Python
- Advanced business analysis using SQL Server
- Interactive executive dashboard development using Power BI
- Customer segmentation, risk scoring, Pareto analysis, and profitability tracking

---

## Business Problem

A credit card business wants to understand:

- Which customer segments generate the highest revenue?
- Which card categories are most profitable?
- Which customers are high risk?
- How do utilization, delinquency, income, and spending behavior vary across segments?
- Which customer groups should be targeted for retention, upsell, or risk monitoring?

---

## Tools & Technologies Used

- Python  
- Pandas  
- NumPy  
- Matplotlib  
- Seaborn  
- SQL Server  
- T-SQL  
- Power BI  
- DAX  
- Power Query  
- Data Modeling  
- Data Visualization  

---

## Dataset Overview

The dataset contains customer-level credit card information including:

- Customer demographics
- Income group
- Age group
- Card category
- Credit limit
- Transaction amount
- Transaction volume
- Revolving balance
- Utilization ratio
- Delinquency status
- Satisfaction score
- Interest earned
- Annual fees
- Customer acquisition cost
- Expense type
- Payment method
- State and time-based fields

Total customers analyzed: **10.29K**

---

## Project Workflow

### 1. Data Cleaning & Feature Engineering in Python

The raw dataset was cleaned and prepared using Python.  
Key cleaning and transformation steps included:

- Checked missing values and data types
- Removed duplicate records
- Standardized categorical fields
- Created income groups
- Created age groups
- Created spend segments
- Created utilization risk categories
- Created high-risk customer flag
- Created customer satisfaction levels
- Engineered financial metrics such as:
  - Average amount per transaction
  - Available credit
  - Utilization percentage
  - Interest percentage in spending

---

### 2. Exploratory Data Analysis in Python

EDA was performed to understand customer behavior and financial patterns.

Key analysis areas:

- Transaction amount distribution
- Income group vs transaction amount
- Utilization risk vs spending
- Satisfaction level vs spending
- Monthly spending trend
- Income vs transaction amount
- Delinquency vs utilization ratio
- Age group spending behavior
- Expense category spending
- Payment method usage
- Correlation analysis
- Outlier detection using boxplots

---

## Python EDA Key Insights

- Customer spending is highly right-skewed, meaning a small group of customers contributes very high transaction value.
- Income alone does not strongly explain customer spending behavior.
- Mid-Age and Adult customers contribute the majority of total transaction value.
- Bills are one of the strongest expense categories, showing recurring payment behavior.
- Delinquency is not strongly explained by a single variable such as income or utilization ratio.
- High-value customers should be segmented separately for premium offers and retention strategies.

---

## 3. Advanced SQL Analysis

After Python cleaning and EDA, SQL Server was used to perform deeper business analysis.

### SQL Concepts Used

- GROUP BY
- CASE WHEN
- CTEs
- Window functions
- RANK()
- LAG()
- NTILE()
- Rolling averages
- Percentage contribution
- Pareto analysis
- Risk scoring
- Executive KPI calculation

---

## SQL Analysis Sections

### Section 1: Customer Segmentation & Behavior

This section analyzed customer distribution, spending behavior, card category preference, and monthly transaction trends.

Key insights:

- Adult and Mid-Age customers form the core customer base.
- High Spenders drive the largest share of total transaction value.
- Blue card customers dominate total spend due to the large customer base.
- Premium cards have lower penetration but show upsell potential.
- Monthly spending shows fluctuations, indicating seasonal behavior.

---

### Section 2: Risk & Delinquency Analysis

This section focused on customer risk profiling, delinquency rate, rolling delinquency trend, and risk segmentation.

Key insights:

- Overall delinquency rate is around **6.06%**.
- High-risk customers represent around **5.56%** of the portfolio.
- Average utilization is around **27.45%**.
- Around **84%** of customers fall under the Low Risk category.
- Customers with both high utilization and delinquency require immediate action.
- Rolling delinquency trend helps avoid overreacting to monthly spikes.

---

### Section 3: Revenue & Profitability Analysis

This section analyzed revenue contribution by income group and customer revenue concentration.

Key insights:

- Very High income customers contribute the largest revenue share.
- The top 10% of customers contribute around **26.6%** of total revenue.
- The top 30% of customers contribute more than **50%** of total revenue.
- Revenue follows a Pareto-like pattern, where a small group of customers drives a large share of revenue.

---

### Section 4: Executive Summary View

This section created a dashboard-style SQL summary by card category.

Key metrics included:

- Total customers
- Total revenue
- Estimated net profit
- Revenue share
- Average satisfaction score
- Average utilization
- Delinquency rate
- Total transaction spend
- Profitability rank

Note: Net profit is treated as an estimated profit proxy using interest earned plus annual fees minus customer acquisition cost.

---

## Power BI Dashboard

An interactive Power BI dashboard was created to present insights in a business-friendly format.

<img width="1362" height="711" alt="Screenshot (358)" src="https://github.com/user-attachments/assets/c29da59f-5c9c-4c38-892f-c4a360d548c0" />

<img width="1366" height="715" alt="Screenshot (359)" src="https://github.com/user-attachments/assets/85d32159-f0af-40dd-a189-2f7e13fdd7e1" />

<img width="1348" height="719" alt="Screenshot (360)" src="https://github.com/user-attachments/assets/8714a9cd-0363-4d46-a7bf-a35dffed7d37" />

<img width="1357" height="719" alt="Screenshot (361)" src="https://github.com/user-attachments/assets/5cfe1b1c-34f7-4e34-b846-e3001bfa2f68" />



### 1. Executive Overview Page

KPIs included:

- Total Customers: **10.29K**
- Revenue: **$11.0M**
- YTD Revenue: **$11.0M**
- Average Satisfaction Score: **3.19 / 5**
- Estimated Net Profit: **$9.99M**
- High Risk Customers: **572**

Visuals included:

- Revenue by card category
- Transaction amount by income group
- Month-over-month revenue trend
- Top revenue states
- Monthly revenue growth table

---

### 2. Customer Segmentation & Behavior Page

This page analyzed customer behavior by:

- Spend segment
- Age group
- Gender
- Income group
- Education level
- Expense type
- Payment method

Key insights:

- Top 25% spend tier contributes the largest share of transaction value.
- Mid-Age and Adult customers form the largest customer groups.
- Bills, entertainment, fuel, grocery, food, and travel are major spending categories.
- Very High income customers show strong average spend but lower utilization compared to some other groups.

---

### 3. Risk & Profitability Analysis Page

This page analyzed credit risk and profitability patterns.

Key metrics:

- Delinquency Rate: **6.06%**
- High Risk Customers: **5.56%**
- Average Utilization: **27.45%**

Risk categories:

- Low Risk: **84.01%**
- High Utilization: **9.93%**
- Delinquent Only: **5.57%**
- Critical Risk: small but high-priority segment

Key insights:

- Most customers are low risk.
- Customers with risk score 3 require immediate action.
- High-risk customers can be monitored using utilization, delinquency, and revolving balance.
- State-level delinquency analysis helps identify regional risk concentration.

---

## Business Recommendations

Based on the analysis, the business should:

1. Retain high-value customers through loyalty rewards and premium benefits.
2. Target high-value Blue card users for Silver, Gold, or Platinum upgrades.
3. Monitor customers with high utilization and delinquency using risk alerts.
4. Use bill-payment cashback and auto-pay campaigns to increase card usage.
5. Improve customer experience for premium cardholders to reduce churn risk.
6. Use rolling delinquency trends for better risk monitoring.
7. Focus on top revenue deciles because a small group of customers contributes a large share of revenue.

---

## Key Business Impact

This project helps the credit card business:

- Identify profitable customer segments
- Monitor high-risk customers
- Improve customer targeting
- Understand spending behavior
- Track revenue and profitability
- Support executive-level decision-making

---

## Project Skills Demonstrated

- End-to-end data analytics workflow
- Data cleaning with Python
- Feature engineering
- Exploratory data analysis
- SQL-based business analysis
- Customer segmentation
- Risk scoring
- Revenue analysis
- Pareto analysis
- Power BI dashboard design
- KPI reporting
- Business storytelling

---

## Final Conclusion

This project demonstrates how customer-level credit card data can be transformed into actionable business insights using Python, SQL Server, and Power BI.

The analysis shows that customer value is not driven by income alone. Spending behavior, utilization, delinquency, card category, and customer segment are all important factors. By combining customer segmentation, risk profiling, revenue contribution, and dashboard reporting, this project provides a complete analytical view for marketing, risk management, and executive decision-making.

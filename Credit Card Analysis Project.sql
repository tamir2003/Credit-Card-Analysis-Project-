
/* ============================================================================================================================
   PROJECT   : Credit Card Analysis
   DATABASE  : ccdb
   TOOL      : SQL Server
   PURPOSE   : Data Analysis on cleaned data exported from Python
   ============================================================================================================================ 
*/



-- ----------------------------------------------------------------------------------------------------------------------------
-- SETUP : Create Database & Table
-- ----------------------------------------------------------------------------------------------------------------------------

--CREATE DATABASE ccdb;
--GO

--USE ccdb;
--GO


--CREATE TABLE dbo.gold_credit_data (
--    -- Identifiers / Text
--    Client_Num                VARCHAR(50),
--    Customer_Age              INT,
--    Gender                    VARCHAR(10),
--    Dependent_Count           INT,
--    Education_Level           VARCHAR(50),
--    Marital_Status            VARCHAR(20),
--    state_cd                  VARCHAR(10),
--    Zipcode                   VARCHAR(20),
--    Car_Owner                 VARCHAR(5),
--    House_Owner               VARCHAR(5),
--    Personal_loan             VARCHAR(5),
--    contact                   VARCHAR(30),
--    Customer_Job              VARCHAR(50),
--    Income                    BIGINT,
--    Cust_Satisfaction_Score   INT,
--    Card_Category             VARCHAR(20),
--    Annual_Fees               INT,
--    Activation_30_Days        INT,
--    Customer_Acq_Cost         INT,
--    Week_Start_Date           DATETIME,
--    Week_Num                  INT,
--    Qtr                       VARCHAR(5),
--    current_year              INT,
--    Credit_Limit              FLOAT,
--    Total_Revolving_Bal       BIGINT,
--    Total_Trans_Amt           BIGINT,
--    Total_Trans_Vol           INT,
--    Avg_Utilization_Ratio     FLOAT,
--    Use_Chip                  VARCHAR(20),    -- spaces replaced with underscore
--    Exp_Type                  VARCHAR(30),    -- spaces replaced with underscore
--    Interest_Earned           FLOAT,
--    Delinquent_Acc            INT,
--    month                     INT,
--    avg_amt_per_txn           FLOAT,
--    utilization_pct           FLOAT,
--    available_credit          FLOAT,
--    Interest_Pct_in_Spending  FLOAT,
--    income_group              VARCHAR(20),
--    spend_segment             VARCHAR(20),
--    Age_Group                 VARCHAR(20),
--    utilization_risk          VARCHAR(20),
--    high_risk_customer        INT,
--    satisfaction_level        VARCHAR(20)
--);

--BULK INSERT dbo.gold_credit_data
--FROM 'C:\SQL2021\gold_credit_data.csv'
--WITH (
--    FORMAT          = 'CSV',
--    FIRSTROW        = 2,                  -- skip header row
--    FIELDTERMINATOR = ',',
--    ROWTERMINATOR   = '\n',
--    TABLOCK,                              -- table-level lock = faster
--    MAXERRORS       = 10                  -- allow up to 10 bad rows before aborting
--);

--select top 10 * from dbo.gold_credit_data






---------------------------------------------📁 SECTION 1 — Customer Segmentation & Behavior-------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------



-- ═══════════════════════════════════════════════════════════════
-- 1.1  Customer Distribution by Age Group, Gender & Income Group
-- Concepts: GROUP BY, COUNT, ROUND, ORDER BY
-- ═══════════════════════════════════════════════════════════════
SELECT
    Age_Group,
    Gender,
    income_group,
    COUNT(Distinct Client_Num)                                      AS total_customers,
    ROUND(AVG(CAST(Income AS FLOAT)), 2)          AS avg_income,
    ROUND(AVG(Credit_Limit), 2)                   AS avg_credit_limit,
    ROUND(AVG(Avg_Utilization_Ratio) * 100, 2)    AS avg_utilization_pct
FROM dbo.gold_credit_data
GROUP BY Age_Group, Gender, income_group
ORDER BY avg_utilization_pct 

-- Key Insights:
-- Young high-income males show the highest utilization (~43%), indicating elevated credit risk and need for monitoring.
-- Very high-income females have the lowest utilization (~18%), making them low-risk, high-value customers ideal for premium products.
-- Majority of customers fall in Adult and Mid-Age groups, making them the primary target for marketing campaigns.
-- Credit limits do not scale with income; lower-income groups use a higher proportion of their income as credit compared to high-income groups.

-- ═══════════════════════════════════════════════════════════════
-- 1.2  Spend Segment Analysis — Who Spends the Most?
-- Concepts: GROUP BY, HAVING, Aggregation
-- ═══════════════════════════════════════════════════════════════
SELECT
    spend_segment,
    Card_Category,
    COUNT(Distinct Client_Num)                                      AS total_customers,
    ROUND(AVG(Total_Trans_Amt), 2)                AS avg_transaction_amt,
    SUM(Total_Trans_Amt)                          AS total_spend
FROM dbo.gold_credit_data
GROUP BY spend_segment, Card_Category
ORDER BY total_spend DESC;


-- Key Insight:
-- Spending is heavily driven by High Spenders, especially in the Blue segment (largest base).
-- Premium cards (Gold/Platinum) show higher spend per customer but have low penetration.
-- Clear opportunity to upsell high-value Blue users and expand premium segments.


-- ═══════════════════════════════════════════════════════════════
-- 1.3  Customer Ranking by Total Spend within Each Segment
-- Concepts: Window Function — RANK(), PARTITION BY
-- ═══════════════════════════════════════════════════════════════
WITH ranked_customers AS (
    SELECT
        Client_Num,
        Age_Group,
        spend_segment,
        income_group,
        Total_Trans_Amt,
        Total_Trans_Vol,
        RANK() OVER (PARTITION BY spend_segment ORDER BY Total_Trans_Amt DESC)   AS spend_rank
    FROM dbo.gold_credit_data
)
SELECT *
FROM ranked_customers
WHERE spend_rank <= 10
ORDER BY spend_segment, spend_rank;

-- Key Insights (Business-Focused):
-- Identified strong revenue concentration within High Spenders, with presence of "High Valuable" customers contributing disproportionately to total spend.
-- Medium and Low spender segments exhibit highly consistent transaction patterns, indicating non-discretionary spending (e.g., bills/subscriptions).
-- Mid-Age demographic dominates top-performing customers, highlighting it as the core revenue-driving segment.
-- Behavioral segmentation reveals clear opportunity for targeted strategies: premium offerings for high-value users and utility-based incentives for low/medium spenders.


-- ═══════════════════════════════════════════════════════════════
-- 1.4 Monthly Transaction Trend — How Does Spending Change Over Time?
-- Concepts: GROUP BY, LAG(), Window Function, MoM Growth
-- ═══════════════════════════════════════════════════════════════

WITH monthly_trend AS (
    SELECT
        [month],
        COUNT(DISTINCT Client_Num) AS total_customers,
        SUM(Total_Trans_Amt) AS total_spend,
        ROUND(AVG(CAST(Total_Trans_Amt AS FLOAT)), 2) AS avg_spend
    FROM dbo.gold_credit_data
    GROUP BY [month]
),
trend_with_growth AS (
    SELECT
        [month],
        total_customers,
        total_spend,
        avg_spend,
        LAG(total_spend) OVER (ORDER BY [month]) AS prev_month_spend,
        ROUND(
            (total_spend - LAG(total_spend) OVER (ORDER BY [month])) * 100.0 /
            NULLIF(LAG(total_spend) OVER (ORDER BY [month]), 0),
            2
        ) AS mom_growth_pct
    FROM monthly_trend
)
SELECT *
FROM trend_with_growth
ORDER BY [month];

-- Key Insights:
-- Monthly spending shows visible fluctuations, indicating seasonal changes in credit card usage.
-- Month-over-Month growth helps identify periods of strong growth and weak performance.
-- These insights can support campaign planning, seasonal offers, and monthly performance monitoring.


-- ═══════════════════════════════════════════════════════════════
-- 1.5  Card Category Preference by Education & Marital Status
-- Concepts: PIVOT-style CASE WHEN aggregation
-- ═══════════════════════════════════════════════════════════════
SELECT
    Education_Level,
    Marital_Status,
    COUNT(*)                                                        AS total,
    SUM(CASE WHEN Card_Category = 'Blue'     THEN 1 ELSE 0 END)    AS Blue_Card,
    SUM(CASE WHEN Card_Category = 'Silver'   THEN 1 ELSE 0 END)    AS Silver_Card,
    SUM(CASE WHEN Card_Category = 'Gold'     THEN 1 ELSE 0 END)    AS Gold_Card,
    SUM(CASE WHEN Card_Category = 'Platinum' THEN 1 ELSE 0 END)    AS Platinum_Card
FROM dbo.gold_credit_data
GROUP BY Education_Level, Marital_Status
ORDER BY total DESC;

-- Key Insights (Demographic Segmentation):
-- No strong correlation found between education level and card tier, indicating credit behavior is a stronger driver than academic background.
-- "Married Graduates" form the largest customer cohort, representing the core target segment for product and marketing strategies.
-- Presence of significant 'Unknown' values in demographic fields highlights data quality gaps and opportunity for improved data collection.
-- Overall, demographic analysis suggests focus should be on behavioral segmentation rather than relying solely on static attributes.


--------------------------------------------📁 SECTION 2 — Risk & Delinquency Analysis-------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------


-- ═══════════════════════════════════════════════════════════════
-- 2.1  High Risk Customer Profile
-- Concepts: CASE WHEN, GROUP BY, Aggregation
-- ═══════════════════════════════════════════════════════════════
SELECT
    utilization_risk,
    high_risk_customer,
    COUNT(distinct Client_Num)                                      AS total_customers,
    ROUND(AVG(Credit_Limit), 2)                   AS avg_credit_limit,
    ROUND(AVG(Total_Revolving_Bal), 2)            AS avg_revolving_bal,
    ROUND(AVG(Avg_Utilization_Ratio) * 100, 2)    AS avg_utilization_pct,
    ROUND(AVG(CAST(Delinquent_Acc AS FLOAT)), 2)  AS avg_delinquent_acc,
    SUM(Delinquent_Acc)                           AS total_delinquencies
FROM dbo.gold_credit_data
GROUP BY utilization_risk, high_risk_customer
ORDER BY total_delinquencies DESC;

-- Key Insights (Risk Profiling):
-- Portfolio is largely low-risk (~63% customers) with high credit limits and low utilization, indicating a stable customer base.
-- Strong inverse relationship observed between credit limit and utilization, suggesting active credit control by the bank.
-- High utilization customers are managed with reduced credit limits, limiting potential delinquency exposure.
-- Identified a "watchlist" segment (high utilization but not yet flagged), representing early risk detection opportunity.
-- Analysis highlights potential for predictive modeling to proactively identify high-risk customers.

-- ═══════════════════════════════════════════════════════════════
-- 2.2  Delinquency Rate by State — Top 15 Riskiest States
-- Concepts: Subquery, ROUND, TOP, ORDER BY
-- ═══════════════════════════════════════════════════════════════
SELECT TOP 15
    state_cd,
    COUNT(Distinct Client_Num)                                            AS total_customers,
    SUM(Delinquent_Acc)                                 AS total_delinquencies,
    ROUND(SUM(Delinquent_Acc) * 100.0 / COUNT(*),2)     AS delinquency_rate_pct,
    ROUND(AVG(Avg_Utilization_Ratio) * 100, 2)          AS avg_utilization_pct,
    ROUND(AVG(Credit_Limit), 2)                         AS avg_credit_limit,
    sum(high_risk_customer)                             AS total_high_risk_cust
FROM dbo.gold_credit_data
GROUP BY state_cd
ORDER BY delinquency_rate_pct DESC;

-- Key Insights (Geographic Risk Analysis):
-- High delinquency rates in low-customer states are statistically unreliable due to small sample sizes (law of small numbers).
-- Large states (e.g., CA, TX, NY) provide stable benchmarks (~6% delinquency) and drive overall portfolio risk.
-- Credit risk is concentrated in high-volume regions, making them the primary focus for risk mitigation strategies.
-- Strong correlation between high-risk customers and delinquency suggests targeting these segments can significantly reduce overall risk.
-- Analysis emphasizes focusing on high-impact regions while treating low-volume states as low-priority for strategic decisions.

-- ═══════════════════════════════════════════════════════════════
-- 2.3  Rolling 3-Month Delinquency Trend
-- Concepts: Window Function — SUM() with ROWS BETWEEN
-- ═══════════════════════════════════════════════════════════════
WITH monthly_delinquency AS (
    SELECT
        month,
        SUM(Delinquent_Acc)                       AS monthly_delinquencies,
        COUNT(Distinct Client_Num)                                  AS total_customers
    FROM dbo.gold_credit_data
    GROUP BY current_year, month
)
SELECT
    month,
    monthly_delinquencies,
    ROUND(AVG(CAST(monthly_delinquencies AS FLOAT)) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2)     AS rolling_3m_avg_delinquency
FROM monthly_delinquency
ORDER BY month;

-- Key Insights (Rolling Trend Analysis):
-- Monthly delinquency numbers are quite volatile, so a 3-month rolling average was used to understand the actual trend.
-- The smoothed trend shows a steady improvement in the first half of the year, followed by a moderate increase and then stabilization.
-- Despite short-term spikes, overall portfolio risk at year-end remains lower than the beginning of the year.
-- Rolling average helps avoid overreacting to monthly fluctuations and gives a clearer view of portfolio health.

-- ═══════════════════════════════════════════════════════════════
-- 2.4  Risk Segmentation Matrix — Utilization vs Delinquency
-- Concepts: CASE WHEN nested logic, CTE
-- ═══════════════════════════════════════════════════════════════
WITH risk_matrix AS (
    SELECT
        Client_Num,
        Avg_Utilization_Ratio,
        Delinquent_Acc,
        CASE
            WHEN Avg_Utilization_Ratio >= 0.75 AND Delinquent_Acc >= 1 THEN 'Critical Risk'
            WHEN Avg_Utilization_Ratio >= 0.75 AND Delinquent_Acc  = 0 THEN 'High Utilization'
            WHEN Avg_Utilization_Ratio  < 0.75 AND Delinquent_Acc >= 1 THEN 'Delinquent Only'
            ELSE                                                          'Low Risk'
        END                                       AS risk_category
    FROM dbo.gold_credit_data
)
SELECT
    risk_category,
    COUNT(Distinct Client_Num)                                      AS total_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct_of_total
FROM risk_matrix
GROUP BY risk_category
ORDER BY total_customers DESC;

-- Key Insights (Risk Segmentation Logic):
-- Customers are segmented into clear risk categories using utilization and delinquency behavior, enabling targeted actions.
-- Majority of the portfolio falls under Low Risk, indicating a stable and well-managed customer base.
-- High Utilization and Delinquent segments represent early warning groups that require proactive monitoring and engagement.
-- Critical Risk segment is very small but high impact, requiring immediate intervention and focused risk management.
-- This segmentation can be directly used for prioritization, campaign targeting, and automated risk monitoring.



-- ═══════════════════════════════════════════════════════════════
-- 2.5  High Risk Customers — Detailed Flags
-- Concepts: Multiple conditions, CASE WHEN scoring
-- ═══════════════════════════════════════════════════════════════
WITH risk_scores AS (
    SELECT
        Client_Num,
        Age_Group,
        income_group,
        Card_Category,
        Credit_Limit,
        Total_Revolving_Bal,
        Avg_Utilization_Ratio,
        Delinquent_Acc,

        CASE WHEN Delinquent_Acc >= 1 THEN 1 ELSE 0 END +
        CASE WHEN Total_Revolving_Bal > 2000 THEN 1 ELSE 0 END +
        CASE WHEN high_risk_customer = 1 THEN 1 ELSE 0 END AS risk_score

    FROM dbo.gold_credit_data
)

SELECT  
    *,
    CASE
        WHEN risk_score = 0 THEN 'Safe'
        WHEN risk_score IN (1, 2) THEN 'Monitor Closely'
        ELSE 'Immediate Action'
    END AS action_flag
FROM risk_scores
ORDER BY risk_score DESC;


--------------------------------------------------📁 SECTION 3 — Revenue & Profitability-------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------

-- ═══════════════════════════════════════════════════════════════
-- 3.1  Revenue Contribution % by Income Group
-- Concepts: Window Function — SUM() OVER(), percentage share
-- ═══════════════════════════════════════════════════════════════
WITH revenue_by_income AS (
    SELECT
        income_group,
        ROUND(SUM(Interest_Earned), 2)                      AS total_interest,
        SUM(Annual_Fees)                                    AS total_fees,
        ROUND(SUM(Interest_Earned) + SUM(Annual_Fees), 2)   AS total_revenue
    FROM dbo.gold_credit_data
    GROUP BY income_group
)
SELECT
    income_group,
    total_interest,
    total_fees,
    total_revenue,
    ROUND(total_revenue * 100.0 / SUM(total_revenue) OVER(),2)         AS revenue_contribution_pct
FROM revenue_by_income
ORDER BY revenue_contribution_pct DESC;

-- Key Insights (Income-Based Revenue):
-- Revenue is skewed towards higher income groups, with "Very High" income customers contributing the largest share (~40%).
-- Interest income increases with income level, indicating stronger credit usage among affluent customers.
-- Lower income groups contribute relatively more through fees than interest, suggesting lower engagement but higher penalty/fee impact.
-- Overall, high-income segments drive quality revenue, while lower-income segments present lower value and potential risk.



-- ═══════════════════════════════════════════════════════════════
-- 3.2  Top 10% Revenue-Generating Customers (Pareto Analysis)
-- Concepts: NTILE(), CTE, Window Function
-- ═══════════════════════════════════════════════════════════════
WITH customer_revenue AS (
    SELECT
        Client_Num,
        income_group,
        Card_Category,
        spend_segment,
        ROUND(Interest_Earned + Annual_Fees, 2)   AS customer_revenue,
        NTILE(10) OVER (ORDER BY Interest_Earned + Annual_Fees DESC)          AS revenue_decile
    FROM dbo.gold_credit_data
)
SELECT
    revenue_decile,
    COUNT(Distinct Client_Num)                                      AS total_customers,
    ROUND(SUM(customer_revenue), 2)               AS total_revenue,
    ROUND(AVG(customer_revenue), 2)               AS avg_revenue,
    ROUND(SUM(customer_revenue) * 100.0/ SUM(SUM(customer_revenue)) OVER(),2)      AS pct_of_total_revenue
FROM customer_revenue
GROUP BY revenue_decile
ORDER BY revenue_decile;

--The analysis shows a strong revenue concentration where the top 10% of customers contribute around 26.6% of total revenue,and the top 30% contribute over 50%. 
--This indicates a Pareto-like distribution.
--Additionally, there is a sharp drop in average revenue from ₹2837 in the top decile to ₹371 in the bottom decile, highlighting significant inequality in customer value.
--The business should focus on retaining high-value customers, upgrading mid-tier segments, and optimizing low-value customers.




------------------------------------------------📁 SECTION 4 - Executive Summary View--------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------


-- ═══════════════════════════════════════════════════════════════
-- 4.1  Single Executive Dashboard Query
-- Concepts: Multiple CTEs chained together
-- ═══════════════════════════════════════════════════════════════
WITH base AS (
    SELECT
        Card_Category,
        COUNT(Distinct Client_Num)                                  AS total_customers,
        ROUND(SUM(Interest_Earned + Annual_Fees),2)   AS total_revenue,
        SUM(Customer_Acq_Cost)                    AS total_cost,
        SUM(Delinquent_Acc)                       AS total_delinquencies,
        ROUND(AVG(Cust_Satisfaction_Score), 2)    AS avg_satisfaction,
        ROUND(AVG(Avg_Utilization_Ratio)*100, 2)  AS avg_utilization_pct,
        SUM(Total_Trans_Amt)                      AS total_spend
    FROM dbo.gold_credit_data
    GROUP BY Card_Category
),
with_metrics AS (
    SELECT *,
        ROUND(total_revenue - total_cost, 2)                             AS net_profit,
        ROUND(total_revenue * 100.0/ SUM(total_revenue) OVER(), 2)       AS revenue_share_pct,
        ROUND(total_delinquencies * 100.0 / total_customers, 2)          AS delinquency_rate_pct
    FROM base
)
SELECT
    Card_Category,
    total_customers,
    total_revenue,
    total_cost,
    net_profit,
    revenue_share_pct,
    avg_satisfaction,
    avg_utilization_pct,
    delinquency_rate_pct,
    total_spend,
    RANK() OVER (ORDER BY net_profit DESC)        AS profitability_rank
FROM with_metrics
ORDER BY profitability_rank;


--Insights:-
--The business is heavily dependent on the Blue segment, contributing over 85% of total revenue and ranking highest in profitability due to scale.
--However, premium segments, especially Platinum, show lower satisfaction despite lower delinquency, indicating a potential churn risk.
--Additionally, mid-tier segments like Gold and Silver have the highest delinquency rates, making them risk-prone. 
--The strategy should focus on retaining Blue customers, improving the premium customer experience, and managing credit risk in mid-tier segments.”



-- ═══════════════════════════════════════════════════════════════
-- Final Business Summary
-- ═══════════════════════════════════════════════════════════════
-- After completing data cleaning and EDA in Python, I used SQL Server to perform advanced business analysis.
-- The SQL analysis covered customer segmentation, spending behavior, card preference, risk profiling,
-- delinquency trends, revenue contribution, Pareto analysis, and executive KPI reporting.

-- Key business findings:
-- 1. Adult and Mid-Age customers form the core customer base and should be prioritized for campaigns.
-- 2. High Spenders and top revenue deciles contribute disproportionately to total revenue.
-- 3. Blue card customers drive the largest revenue share due to scale, creating an upsell opportunity.
-- 4. Risk is not limited to one variable; utilization, delinquency, and revolving balance should be analyzed together.
-- 5. Rolling delinquency trends and risk segmentation can help the bank monitor portfolio health more effectively.
-- 6. Higher-income customers contribute more revenue, but behavioral segmentation is more useful than income alone.

-- Overall, this SQL analysis converts cleaned credit card customer data into actionable business insights
-- for marketing, customer retention, risk monitoring, and executive decision-making.


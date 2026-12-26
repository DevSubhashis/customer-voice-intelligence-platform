PRAGMA foreign_keys=ON;
CREATE TABLE dim_customer (customer_key INTEGER PRIMARY KEY, Customer_ID TEXT NOT NULL UNIQUE CHECK(length(trim(Customer_ID)) > 0));
CREATE TABLE dim_region (region_key INTEGER PRIMARY KEY, Region TEXT NOT NULL UNIQUE CHECK(length(trim(Region)) > 0));
CREATE TABLE dim_channel (channel_key INTEGER PRIMARY KEY, Channel TEXT NOT NULL UNIQUE CHECK(length(trim(Channel)) > 0));
CREATE TABLE dim_product (product_key INTEGER PRIMARY KEY, Product_Category TEXT NOT NULL UNIQUE CHECK(length(trim(Product_Category)) > 0));
CREATE TABLE dim_issue (issue_key INTEGER PRIMARY KEY, Issue_Category TEXT NOT NULL UNIQUE CHECK(length(trim(Issue_Category)) > 0));
CREATE TABLE dim_source (source_key INTEGER PRIMARY KEY, Feedback_Source TEXT NOT NULL UNIQUE CHECK(length(trim(Feedback_Source)) > 0));

CREATE TABLE fact_feedback (
    Feedback_ID TEXT PRIMARY KEY NOT NULL CHECK(length(trim(Feedback_ID)) > 0),
    customer_key INTEGER NOT NULL REFERENCES dim_customer(customer_key),
    region_key INTEGER NOT NULL REFERENCES dim_region(region_key),
    channel_key INTEGER NOT NULL REFERENCES dim_channel(channel_key),
    product_key INTEGER NOT NULL REFERENCES dim_product(product_key),
    issue_key INTEGER NOT NULL REFERENCES dim_issue(issue_key),
    source_key INTEGER NOT NULL REFERENCES dim_source(source_key),
    Rating INTEGER NOT NULL CHECK(typeof(Rating) = 'integer' AND Rating BETWEEN 1 AND 5),
    Feedback_Text TEXT NOT NULL CHECK(length(trim(Feedback_Text)) > 0),
    Reference_Sentiment TEXT NOT NULL CHECK(Reference_Sentiment IN ('Positive','Neutral','Negative')),
    Customer_Revenue_INR REAL NOT NULL CHECK(Customer_Revenue_INR >= 0),
    Order_Count INTEGER NOT NULL CHECK(typeof(Order_Count) = 'integer' AND Order_Count > 0),
    Repeat_Purchase_Flag INTEGER NOT NULL CHECK(Repeat_Purchase_Flag IN (0,1)),
    Resolution_Time_Hours REAL NOT NULL CHECK(Resolution_Time_Hours >= 0),
    CSAT_Score REAL NOT NULL CHECK(CSAT_Score BETWEEN 1 AND 5),
    Feedback_Text_Normalized TEXT NOT NULL,
    Feedback_Length INTEGER NOT NULL CHECK(Feedback_Length > 0),
    Word_Count INTEGER NOT NULL CHECK(Word_Count > 0),
    Is_Low_Rating INTEGER NOT NULL CHECK(Is_Low_Rating IN (0,1)),
    Is_Low_CSAT INTEGER NOT NULL CHECK(Is_Low_CSAT IN (0,1)),
    Is_Slow_Resolution INTEGER NOT NULL CHECK(Is_Slow_Resolution IN (0,1)),
    Revenue_Segment TEXT NOT NULL CHECK(Revenue_Segment IN ('Low','Medium','High')),
    Order_Segment TEXT NOT NULL CHECK(Order_Segment IN ('Low','Medium','High')),
    Revenue_Per_Order REAL NOT NULL CHECK(Revenue_Per_Order >= 0)
);
CREATE INDEX idx_feedback_customer_key ON fact_feedback(customer_key);
CREATE INDEX idx_feedback_region_key ON fact_feedback(region_key);
CREATE INDEX idx_feedback_channel_key ON fact_feedback(channel_key);
CREATE INDEX idx_feedback_product_key ON fact_feedback(product_key);
CREATE INDEX idx_feedback_issue_key ON fact_feedback(issue_key);
CREATE INDEX idx_feedback_source_key ON fact_feedback(source_key);

CREATE VIEW vw_feedback_analytics AS
SELECT f.Feedback_ID,
    d_customer.Customer_ID AS Customer_ID,
    d_region.Region AS Region,
    d_channel.Channel AS Channel,
    d_product.Product_Category AS Product_Category,
    d_issue.Issue_Category AS Issue_Category,
    f.Rating,
    f.Feedback_Text,
    f.Reference_Sentiment,
    f.Customer_Revenue_INR,
    f.Order_Count,
    f.Repeat_Purchase_Flag,
    f.Resolution_Time_Hours,
    f.CSAT_Score,
    d_source.Feedback_Source AS Feedback_Source,
    f.Feedback_Text_Normalized,
    f.Feedback_Length,
    f.Word_Count,
    f.Is_Low_Rating,
    f.Is_Low_CSAT,
    f.Is_Slow_Resolution,
    f.Revenue_Segment,
    f.Order_Segment,
    f.Revenue_Per_Order
FROM fact_feedback f
JOIN dim_customer d_customer ON f.customer_key=d_customer.customer_key
JOIN dim_region d_region ON f.region_key=d_region.region_key
JOIN dim_channel d_channel ON f.channel_key=d_channel.channel_key
JOIN dim_product d_product ON f.product_key=d_product.product_key
JOIN dim_issue d_issue ON f.issue_key=d_issue.issue_key
JOIN dim_source d_source ON f.source_key=d_source.source_key;
CREATE VIEW vw_business_kpis AS SELECT COUNT(*) AS feedback_count,
    COUNT(DISTINCT Customer_ID) AS unique_customers,
    100.0 * AVG(CASE WHEN Reference_Sentiment='Negative' THEN 1.0 ELSE 0.0 END) AS negative_rate_pct,
    100.0 * AVG(Repeat_Purchase_Flag) AS repeat_flag_rate_pct,
    AVG(Resolution_Time_Hours) AS avg_resolution_hours,
    AVG(CSAT_Score) AS avg_csat,
    AVG(Rating) AS avg_rating FROM vw_feedback_analytics;
CREATE VIEW vw_channel_kpis AS SELECT Channel, COUNT(*) AS feedback_count,
    COUNT(DISTINCT Customer_ID) AS unique_customers,
    100.0 * AVG(CASE WHEN Reference_Sentiment='Negative' THEN 1.0 ELSE 0.0 END) AS negative_rate_pct,
    100.0 * AVG(Repeat_Purchase_Flag) AS repeat_flag_rate_pct,
    AVG(Resolution_Time_Hours) AS avg_resolution_hours,
    AVG(CSAT_Score) AS avg_csat,
    AVG(Rating) AS avg_rating FROM vw_feedback_analytics GROUP BY Channel;
CREATE VIEW vw_issue_kpis AS SELECT Issue_Category, COUNT(*) AS feedback_count,
    COUNT(DISTINCT Customer_ID) AS unique_customers,
    100.0 * AVG(CASE WHEN Reference_Sentiment='Negative' THEN 1.0 ELSE 0.0 END) AS negative_rate_pct,
    100.0 * AVG(Repeat_Purchase_Flag) AS repeat_flag_rate_pct,
    AVG(Resolution_Time_Hours) AS avg_resolution_hours,
    AVG(CSAT_Score) AS avg_csat,
    AVG(Rating) AS avg_rating FROM vw_feedback_analytics GROUP BY Issue_Category;

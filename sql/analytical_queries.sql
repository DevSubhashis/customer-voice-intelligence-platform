-- overall
SELECT * FROM vw_business_kpis;

-- channel
SELECT * FROM vw_channel_kpis ORDER BY negative_rate_pct DESC;

-- issue
SELECT * FROM vw_issue_kpis ORDER BY avg_resolution_hours DESC;

-- sentiment
SELECT Reference_Sentiment, COUNT(*) AS feedback_count FROM vw_feedback_analytics GROUP BY Reference_Sentiment ORDER BY feedback_count DESC;
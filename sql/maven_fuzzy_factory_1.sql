--SELECT * FROM orders LIMIT 15;

--SELECT * FROM website_sessions LIMIT 50;

--SELECT * FROM website_pageviews LIMIT 15;

--for each page type, calculate the number of sessions, display the dates of the first and last one
SELECT pageview_url
	   , COUNT(DISTINCT website_session_id) AS distinct_qty_sesion
	   , MIN(created_at) AS date_of_first_view
	   , MAX(created_at) AS date_of_last_view 
FROM website_pageviews
GROUP BY pageview_url;

--checking whether sessions are duplicated for different versions of the billing page
SELECT COUNT(DISTINCT website_session_id) AS total_billing_distinct_sesion
FROM website_pageviews
WHERE  pageview_url = '/billing' OR pageview_url = '/billing-2';

--calculate the conversion rate from the billing page to an order by device type
SELECT ws.device_type
       , COUNT(DISTINCT wp.website_session_id) AS total_billing_distinct_sesion
       , COUNT (DISTINCT ord.website_session_id) AS sessions_with_order
	   , ROUND(COUNT (DISTINCT ord.website_session_id) * 100.0 / COUNT (DISTINCT wp.website_session_id),2) AS 
         conversion_pct
FROM website_sessions ws
JOIN website_pageviews wp USING (website_session_id)
LEFT JOIN orders ord ON ws.website_session_id = ord.website_session_id
WHERE  wp.pageview_url = '/billing' OR pageview_url = '/billing-2'
GROUP BY ws.device_type; 

--gap in percentage points between the device type for billing session
WITH gap_in_pct_points AS (
     SELECT ws.device_type
       		, COUNT(DISTINCT wp.website_session_id) AS total_billing_distinct_sesion
       		, COUNT (DISTINCT ord.website_session_id) AS sessions_with_order
	   		, ROUND(COUNT (DISTINCT ord.website_session_id) * 100.0 / COUNT (DISTINCT wp.website_session_id),2) AS conversion_pct
	 FROM website_sessions ws
	 JOIN website_pageviews wp USING (website_session_id)
	 LEFT JOIN orders ord ON ws.website_session_id = ord.website_session_id
	 WHERE  wp.pageview_url = '/billing' OR pageview_url = '/billing-2'
	 GROUP BY ws.device_type
)
SELECT MAX(conversion_pct) FILTER (WHERE device_type = 'desktop') - MAX(conversion_pct) FILTER (WHERE device_type = 'mobile') AS diff_pct_points 
FROM gap_in_pct_points;
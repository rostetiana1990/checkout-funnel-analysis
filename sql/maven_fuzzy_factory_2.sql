--cheking download tabels
SELECT COUNT(*) AS sessions_loaded
FROM public.website_sessions;

SELECT
    COUNT(*) AS pageviews,
    COUNT(DISTINCT website_session_id) AS sessions_with_pageviews
FROM public.website_pageviews;

SELECT
    COUNT(*) AS orders_loaded,
    COUNT(DISTINCT website_session_id) AS sessions_with_order
FROM public.orders;

--SELECT * FROM orders LIMIT 15;

--SELECT * FROM website_sessions LIMIT 50;

--SELECT * FROM website_pageviews LIMIT 15;

--calculate the conversion rate from the shipping page to the  billing by device type
WITH session_steps AS (
    SELECT
        website_session_id
        , MIN(CASE WHEN pageview_url = '/shipping'
                 THEN created_at END) AS first_shipping_at
        , MAX(CASE WHEN pageview_url IN ('/billing', '/billing-2')
                 THEN created_at END) AS last_billing_at
    FROM website_pageviews
    WHERE pageview_url IN ('/shipping', '/billing', '/billing-2')
    GROUP BY website_session_id
),
shipping_sessions AS (
	SELECT
    	website_session_id
    	, first_shipping_at
    	, last_billing_at
    		, CASE
        		 WHEN last_billing_at > first_shipping_at THEN 1
        		 ELSE 0
    		 END AS reached_billing
	FROM session_steps
	WHERE first_shipping_at IS NOT NULL
)
SELECT ws.device_type
	   , COUNT (shs.website_session_id) AS shipping_sessions
	   , SUM (shs.reached_billing) AS billing_sessions
	   , ROUND (100.0 * SUM (shs.reached_billing)/COUNT (shs.website_session_id),2) AS conversion_pct
FROM website_sessions ws
JOIN shipping_sessions shs ON ws.website_session_id = shs.website_session_id
GROUP BY ws.device_type;

--gap in percentage points between the device type for shipping to billing session

WITH session_steps AS (
    SELECT
        website_session_id
		, MIN(CASE WHEN pageview_url = '/shipping'
                 THEN created_at END) AS first_shipping_at
        , MAX(CASE WHEN pageview_url IN ('/billing', '/billing-2')
                 THEN created_at END) AS last_billing_at
    FROM website_pageviews
    WHERE pageview_url IN ('/shipping', '/billing', '/billing-2')
    GROUP BY website_session_id
		     , EXTRACT(MONTH FROM created_at)
),
shipping_sessions AS (
	SELECT
    	website_session_id
		, first_shipping_at
    	, last_billing_at
    		, CASE
        		 WHEN last_billing_at > first_shipping_at THEN 1
        		 ELSE 0
    		 END AS reached_billing
	FROM session_steps
	WHERE first_shipping_at IS NOT NULL
),
gap_in_pct_points AS (
	SELECT ws.device_type
	  	 , COUNT (shs.website_session_id) AS shipping_sessions
	  	 , SUM (shs.reached_billing) AS billing_sessions
	  	 , ROUND (100.0 * SUM (shs.reached_billing)/COUNT (shs.website_session_id),2) AS conversion_pct
	FROM website_sessions ws
	JOIN shipping_sessions shs ON ws.website_session_id = shs.website_session_id
GROUP BY ws.device_type
	
)
SELECT MAX(conversion_pct) FILTER (WHERE device_type = 'desktop') - MAX(conversion_pct) FILTER (WHERE device_type = 'mobile') AS diff_pct_points 
FROM gap_in_pct_points;

---export to python, assessment of result stability shipping to billing
WITH session_steps AS (
    SELECT
        website_session_id,
        MIN(CASE WHEN pageview_url = '/shipping'
                 THEN created_at END) AS first_shipping_at,
        MAX(CASE WHEN pageview_url IN ('/billing', '/billing-2')
                 THEN created_at END) AS last_billing_at
    FROM website_pageviews
    WHERE pageview_url IN ('/shipping', '/billing', '/billing-2')
    GROUP BY website_session_id
),
shipping_sessions AS (
    SELECT
        website_session_id,
        DATE_TRUNC('month', first_shipping_at)::date AS month,
        CASE
            WHEN last_billing_at > first_shipping_at THEN 1
            ELSE 0
        END AS reached_billing
    FROM session_steps
    WHERE first_shipping_at IS NOT NULL
)
SELECT
    shs.month,
    ws.device_type,
    COUNT(*) AS shipping_sessions,
    SUM(shs.reached_billing) AS sessions_reaching_billing
FROM shipping_sessions shs
JOIN website_sessions ws USING (website_session_id)
GROUP BY shs.month, ws.device_type
ORDER BY shs.month, ws.device_type;
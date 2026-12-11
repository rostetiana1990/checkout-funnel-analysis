--SELECT * FROM orders LIMIT 15;

--SELECT * FROM website_sessions LIMIT 50;

--SELECT * FROM website_pageviews LIMIT 15;

--calculate the conversion rate from the cart page to the  shipping page by device type
WITH session_steps AS (
    SELECT
        website_session_id
        , MIN(CASE WHEN pageview_url = '/cart'
                 THEN created_at END) AS first_cart_at
        , MAX(CASE WHEN pageview_url IN ('/shipping')
                 THEN created_at END) AS last_shipping_at
    FROM website_pageviews
    WHERE pageview_url IN ('/cart', '/shipping')
    GROUP BY website_session_id
),
shipping_sessions AS (
	SELECT
    	website_session_id
    	, first_cart_at
    	, last_shipping_at
    		, CASE
        		 WHEN last_shipping_at > first_cart_at THEN 1
        		 ELSE 0
    		 END AS reached_shipping
	FROM session_steps
	WHERE first_cart_at IS NOT NULL
)
SELECT ws.device_type
	   , COUNT (shs.website_session_id) AS cart_sessions
	   , SUM (shs.reached_shipping) AS shipping_sessions
	   , ROUND (100.0 * SUM (shs.reached_shipping)/COUNT (shs.website_session_id),2) AS conversion_pct
FROM website_sessions ws
JOIN shipping_sessions shs ON ws.website_session_id = shs.website_session_id
GROUP BY ws.device_type;

--gap in percentage points between the device type for the cart page to the shipping page session

WITH session_steps AS (
    SELECT
        website_session_id
        , MIN(CASE WHEN pageview_url = '/cart'
                 THEN created_at END) AS first_cart_at
        , MAX(CASE WHEN pageview_url IN ('/shipping')
                 THEN created_at END) AS last_shipping_at
    FROM website_pageviews
    WHERE pageview_url IN ('/cart', '/shipping')
    GROUP BY website_session_id
),
shipping_sessions AS (
	SELECT
    	website_session_id
    	, first_cart_at
    	, last_shipping_at
    		, CASE
        		 WHEN last_shipping_at > first_cart_at THEN 1
        		 ELSE 0
    		 END AS reached_shipping
	FROM session_steps
	WHERE first_cart_at IS NOT NULL
),
gap_in_pct_points AS (
	SELECT ws.device_type
	  	 , COUNT (shs.website_session_id) AS cart_sessions
	  	 , SUM (shs.reached_shipping) AS shipping_sessions
	  	 , ROUND (100.0 * SUM (shs.reached_shipping)/COUNT (shs.website_session_id),2) AS conversion_pct
	FROM website_sessions ws
	JOIN shipping_sessions shs ON ws.website_session_id = shs.website_session_id
GROUP BY ws.device_type
)
SELECT MAX(conversion_pct) FILTER (WHERE device_type = 'desktop') - MAX(conversion_pct) FILTER (WHERE device_type = 'mobile') AS diff_pct_points 
FROM gap_in_pct_points;
--SELECT * FROM orders LIMIT 15;

--SELECT * FROM website_sessions LIMIT 50;

--SELECT * FROM website_pageviews LIMIT 15;


-- revenue by device type and revenue per cart session
WITH cart_sessions AS (
    SELECT
        website_session_id,
        MIN(created_at) AS first_cart_at
    FROM website_pageviews
    WHERE pageview_url = '/cart'
    GROUP BY website_session_id
)
SELECT
    s.device_type,
    COUNT(DISTINCT c.website_session_id) AS cart_sessions,
    COALESCE(SUM(o.price_usd), 0) AS revenue_usd,
    ROUND(
        COALESCE(SUM(o.price_usd), 0)
        / COUNT(DISTINCT c.website_session_id),
        2
    ) AS revenue_per_cart_session_usd
FROM cart_sessions AS c
JOIN website_sessions AS s
    ON s.website_session_id = c.website_session_id
LEFT JOIN orders AS o
    ON o.website_session_id = c.website_session_id
   AND o.created_at > c.first_cart_at
GROUP BY s.device_type
ORDER BY s.device_type;

--all traffic sources by device
SELECT device_type
       , utm_source
	   , COUNT(DISTINCT website_session_id) AS sessions
FROM website_sessions
GROUP BY device_type
         , utm_source;
		 
-- traffic sources by mobile device Feb-March 2015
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
        , DATE_TRUNC('month', first_shipping_at)::date AS month
        , CASE
            WHEN last_billing_at > first_shipping_at THEN 1
            ELSE 0
        END AS reached_billing
    FROM session_steps
    WHERE first_shipping_at IS NOT NULL
)	
SELECT
    shs.month,
	ws.utm_campaign
	, COALESCE(NULLIF(ws.utm_source, 'NULL'), 'No UTM source') AS traffic_source
    , COUNT(*) AS shipping_sessions
    , SUM(shs.reached_billing) AS sessions_reaching_billing
    , ROUND(100.0 * SUM(shs.reached_billing) / COUNT(*), 2) AS conversion_pct
FROM shipping_sessions AS shs
JOIN website_sessions AS ws USING (website_session_id)
WHERE ws.device_type = 'mobile'
  AND shs.month >= DATE '2015-02-01'
  AND shs.month <  DATE '2015-04-01'
GROUP BY shs.month, traffic_source, ws.utm_campaign
ORDER BY shs.month, shipping_sessions DESC;
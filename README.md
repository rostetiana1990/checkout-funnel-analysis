# checkout-funnel-analysis
Mobile vs. desktop checkout funnel analysis using SQL, Power BI, and Python.
# From Cart to Order | Checkout Funnel Analysis

This project compares the mobile and desktop checkout journeys for Maven Fuzzy Factory, an online retailer. It combines PostgreSQL, Power BI, and Python to identify where mobile users fall behind and what the product team should investigate first.

**Data period** · March 2012 to March 2015  
**Data source** · [Maven Fuzzy Factory on Kaggle](https://www.kaggle.com/datasets/rubenman/maven-fuzzy-factory-dataset)

## Business question

At which checkout step is the conversion gap between desktop and mobile the largest, and where should the product team focus its investigation?

## Power BI dashboard

![Power BI dashboard showing checkout conversion, session drop-off, and revenue per cart session](images/dashboard.png)

## Key findings

- **Shipping → Billing had the largest conversion gap between devices.** Among sessions that reached shipping, **82.98%** of desktop sessions and **70.69%** of mobile sessions reached billing. The gap was about **12.3 percentage points**.
- **Billing → Order had the highest overall drop-off.** Across both devices, **37.9%** of sessions that reached billing did not complete an order.
- **Revenue per cart session was lower on mobile.** Before refunds, it was **$13.78 on mobile** and **$22.16 on desktop**, including cart sessions without an order.

## Python deep dive

The notebook tracks the monthly shipping-to-billing conversion gap. Taking the perspective of a team reviewing checkout in April 2015, it focuses on February and March, the two latest months in the dataset.

Overall mobile conversion fell from **73.22% to 68.35%**, a decrease of **4.88 percentage points**. `gsearch` remained the largest traffic source among mobile sessions reaching shipping, and its conversion fell from **73.71% to 67.72%**. Conversion also fell for sessions without a UTM source, from **72.97% to 69.91%**.

## Recommended next step

Start with the mobile transition from shipping to billing. Review checkout error logs and release history for changes that could affect both traffic groups. Then review Google Ads data for changes specific to `gsearch`.

## Project files

- [PostgreSQL queries](sql/) — calculate checkout conversion, revenue per cart session, and the inputs for the Python analysis.
- [Python notebook](notebooks/notebooks_shipping_to_billing.ipynb) — explores the monthly conversion gap and compares traffic sources in February and March 2015.
- [CSV inputs](result_csv/) — contain the aggregated SQL results used in the notebook.

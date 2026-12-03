-- Azure Stream Analytics query
-- Question: Which products bring in the most revenue?
--
-- Input  [order-events]  : Event Hubs hub "order-events".
--                          order-service sends one event for each item in an order:
--                          orderRef, productId, quantity, price, eventTime
-- Output [sales-output]  : Blob Storage container "analytics-results" (JSON, one line per row)
--
-- Result: for each product, units sold and revenue in every 5-minute window.

SELECT
    productId,
    SUM(quantity)         AS units,
    SUM(quantity * price) AS revenue,
    System.Timestamp()    AS windowEnd
INTO [sales-output]
FROM [order-events] TIMESTAMP BY eventTime
GROUP BY productId, TumblingWindow(minute, 5)

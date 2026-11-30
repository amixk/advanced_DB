-- Seyed Amirmohammad kazemi
--40561362006
/*
Q1*******************************************************************
*/

SELECT
    name as name,
	productnumber as productnumber,
    listprice as  listprice,
    standardcost as standardcost,
	ROUND(listprice - standardcost, 2) as margin
FROM production.product
WHERE listprice != 0
ORDER BY margin DESC
LIMIT 20;
/*
Q2************************************************************************
*/
SELECT
    name as name,
	productnumber as productnumber,
	color,
	listprice,
	(listprice * 0.9) AS discountedprice
FROM production.product
WHERE color IN ('Black','Silver','Red')
AND listprice BETWEEN 50 AND 500 
ORDER BY discountedprice DESC;
/*
Q3#############################################################################
*/
SELECT
    jobtitle,
    COUNT(businessentityid) AS employees
FROM humanresources.employee
GROUP BY jobtitle
HAVING COUNT(businessentityid) >= 5
ORDER BY employees DESC;
/*
Q4*****************************************************************************
A*/--A
SELECT
    name as name,
	productnumber,
	color,
	listprice
FROM production.product
Where name ILike 'Mountain%' 
ORDER BY listprice DESC;
--B
SELECT
    COUNT(*) AS products_without_color
FROM production.product
WHERE color IS NULL
   OR color = '';
/*
Q5*************************************************************************
*/--A
SELECT
    salesorderid,
    orderdate,
    totaldue
FROM sales.salesorderheader
WHERE orderdate BETWEEN '2025-01-01' AND '2025-01-31'
ORDER BY totaldue DESC;
--B
SELECT
    orderdate::date AS day,
    COUNT(*) AS orders
FROM sales.salesorderheader
WHERE orderdate BETWEEN '2025-01-01' AND '2025-01-31'
GROUP BY orderdate::date
ORDER BY day ASC;
/*
Q6****************************************************************
*/
--A
SELECT
    p.name AS product_name,
    ps.name AS subcategory_name,
    pc.name AS category_name
FROM production.product p
LEFT JOIN production.productsubcategory ps
    ON p.productsubcategoryid = ps.productsubcategoryid
LEFT JOIN production.productcategory pc
    ON ps.productcategoryid = pc.productcategoryid
ORDER BY p.name;
--B
SELECT COUNT(*) AS products_without_subcategory
FROM production.product p
LEFT JOIN production.productsubcategory ps
    ON p.productsubcategoryid = ps.productsubcategoryid
WHERE ps.productsubcategoryid IS NULL;
/*
Q7********************************************************************************
*/
--A
SELECT
    p.productid,
    p.name AS product_name,
    SUM(
        sod.orderqty * sod.unitprice *
        (1 - sod.unitpricediscount)
    ) AS total_revenue
FROM production.product p
JOIN sales.salesorderdetail sod
    ON p.productid = sod.productid
GROUP BY
    p.productid,
    p.name
ORDER BY total_revenue DESC
LIMIT 10;
--Q8*****************************************************************************
SELECT
    pc.name AS category_name,
    COUNT(p.productid) AS product_count,
    ROUND(AVG(p.listprice), 2) AS average_price,
    ROUND(MAX(p.listprice), 2) AS max_price
FROM production.productcategory pc
LEFT JOIN production.productsubcategory ps
    ON pc.productcategoryid = ps.productcategoryid
LEFT JOIN production.product p
    ON ps.productsubcategoryid = p.productsubcategoryid
GROUP BY pc.productcategoryid, pc.name
ORDER BY product_count DESC;
--Q9******************************************************************
SELECT
    s.name AS store_name,
    ROUND(SUM(soh.totaldue), 2) AS revenue,
	COUNT(soh.salesorderid) AS total_orders
FROM sales.store s
JOIN sales.customer c
    ON s.businessentityid = c.storeid
JOIN sales.salesorderheader soh
    ON c.customerid = soh.customerid
GROUP BY s.businessentityid, s.name
ORDER BY revenue DESC
LIMIT 10;
--Q10***********************************************************************
SELECT
    d.name AS department_name,
    COUNT(edh.businessentityid) AS employee_count
FROM humanresources.department d
JOIN humanresources.employeedepartmenthistory edh
    ON d.departmentid = edh.departmentid
WHERE edh.enddate IS NULL
GROUP BY d.departmentid, d.name
ORDER BY employee_count DESC;
--Q11*************************************************************************
SELECT
    ps.name AS subcategory,
    COUNT(p.productid) AS product_count,
    ROUND(AVG(p.listprice), 2) AS average_price
FROM production.productsubcategory ps
JOIN production.product p
    ON ps.productsubcategoryid = p.productsubcategoryid
GROUP BY
    ps.productsubcategoryid,
    ps.name
HAVING AVG(p.listprice) > 750
ORDER BY average_price DESC;
--Q12***************************************************************************
SELECT
    CASE
        WHEN listprice < 100 THEN 'Budget(<100)'
        WHEN listprice < 500 THEN 'Mid-Range(100-499)'
        WHEN listprice < 2000 THEN 'Premium(500-1999)'
        ELSE 'Ultra(>=2000)'
    END AS price_range,
    COUNT(*) AS product_count,
    ROUND(AVG(listprice), 2) AS average_price
FROM production.product
WHERE listprice <> 0
GROUP BY 1
ORDER BY MIN(
    CASE
        WHEN listprice < 100 THEN 1
        WHEN listprice < 500 THEN 2
        WHEN listprice < 2000 THEN 3
        ELSE 4
    END
);
--Q13**************************************************************************
SELECT
    st.name AS territory_name,
    EXTRACT(YEAR FROM soh.orderdate)::int AS order_year,
    COUNT(soh.salesorderid) AS order_count,
    ROUND(SUM(soh.totaldue),2) AS total_revenue
FROM sales.salesterritory st
JOIN sales.customer c
    ON st.territoryid = c.territoryid
JOIN sales.salesorderheader soh
    ON c.customerid = soh.customerid
GROUP BY
    st.territoryid,
    st.name,
    EXTRACT(YEAR FROM soh.orderdate)
ORDER BY
    st.name,
    order_year;
--Q14 --A********************************************************************
SELECT
    TO_CHAR(DATE_TRUNC('month', orderdate), 'YYYY-MM') AS sales_month,
    COUNT(*) AS order_count,
    ROUND(SUM(totaldue),2) AS monthly_revenue
FROM sales.salesorderheader
WHERE orderdate >= DATE '2024-01-01'
  AND orderdate < DATE '2025-01-01'
GROUP BY DATE_TRUNC('month', orderdate)
ORDER BY DATE_TRUNC('month', orderdate);
--B-----
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', orderdate) AS month_date,
        COUNT(*) AS order_count,
        ROUND(SUM(totaldue),2) AS monthly_revenue
    FROM sales.salesorderheader
    GROUP BY DATE_TRUNC('month', orderdate)
)
SELECT
    TO_CHAR(month_date, 'YYYY-MM') AS sales_month,
    order_count,
    monthly_revenue,
    SUM(monthly_revenue) OVER (
        ORDER BY month_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM monthly_sales
ORDER BY month_date;
--Q15-**************************************************************
SELECT
    COUNT(*) AS customers_without_orders
FROM sales.customer c
LEFT JOIN sales.salesorderheader soh
    ON c.customerid = soh.customerid
WHERE soh.salesorderid IS NULL;
--Q16****************************************************************A
SELECT
    p.name,
	p.productnumber,
    p.listprice
FROM production.product p
LEFT JOIN sales.salesorderdetail sod
    ON p.productid = sod.productid
WHERE p.listprice > 500
  AND sod.productid IS NULL
ORDER BY p.listprice DESC;
--B
SELECT
    p.name,
	p.productnumber,
    p.listprice
FROM production.product p
WHERE p.listprice > 500
  AND NOT EXISTS (
      SELECT *
      FROM sales.salesorderdetail sod
      WHERE sod.productid = p.productid
  )
ORDER BY p.listprice DESC;
--Q17***************************************************
SELECT
    soh.salesorderid,
    soh.orderdate,
    SUM(sod.orderqty) AS total_items
FROM sales.salesorderheader soh
INNER JOIN sales.salesorderdetail sod
    ON soh.salesorderid = sod.salesorderid
GROUP BY
    soh.salesorderid,
    soh.orderdate
ORDER BY
    soh.orderdate DESC,
    soh.salesorderid DESC
LIMIT 20;
--Q18***********************************************
SELECT
    soh.salesorderid,
    soh.orderdate::date,
    s.name AS store_name,
    ROUND(soh.totaldue,2)
FROM sales.salesorderheader soh
JOIN sales.customer c
    ON soh.customerid = c.customerid
JOIN sales.store s
    ON c.storeid = s.businessentityid
WHERE soh.totaldue > (
    SELECT AVG(totaldue)
    FROM sales.salesorderheader
)
ORDER BY
    soh.totaldue DESC,
    soh.salesorderid DESC
LIMIT 25;
--Q19*****************************************
SELECT
    name,
    listprice
FROM production.product
WHERE listprice > ALL (
    SELECT listprice
    FROM production.product
    WHERE name LIKE 'Mountain-200%'
)
ORDER BY listprice, name ASC;
--Q20***************************************
WITH ranked_products AS (
    SELECT
        productid,
        name,
        listprice,
        DENSE_RANK() OVER (
            ORDER BY listprice DESC
        ) AS price_rank
    FROM production.product
    WHERE listprice > 0
)
SELECT
    name,
    listprice
FROM ranked_products
WHERE price_rank = 3
ORDER BY name;
--Q21************************************
--A
SELECT DISTINCT customerid
FROM sales.salesorderheader
WHERE orderdate >= DATE '2024-01-01'
  AND orderdate < DATE '2025-01-01'

EXCEPT

SELECT DISTINCT customerid
FROM sales.salesorderheader
WHERE orderdate >= DATE '2025-01-01'
  AND orderdate < DATE '2026-01-01'
ORDER BY customerid ASC;
--B
SELECT DISTINCT customerid
FROM sales.salesorderheader
WHERE orderdate >= DATE '2024-01-01'
  AND orderdate < DATE '2025-01-01'

INTERSECT

SELECT DISTINCT customerid
FROM sales.salesorderheader
WHERE orderdate >= DATE '2025-01-01'
  AND orderdate < DATE '2026-01-01'
ORDER BY customerid ASC;
--C
SELECT DISTINCT soh.customerid
FROM sales.salesorderheader soh
WHERE soh.orderdate >= DATE '2024-01-01'
  AND soh.orderdate < DATE '2025-01-01'

  AND NOT EXISTS (
      SELECT *
      FROM sales.salesorderheader soh2
      WHERE soh2.customerid = soh.customerid
        AND soh2.orderdate >= DATE '2025-01-01'
        AND soh2.orderdate < DATE '2026-01-01'
  )
ORDER BY customerid ASC;
--Q22****************************************************
--A--CTE
WITH subcategory_avg AS (
    SELECT
        productsubcategoryid,
        ROUND(AVG(listprice),2) AS avg_price
    FROM production.product
    WHERE productsubcategoryid IS NOT NULL
    GROUP BY productsubcategoryid
)
SELECT
    p.name,
    ps.name AS subcategory_name,
    p.listprice,
    sa.avg_price
FROM production.product p
JOIN production.productsubcategory ps
    ON p.productsubcategoryid = ps.productsubcategoryid
JOIN subcategory_avg sa
    ON p.productsubcategoryid = sa.productsubcategoryid
WHERE p.listprice > sa.avg_price
ORDER BY p.listprice DESC, p.productid
LIMIT 10;
--B--windiw
WITH products_with_avg AS (
    SELECT
        p.productid,
        p.name,
        p.productsubcategoryid,
        p.listprice,
        ROUND(AVG(p.listprice) OVER (
            PARTITION BY p.productsubcategoryid
        ),2) AS avg_price
    FROM production.product p
    WHERE p.productsubcategoryid IS NOT NULL
)
SELECT
    pwa.name,
    ps.name AS subcategory_name,
    pwa.listprice,
    pwa.avg_price
FROM products_with_avg pwa
JOIN production.productsubcategory ps
    ON pwa.productsubcategoryid = ps.productsubcategoryid
WHERE pwa.listprice > pwa.avg_price
ORDER BY pwa.listprice DESC, pwa.productid
LIMIT 10;
--Q23**************************************************************
SELECT DISTINCT ON (ps.name)
	ps.name,
    p.name AS product_name,
    p.listprice
FROM production.product p
JOIN production.productsubcategory ps
    ON p.productsubcategoryid = ps.productsubcategoryid
WHERE p.productsubcategoryid IS NOT NULL
ORDER BY
    ps.name,
    p.listprice DESC,
    p.productid ASC;
--Q24************************************************************
--A
SELECT
    customerid,
    COUNT(*) AS order_count
FROM sales.salesorderheader
GROUP BY customerid
ORDER BY order_count DESC, customerid
LIMIT 10;
--B
SELECT
    soh.customerid,
    COALESCE(
        s.name,
        CONCAT_WS(' ', p.firstname, p.lastname)
    ) AS customer_name,
    COUNT(*) AS order_count
FROM sales.salesorderheader soh
JOIN sales.customer c
    ON soh.customerid = c.customerid
LEFT JOIN person.person p
    ON c.personid = p.businessentityid
LEFT JOIN sales.store s
    ON c.storeid = s.businessentityid
GROUP BY
    soh.customerid,
    s.name,
    p.firstname,
    p.lastname
ORDER BY
    order_count DESC,
	SUM(soh.totaldue) DESC
LIMIT 10;
--Q25**********************************************************************
SELECT
    p.name AS product_name,
    TO_CHAR( DATE_TRUNC('quarter', soh.orderdate), 'YYYY-"Q"Q') AS sales_quarter,
    SUM(
        sod.orderqty *
        (sod.unitprice - sod.unitpricediscount)
    ) AS total_revenue
FROM sales.salesorderheader soh
JOIN sales.salesorderdetail sod
    ON soh.salesorderid = sod.salesorderid
JOIN production.product p
    ON sod.productid = p.productid
WHERE soh.orderdate >= DATE '2024-01-01'
  AND soh.orderdate < DATE '2025-01-01'
GROUP BY
    p.productid,
    p.name,
    DATE_TRUNC('quarter', soh.orderdate)
ORDER BY
    sales_quarter,
    total_revenue DESC;
--Q26******************************************************************************
--A
SELECT
    pc.name AS category_name,
    p.name AS product_name,
    ROUND(SUM(
    sod.orderqty *
    sod.unitprice *
    (1 - sod.unitpricediscount)
),2) AS revenue
FROM sales.salesorderheader soh
JOIN sales.salesorderdetail sod
    ON soh.salesorderid = sod.salesorderid
JOIN production.product p
    ON sod.productid = p.productid
JOIN production.productsubcategory ps
    ON p.productsubcategoryid = ps.productsubcategoryid
JOIN production.productcategory pc
    ON ps.productcategoryid = pc.productcategoryid
WHERE soh.orderdate >= DATE '2024-01-01'
  AND soh.orderdate < DATE '2025-01-01'
GROUP BY
    pc.productcategoryid,
    pc.name,
    p.productid,
    p.name
ORDER BY
    pc.name,
    revenue DESC;
--B
WITH product_revenue AS (
    SELECT
        pc.productcategoryid,
        pc.name AS category_name,
        p.productid,
        p.name AS product_name,
        SUM(
            sod.orderqty *
            sod.unitprice *
            (1 - sod.unitpricediscount)
        ) AS revenue
    FROM sales.salesorderheader soh
    JOIN sales.salesorderdetail sod
        ON soh.salesorderid = sod.salesorderid
    JOIN production.product p
        ON sod.productid = p.productid
    JOIN production.productsubcategory ps
        ON p.productsubcategoryid = ps.productsubcategoryid
    JOIN production.productcategory pc
        ON ps.productcategoryid = pc.productcategoryid
    WHERE soh.orderdate >= DATE '2024-01-01'
      AND soh.orderdate < DATE '2025-01-01'
    GROUP BY
        pc.productcategoryid,
        pc.name,
        p.productid,
        p.name
),
category_totals AS (
    SELECT
        *,
        SUM(revenue) OVER (
            PARTITION BY productcategoryid
        ) AS category_revenue
    FROM product_revenue
),
ranked_products AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY productcategoryid
            ORDER BY revenue DESC, productid
        ) AS product_rank
    FROM category_totals
)
SELECT
    category_name,
    product_name,
    ROUND(revenue,2),
    ROUND(
        (revenue * 100.0 / NULLIF(category_revenue, 0))::numeric,
        1
    ) AS revenue_share_percent
FROM ranked_products
WHERE product_rank = 1
ORDER BY revenue DESC;
--Q27**************************************************************
SELECT
    s.name AS store_name,
    COUNT(DISTINCT soh.salesorderid) AS total_orders
FROM sales.customer c
JOIN sales.salesorderheader soh
    ON c.customerid = soh.customerid
JOIN sales.store s
    ON c.storeid = s.businessentityid
WHERE soh.orderdate >= DATE '2024-01-01'
  AND soh.orderdate < DATE '2025-12-31'
GROUP BY
    c.storeid,
    s.name
HAVING COUNT(
    DISTINCT EXTRACT(YEAR FROM soh.orderdate)
) = 2
ORDER BY
    store_name ASC;
--Q28*******************************************************
SELECT
    t.name AS territory,

    ROUND(SUM(CASE
        WHEN EXTRACT(YEAR FROM h.orderdate) = 2022
        THEN h.totaldue ELSE 0
    END),0) AS revenue_2022,

    ROUND(SUM(CASE
        WHEN EXTRACT(YEAR FROM h.orderdate) = 2023
        THEN h.totaldue ELSE 0
    END),0) AS revenue_2023,

    ROUND(SUM(CASE
        WHEN EXTRACT(YEAR FROM h.orderdate) = 2024
        THEN h.totaldue ELSE 0
    END),0) AS revenue_2024,

    ROUND(SUM(CASE
        WHEN EXTRACT(YEAR FROM h.orderdate) = 2025
        THEN h.totaldue ELSE 0
    END),0) AS revenue_2025,

    ROUND(SUM(h.totaldue),0) AS total_revenue

FROM sales.salesorderheader h

JOIN sales.salesterritory t
    ON t.territoryid = h.territoryid

WHERE h.orderdate >= DATE '2022-01-01'
  AND h.orderdate < DATE '2026-01-01'

GROUP BY
    t.territoryid,
    t.name

ORDER BY
    total_revenue DESC;
--Q29****************************************************
--B
SELECT
    p.name AS main_product,
    c.name AS component_name,
    b.perassemblyqty AS required_quantity
FROM production.product p
JOIN production.billofmaterials b
    ON p.productid = b.productassemblyid
JOIN production.product c
    ON b.componentid = c.productid
WHERE p.name = 'Mountain-500 Black, 40'
  AND b.enddate IS NULL
ORDER BY c.name;
--C

--Q30***************************************************
WITH ranked_products AS (
    SELECT
        productid,
        name,
        listprice,
        NTILE(10) OVER (
            ORDER BY listprice DESC
        ) AS price_group
    FROM production.product
    WHERE listprice > 0
)

SELECT
    name,
    listprice
FROM ranked_products
WHERE price_group = 1
ORDER BY listprice DESC;
--******************************************************************



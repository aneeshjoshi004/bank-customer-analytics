CREATE database bank_analytics;
USE bank_analytics;
CREATE TABLE customers (
customer_id int primary key,
full_name varchar(100), 
age int, 
gender varchar(50),
city varchar(50),
occupation varchar(50),
join_date DATE,
credit_score int
);
CREATE TABLE accounts (
account_id int primary key,
customer_id int, 
account_type varchar(50),
open_date DATE,
balance DECIMAL(12,2),
status varchar(50),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE transactions (
transaction_id int primary key,
account_id int,
txn_date DATE,
txn_type varchar(50),
amount DECIMAL(12,2), 
category varchar(50),
channel varchar(50),	
FOREIGN KEY(account_id) REFERENCES accounts(account_id)
);
CREATE TABLE loans (
loan_id int primary key,
customer_id int,
loan_type varchar(50),
amount decimal(12,2),
interest_rate decimal(4,2),
tenure_months int,
start_date DATE,
status varchar(50),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE customer_support (
ticket_id int primary key,
customer_id int,
issue_type varchar(50),
raised_date DATE,
resolved_date DATE NULL,
satisfaction int NULL,
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
SHOW TABLES
SHOW DATABASES;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM accounts;
SELECT COUNT(*) FROM transactions;
SELECT COUNT(*) FROM loans;
SELECT COUNT(*) FROM customer_support;
SELECT * FROM customer_support;
INSERT INTO customer_support VALUES (304, 6, 'Transaction Dispute', '2024-01-25', NULL, NULL);
INSERT INTO customer_support VALUES (307, 10, 'Card Issue', '2024-02-15', NULL, NULL);
INSERT INTO customer_support VALUES (311, 3, 'Transaction Dispute', '2024-02-28', NULL, NULL);
INSERT INTO customer_support VALUES (312, 6, 'Netbanking Access', '2024-03-05', NULL, NULL);
SELECT COUNT(*) FROM customer_support;
SELECT ticket_id FROM customer_support ORDER BY ticket_id;
SELECT * FROM customer_support WHERE ticket_id = 304;
INSERT INTO customer_support VALUES (304, 6, 'Transaction Dispute', '2024-01-25', NULL, NULL);
SELECT COUNT(*) FROM customer_support;
SELECT * FROM customers LIMIT 5;
SELECT c.full_name,a.account_type, a.balance
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id;
SELECT c.full_name,c.city, SUM(a.balance) as Total_balance,
CASE
WHEN SUM(a.balance)>= 500000 THEN 'High Value'
WHEN SUM(a.balance)>+ 100000 THEN 'Mid Value'
ELSE 'Low Value'
END AS customer_segment
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.full_name, c.city

SELECT YEAR(t.txn_date) AS txn_year,
	   MONTH(t.txn_date) AS txn_month,
       COUNT(t.transaction_id) AS total_transactions,
       SUM(CASE WHEN txn_type = 'Credit' THEN amount ELSE 0 END) AS total_credits,
	   SUM(CASE WHEN txn_type = 'Debit' THEN amount ELSE 0 END) AS total_debits
FROM transactions t
GROUP BY txn_year, txn_month
ORDER BY txn_year, txn_month;
SELECT t.category,
COUNT(t.transaction_id) AS num_transactions,
SUM(t.amount) AS total_amount
FROM transactions t
WHERE t.txn_type = 'Debit'
GROUP BY t.category
ORDER BY total_amount DESC
SELECT c.customer_id, c.full_name, c.credit_score, c.occupation, l.loan_type, l.amount, l.status AS loan_status
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
WHERE l.status = 'Defaulted'
	OR c.credit_score < 700
ORDER BY c.credit_score ASC
SELECT c.full_name, a.account_type, a.balance, a.status, MAX(t.txn_date) AS last_transaction_date
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.full_name, a.account_id, a.account_type, a.balance, a.status
HAVING a.status = 'Dormant'
ORDER BY last_transaction_date ASC;

SELECT t.channel,
	COUNT(t.transaction_id) AS num_transactions,
    SUM(t.amount) AS total_amount
FROM transactions t
GROUP BY t.channel
ORDER BY num_transactions DESC;

SELECT cs.issue_type,
	COUNT(cs.ticket_id) AS total_tickets,
    ROUND(AVG(DATEDIFF(cs.resolved_date, cs.raised_date)), 1) AS avg_resolution_days,
    ROUND(AVG(cs.satisfaction), 2) AS avg_satisfaction
FROM customer_support cs
GROUP BY cs.issue_type
ORDER BY avg_resolution_days DESC;

SELECT c.customer_id, c.full_name, c.age, c.occupation, c.credit_score,
	SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.status = 'Active'
	AND c.customer_id NOT IN (
		SELECT DISTINCT customer_id
        FROM loans
        WHERE status = 'Active'
	)
	AND c.credit_score >= 700
GROUP BY c.customer_id, c.full_name, c.age, c.occupation, c.credit_score
HAVING SUM(a.balance) >= 50000
ORDER BY total_balance DESC

SELECT c.customer_id, c.full_name, c.occupation,
       COUNT(a.account_id) AS num_accounts,
       GROUP_CONCAT(a.account_type) AS account_types,
       SUM(a.balance) AS total_balance
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.full_name, c.occupation
HAVING COUNT(a.account_id) > 1
ORDER BY num_accounts DESC;

SELECT c.customer_id, c.full_name, c.credit_score,
       ROUND(SUM(DISTINCT a.balance), 2) AS total_deposits,
       ROUND(SUM(l.amount * l.interest_rate / 100), 2) AS estimated_interest,
       ROUND(
           SUM(DISTINCT a.balance) + 
           COALESCE(SUM(l.amount * l.interest_rate / 100), 0)
       , 2) AS estimated_clv
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN loans l ON c.customer_id = l.customer_id AND l.status = 'Active'
WHERE a.status = 'Active'
GROUP BY c.customer_id, c.full_name, c.credit_score
ORDER BY estimated_clv DESC;

SELECT c.customer_id, c.full_name, c.city,
       COUNT(t.transaction_id)         AS total_transactions,
       SUM(t.amount)                   AS total_amount,
       RANK() OVER (
           ORDER BY SUM(t.amount) DESC
       )                               AS overall_rank,
       RANK() OVER (
           PARTITION BY c.city
           ORDER BY SUM(t.amount) DESC
       )                               AS rank_within_city
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY overall_rank;

WITH monthly_credits AS (
    SELECT
        a.customer_id,
        YEAR(t.txn_date)    AS yr,
        MONTH(t.txn_date)   AS mth,
        SUM(t.amount)       AS monthly_credit
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE t.txn_type = 'Credit'
    GROUP BY a.customer_id, YEAR(t.txn_date), MONTH(t.txn_date)
)
SELECT
    mc.customer_id,
    c.full_name,
    mc.yr,
    mc.mth,
    mc.monthly_credit,
    SUM(mc.monthly_credit) OVER (
        PARTITION BY mc.customer_id
        ORDER BY mc.yr, mc.mth
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_credits
FROM monthly_credits mc
JOIN customers c ON mc.customer_id = c.customer_id
ORDER BY mc.customer_id, mc.yr, mc.mth;

WITH monthly_spend AS (
    SELECT
        a.customer_id,
        YEAR(t.txn_date)    AS yr,
        MONTH(t.txn_date)   AS mth,
        SUM(t.amount)       AS monthly_debit
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE t.txn_type = 'Debit'
    GROUP BY a.customer_id, YEAR(t.txn_date), MONTH(t.txn_date)
),
spend_with_lag AS (
    SELECT
        ms.customer_id,
        ms.yr,
        ms.mth,
        ms.monthly_debit,
        LAG(ms.monthly_debit) OVER (
            PARTITION BY ms.customer_id
            ORDER BY ms.yr, ms.mth
        ) AS prev_month_debit
    FROM monthly_spend ms
)
SELECT
    swl.customer_id,
    c.full_name,
    swl.yr,
    swl.mth,
    swl.monthly_debit,
    swl.prev_month_debit,
    ROUND(
        (swl.monthly_debit - swl.prev_month_debit)
        / swl.prev_month_debit * 100,
    2) AS mom_growth_pct
FROM spend_with_lag swl
JOIN customers c ON swl.customer_id = c.customer_id
WHERE swl.prev_month_debit IS NOT NULL
  AND swl.monthly_debit > swl.prev_month_debit
ORDER BY mom_growth_pct DESC;

WITH complaint_count AS (
    SELECT customer_id, COUNT(*) AS num_complaints
    FROM customer_support
    GROUP BY customer_id
),
account_status AS (
    SELECT customer_id,
           SUM(CASE WHEN status = 'Dormant' THEN 1 ELSE 0 END) AS dormant_accounts,
           COUNT(*) AS total_accounts
    FROM accounts
    GROUP BY customer_id
),
loan_defaults AS (
    SELECT customer_id, COUNT(*) AS num_defaults
    FROM loans
    WHERE status = 'Defaulted'
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.full_name,
    c.credit_score,
    COALESCE(cc.num_complaints, 0)   AS complaints,
    COALESCE(ld.num_defaults, 0)     AS loan_defaults,
    COALESCE(ac.dormant_accounts, 0) AS dormant_accts,
    (
        CASE WHEN c.credit_score < 600                      THEN 3 ELSE 0 END +
        CASE WHEN COALESCE(cc.num_complaints, 0) >= 2       THEN 2 ELSE 0 END +
        CASE WHEN COALESCE(ld.num_defaults, 0) >= 1         THEN 4 ELSE 0 END +
        CASE WHEN COALESCE(ac.dormant_accounts, 0) >= 1     THEN 1 ELSE 0 END
    )                                                        AS churn_risk_score,
    CASE
        WHEN (
            CASE WHEN c.credit_score < 600              THEN 3 ELSE 0 END +
            CASE WHEN COALESCE(cc.num_complaints,0) >=2 THEN 2 ELSE 0 END +
            CASE WHEN COALESCE(ld.num_defaults,0) >=1   THEN 4 ELSE 0 END +
            CASE WHEN COALESCE(ac.dormant_accounts,0)>=1 THEN 1 ELSE 0 END
        ) >= 5 THEN 'High Risk'
        WHEN (
            CASE WHEN c.credit_score < 600              THEN 3 ELSE 0 END +
            CASE WHEN COALESCE(cc.num_complaints,0) >=2 THEN 2 ELSE 0 END +
            CASE WHEN COALESCE(ld.num_defaults,0) >=1   THEN 4 ELSE 0 END +
            CASE WHEN COALESCE(ac.dormant_accounts,0)>=1 THEN 1 ELSE 0 END
        ) >= 2 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END                                                      AS churn_risk_label
FROM customers c
LEFT JOIN complaint_count cc ON c.customer_id = cc.customer_id
LEFT JOIN loan_defaults   ld ON c.customer_id = ld.customer_id
LEFT JOIN account_status  ac ON c.customer_id = ac.customer_id
ORDER BY churn_risk_score DESC;

WITH ranked_spenders AS (
    SELECT
        c.city,
        c.full_name,
        SUM(t.amount)   AS total_spend,
        DENSE_RANK() OVER (
            PARTITION BY c.city
            ORDER BY SUM(t.amount) DESC
        )               AS city_rank
    FROM customers c
    JOIN accounts a     ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id  = t.account_id
    WHERE t.txn_type = 'Debit'
    GROUP BY c.city, c.customer_id, c.full_name
)
SELECT city, full_name, total_spend, city_rank
FROM ranked_spenders
WHERE city_rank <= 3
ORDER BY city, city_rank;

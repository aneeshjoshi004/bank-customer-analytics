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
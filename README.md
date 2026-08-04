# Bank Customer Analytics | MySQL

## About
End-to-end SQL analytics project simulating real-world banking operations. 
Designed a normalized relational database from scratch and wrote 15 business-driven 
queries covering customer segmentation, risk profiling, churn detection and advanced 
window function analysis.

## Database Schema
5 interlinked tables with foreign key constraints:
- **customers** — demographics and credit scores
- **accounts** — savings, current and fixed deposit accounts
- **transactions** — credits and debits across channels
- **loans** — home, personal, auto and education loans
- **customer_support** — complaint tickets and satisfaction scores

## Queries Covered
### Business Analysis
1. Customer Segmentation by Balance (High/Mid/Low Value)
2. Monthly Transaction Trend Analysis
3. Top Spending Categories
4. Loan Default Risk Profiling
5. Dormant Account Detection
6. Channel Usage Analysis (UPI vs ATM vs NetBanking vs Branch)
7. Support Ticket Resolution Analysis
8. Cross-Sell Opportunity Identification
9. Multi-Account Customer Analysis
10. Customer Lifetime Value Estimation

### Advanced SQL
11. Customer Ranking by Transaction Volume — RANK()
12. Running Total of Monthly Credits — SUM() OVER
13. Month-over-Month Spend Growth — LAG()
14. Churn Risk Scoring — Multi-CTE
15. Top 3 Spenders per City — DENSE_RANK()

## Tech Stack
MySQL 8.0

/*=============================================================================
  BANC OF CALIFORNIA INTELLIGENCE AGENT
  Semantic View Creation
  
  Purpose: Creates the semantic view for natural language querying
  Warehouse: BANC_OF_CAL_WH
=============================================================================*/

USE WAREHOUSE BANC_OF_CAL_WH;
USE DATABASE BANC_OF_CAL_DB;
USE SCHEMA ANALYTICS;

CREATE OR REPLACE SEMANTIC VIEW BANC_OF_CAL_SEMANTIC_VIEW
  TABLES (
    -- Customers
    customers AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.CUSTOMERS
      PRIMARY KEY (CUSTOMER_ID)
      WITH SYNONYMS ('client', 'account holder', 'member', 'depositor', 'borrower')
      COMMENT = 'Bank customers including individuals and businesses with demographic and relationship details'
    ),

    -- Accounts
    accounts AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.ACCOUNTS
      PRIMARY KEY (ACCOUNT_ID)
      WITH SYNONYMS ('deposit account', 'bank account', 'checking', 'savings', 'money market')
      COMMENT = 'Customer deposit accounts including checking, savings, and money market accounts'
    ),

    -- Transactions
    transactions AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.TRANSACTIONS
      PRIMARY KEY (TRANSACTION_ID)
      WITH SYNONYMS ('payment', 'transfer', 'deposit', 'withdrawal', 'wire', 'activity')
      COMMENT = 'Financial transactions across all accounts including deposits, withdrawals, transfers, and payments'
    ),

    -- Loans
    loans AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.LOANS
      PRIMARY KEY (LOAN_ID)
      WITH SYNONYMS ('credit facility', 'line of credit', 'mortgage', 'commercial loan', 'SBA loan')
      COMMENT = 'Loan portfolio including commercial, SBA, real estate, and consumer loans'
    ),

    -- Loan Payments
    loan_payments AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.LOAN_PAYMENTS
      PRIMARY KEY (PAYMENT_ID)
      WITH SYNONYMS ('loan installment', 'repayment', 'amortization payment', 'debt service')
      COMMENT = 'Loan payment history including principal, interest, and escrow components'
    ),

    -- Compliance Events
    compliance_events AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS
      PRIMARY KEY (EVENT_ID)
      WITH SYNONYMS ('regulatory event', 'BSA alert', 'AML flag', 'CTR', 'SAR', 'compliance issue')
      COMMENT = 'Compliance and regulatory events including BSA/AML alerts, CTRs, SARs, and audit findings'
    ),

    -- Risk Assessments
    risk_assessments AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.RISK_ASSESSMENTS
      PRIMARY KEY (ASSESSMENT_ID)
      WITH SYNONYMS ('risk review', 'risk evaluation', 'credit review', 'risk scoring')
      COMMENT = 'Risk assessments for customers and accounts including credit, operational, and compliance risk'
    ),

    -- Support Cases
    support_cases AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.SUPPORT_CASES
      PRIMARY KEY (CASE_ID)
      WITH SYNONYMS ('ticket', 'service request', 'complaint', 'inquiry', 'customer issue')
      COMMENT = 'Customer support cases including inquiries, complaints, and service requests'
    ),

    -- Branches
    branches AS (
      SELECT *
      FROM BANC_OF_CAL_DB.RAW.BRANCHES
      PRIMARY KEY (BRANCH_ID)
      WITH SYNONYMS ('office', 'location', 'banking center', 'financial center')
      COMMENT = 'Branch locations across California'
    )
  )

  RELATIONSHIPS (
    -- Customer to Accounts
    accounts.CUSTOMER_ID REFERENCES customers.CUSTOMER_ID
      COMMENT = 'Each account belongs to one customer; a customer may have multiple accounts',

    -- Account to Transactions
    transactions.ACCOUNT_ID REFERENCES accounts.ACCOUNT_ID
      COMMENT = 'Each transaction is associated with one account',

    -- Customer to Loans
    loans.CUSTOMER_ID REFERENCES customers.CUSTOMER_ID
      COMMENT = 'Each loan belongs to one customer; a customer may have multiple loans',

    -- Loan to Loan Payments
    loan_payments.LOAN_ID REFERENCES loans.LOAN_ID
      COMMENT = 'Each payment is applied to one loan; a loan has many payments over time',

    -- Customer to Compliance Events
    compliance_events.CUSTOMER_ID REFERENCES customers.CUSTOMER_ID
      COMMENT = 'Compliance events are associated with specific customers',

    -- Customer to Risk Assessments
    risk_assessments.CUSTOMER_ID REFERENCES customers.CUSTOMER_ID
      COMMENT = 'Risk assessments are performed on specific customers',

    -- Customer to Support Cases
    support_cases.CUSTOMER_ID REFERENCES customers.CUSTOMER_ID
      COMMENT = 'Support cases are opened by or on behalf of customers',

    -- Account to Branches
    accounts.BRANCH_ID REFERENCES branches.BRANCH_ID
      COMMENT = 'Each account is assigned to a home branch',

    -- Transactions to Branches
    transactions.BRANCH_ID REFERENCES branches.BRANCH_ID
      COMMENT = 'Branch-originated transactions reference the originating branch',

    -- Loans to Branches
    loans.BRANCH_ID REFERENCES branches.BRANCH_ID
      COMMENT = 'Each loan is originated at a specific branch',

    -- Compliance Events to Accounts
    compliance_events.ACCOUNT_ID REFERENCES accounts.ACCOUNT_ID
      COMMENT = 'Compliance events may be linked to specific accounts',

    -- Risk Assessments to Loans
    risk_assessments.LOAN_ID REFERENCES loans.LOAN_ID
      COMMENT = 'Risk assessments may be associated with specific loans'
  )

  FACTS (
    -- Transaction absolute amount
    transactions.ABSOLUTE_AMOUNT
      WITH SYNONYMS ('transaction size', 'dollar amount', 'payment amount')
      COMMENT = 'Absolute value of the transaction amount regardless of direction',

    -- Credit indicator
    transactions.IS_CREDIT
      WITH SYNONYMS ('incoming', 'deposit indicator', 'inflow')
      COMMENT = 'Boolean flag indicating whether the transaction is a credit (money in)',

    -- Debit indicator
    transactions.IS_DEBIT
      WITH SYNONYMS ('outgoing', 'withdrawal indicator', 'outflow')
      COMMENT = 'Boolean flag indicating whether the transaction is a debit (money out)',

    -- Principal paid on loan payments
    loan_payments.PRINCIPAL_PAID
      WITH SYNONYMS ('principal reduction', 'principal portion', 'paydown amount')
      COMMENT = 'Dollar amount of the payment applied to loan principal',

    -- Paydown percentage
    loan_payments.PAYDOWN_PCT
      WITH SYNONYMS ('principal percentage', 'paydown ratio', 'amortization rate')
      COMMENT = 'Percentage of the payment that was applied to principal versus interest',

    -- Customer tenure
    customers.TENURE_YEARS
      WITH SYNONYMS ('relationship length', 'years as customer', 'loyalty years')
      COMMENT = 'Number of years the customer has been with Banc of California',

    -- Customer age
    customers.AGE
      WITH SYNONYMS ('customer age', 'years old')
      COMMENT = 'Age of the customer in years'
  )

  DIMENSIONS (
    -- Customer dimensions
    customers.NAME
      WITH SYNONYMS ('customer name', 'full name', 'client name')
      COMMENT = 'Full name of the customer',

    customers.SEGMENT
      WITH SYNONYMS ('customer segment', 'client tier', 'business segment', 'market segment')
      COMMENT = 'Customer segment classification such as commercial, small business, or consumer',

    customers.STATE
      WITH SYNONYMS ('customer state', 'state of residence', 'home state')
      COMMENT = 'US state where the customer is located',

    customers.CITY
      WITH SYNONYMS ('customer city', 'city of residence', 'home city')
      COMMENT = 'City where the customer is located',

    customers.RISK_RATING
      WITH SYNONYMS ('customer risk level', 'CRA rating', 'risk score')
      COMMENT = 'Overall risk rating assigned to the customer',

    customers.KYC_STATUS
      WITH SYNONYMS ('know your customer status', 'identity verification', 'KYC state')
      COMMENT = 'Current KYC verification status of the customer',

    customers.EMPLOYMENT_STATUS
      WITH SYNONYMS ('job status', 'work status', 'employment type')
      COMMENT = 'Employment status of the customer such as employed, self-employed, or retired',

    customers.PREFERRED_LANGUAGE
      WITH SYNONYMS ('language', 'communication language', 'primary language')
      COMMENT = 'Preferred language for customer communications',

    customers.SINCE_DATE
      WITH SYNONYMS ('customer since', 'relationship start date', 'onboarding date', 'join date')
      COMMENT = 'Date the customer first established a relationship with the bank',

    customers.IS_ACTIVE
      WITH SYNONYMS ('active status', 'current customer', 'active flag')
      COMMENT = 'Whether the customer currently has an active relationship with the bank',

    -- Account dimensions
    accounts.TYPE
      WITH SYNONYMS ('account type', 'product type', 'deposit type')
      COMMENT = 'Type of account such as checking, savings, money market, or CD',

    accounts.STATUS
      WITH SYNONYMS ('account status', 'account state', 'open or closed')
      COMMENT = 'Current status of the account such as active, dormant, or closed',

    accounts.BRANCH_NAME
      WITH SYNONYMS ('home branch', 'account branch', 'servicing branch')
      COMMENT = 'Name of the branch where the account is domiciled',

    accounts.BRANCH_STATE
      WITH SYNONYMS ('branch state', 'account state location')
      COMMENT = 'State where the account home branch is located',

    accounts.OPENED_DATE
      WITH SYNONYMS ('account open date', 'date opened', 'inception date')
      COMMENT = 'Date the account was originally opened',

    -- Transaction dimensions
    transactions.TYPE
      WITH SYNONYMS ('transaction type', 'txn type', 'activity type')
      COMMENT = 'Type of transaction such as deposit, withdrawal, transfer, or wire',

    transactions.CATEGORY
      WITH SYNONYMS ('transaction category', 'spending category', 'txn category')
      COMMENT = 'Category classification of the transaction such as payroll, rent, or utilities',

    transactions.DATE
      WITH SYNONYMS ('transaction date', 'posting date', 'activity date')
      COMMENT = 'Date the transaction was posted',

    transactions.MONTH
      WITH SYNONYMS ('transaction month', 'posting month', 'activity month')
      COMMENT = 'Month in which the transaction occurred',

    transactions.CHANNEL
      WITH SYNONYMS ('transaction channel', 'origination channel', 'banking channel')
      COMMENT = 'Channel through which the transaction was initiated such as branch, online, mobile, or ATM',

    transactions.MERCHANT_NAME
      WITH SYNONYMS ('payee', 'vendor', 'recipient', 'merchant')
      COMMENT = 'Name of the merchant or counterparty in the transaction',

    transactions.IS_FLAGGED
      WITH SYNONYMS ('flagged', 'suspicious', 'alert flag', 'fraud flag')
      COMMENT = 'Whether the transaction has been flagged for review or investigation',

    -- Loan dimensions
    loans.TYPE
      WITH SYNONYMS ('loan type', 'credit type', 'facility type', 'product')
      COMMENT = 'Type of loan such as commercial real estate, SBA, term loan, or line of credit',

    loans.PURPOSE
      WITH SYNONYMS ('loan purpose', 'use of proceeds', 'reason for loan')
      COMMENT = 'Stated purpose of the loan such as working capital, equipment purchase, or real estate acquisition',

    loans.RATE_TYPE
      WITH SYNONYMS ('interest rate type', 'fixed or variable', 'rate structure')
      COMMENT = 'Whether the loan has a fixed or variable interest rate',

    loans.DELINQUENCY_STATUS
      WITH SYNONYMS ('past due status', 'delinquency', 'days past due category', 'DPD status')
      COMMENT = 'Current delinquency status such as current, 30 DPD, 60 DPD, 90+ DPD, or default',

    loans.RISK_GRADE
      WITH SYNONYMS ('loan grade', 'credit grade', 'internal rating', 'loan risk rating')
      COMMENT = 'Internal risk grade assigned to the loan',

    loans.STATUS
      WITH SYNONYMS ('loan status', 'facility status', 'loan state')
      COMMENT = 'Current status of the loan such as active, paid off, charged off, or in workout',

    loans.COLLATERAL_TYPE
      WITH SYNONYMS ('security type', 'pledged asset', 'collateral category')
      COMMENT = 'Type of collateral securing the loan such as real estate, equipment, or inventory',

    loans.ORIGINATION_DATE
      WITH SYNONYMS ('loan date', 'booking date', 'funded date', 'close date')
      COMMENT = 'Date the loan was originated and funded',

    -- Compliance event dimensions
    compliance_events.EVENT_TYPE
      WITH SYNONYMS ('compliance type', 'alert type', 'filing type')
      COMMENT = 'Type of compliance event such as CTR, SAR, or AML alert',

    compliance_events.EVENT_CATEGORY
      WITH SYNONYMS ('compliance category', 'regulatory category', 'event classification')
      COMMENT = 'Category of the compliance event such as BSA, AML, fraud, or sanctions',

    compliance_events.SEVERITY
      WITH SYNONYMS ('event severity', 'risk level', 'priority level', 'criticality')
      COMMENT = 'Severity level of the compliance event such as low, medium, high, or critical',

    compliance_events.STATUS
      WITH SYNONYMS ('event status', 'case status', 'resolution status')
      COMMENT = 'Current status of the compliance event such as open, under review, escalated, or closed',

    compliance_events.REGULATORY_FRAMEWORK
      WITH SYNONYMS ('regulation', 'regulatory body', 'compliance framework', 'governing rule')
      COMMENT = 'Regulatory framework applicable to the event such as BSA, OFAC, Reg E, or UDAAP',

    compliance_events.DETECTED_DATE
      WITH SYNONYMS ('detection date', 'alert date', 'identified date', 'discovery date')
      COMMENT = 'Date the compliance event was first detected or identified',

    compliance_events.SAR_FILED
      WITH SYNONYMS ('SAR submitted', 'suspicious activity report filed', 'SAR flag')
      COMMENT = 'Whether a Suspicious Activity Report was filed for this event',

    -- Risk assessment dimensions
    risk_assessments.ASSESSMENT_TYPE
      WITH SYNONYMS ('review type', 'risk review type', 'evaluation type')
      COMMENT = 'Type of risk assessment such as annual review, triggered review, or new relationship',

    risk_assessments.RISK_CATEGORY
      WITH SYNONYMS ('risk type', 'risk domain', 'risk area')
      COMMENT = 'Category of risk being assessed such as credit, operational, compliance, or market',

    risk_assessments.RISK_RATING_LEVEL
      WITH SYNONYMS ('risk level', 'assessment rating', 'risk tier')
      COMMENT = 'Resulting risk rating from the assessment such as low, moderate, elevated, or high',

    risk_assessments.STATUS
      WITH SYNONYMS ('assessment status', 'review status', 'evaluation state')
      COMMENT = 'Current status of the risk assessment such as pending, in progress, completed, or expired',

    -- Support case dimensions
    support_cases.CATEGORY
      WITH SYNONYMS ('case category', 'issue type', 'request type', 'problem category')
      COMMENT = 'Category of the support case such as account inquiry, dispute, or service request',

    support_cases.PRIORITY
      WITH SYNONYMS ('case priority', 'urgency', 'severity level')
      COMMENT = 'Priority level of the support case such as low, medium, high, or critical',

    support_cases.STATUS
      WITH SYNONYMS ('case status', 'ticket status', 'resolution state')
      COMMENT = 'Current status of the support case such as open, in progress, pending, or resolved',

    support_cases.CHANNEL
      WITH SYNONYMS ('contact channel', 'intake channel', 'communication method')
      COMMENT = 'Channel through which the support case was opened such as phone, email, chat, or branch',

    support_cases.OPENED_DATE
      WITH SYNONYMS ('case date', 'created date', 'submitted date', 'intake date')
      COMMENT = 'Date the support case was opened',

    -- Branch dimensions
    branches.REGION
      WITH SYNONYMS ('branch region', 'market area', 'geographic region')
      COMMENT = 'Geographic region where the branch is located',

    branches.CITY
      WITH SYNONYMS ('branch city', 'branch location city')
      COMMENT = 'City where the branch is located',

    branches.STATE
      WITH SYNONYMS ('branch state', 'branch location state')
      COMMENT = 'State where the branch is located'
  )

  METRICS (
    -- Customer metrics
    "Total Customers" AS COUNT(DISTINCT customers.CUSTOMER_ID)
      WITH SYNONYMS ('customer count', 'number of clients', 'client base size')
      COMMENT = 'Total number of unique customers',

    "Active Customers" AS COUNT(DISTINCT customers.CUSTOMER_ID) FILTER (WHERE customers.IS_ACTIVE = TRUE)
      WITH SYNONYMS ('active client count', 'current customers')
      COMMENT = 'Number of customers with active status',

    "Average Customer Tenure" AS AVG(customers.TENURE_YEARS)
      WITH SYNONYMS ('avg tenure', 'average relationship length', 'mean years as customer')
      COMMENT = 'Average number of years customers have been with the bank',

    -- Account metrics
    "Total Accounts" AS COUNT(DISTINCT accounts.ACCOUNT_ID)
      WITH SYNONYMS ('account count', 'number of accounts')
      COMMENT = 'Total number of deposit accounts',

    "Average Account Balance" AS AVG(accounts.BALANCE)
      WITH SYNONYMS ('avg balance', 'mean account balance', 'average deposits')
      COMMENT = 'Average balance across all accounts',

    "Total Deposits" AS SUM(accounts.BALANCE)
      WITH SYNONYMS ('total balances', 'aggregate deposits', 'deposit base')
      COMMENT = 'Sum of all account balances representing total deposit base',

    -- Transaction metrics
    "Total Transactions" AS COUNT(DISTINCT transactions.TRANSACTION_ID)
      WITH SYNONYMS ('transaction count', 'number of transactions', 'activity volume')
      COMMENT = 'Total number of transactions',

    "Total Transaction Volume" AS SUM(transactions.ABSOLUTE_AMOUNT)
      WITH SYNONYMS ('transaction volume', 'total dollar volume', 'aggregate activity')
      COMMENT = 'Total dollar volume of all transactions',

    "Average Transaction Amount" AS AVG(transactions.ABSOLUTE_AMOUNT)
      WITH SYNONYMS ('avg transaction', 'mean transaction size', 'average payment')
      COMMENT = 'Average dollar amount per transaction',

    "Flagged Transaction Count" AS COUNT(DISTINCT transactions.TRANSACTION_ID) FILTER (WHERE transactions.IS_FLAGGED = TRUE)
      WITH SYNONYMS ('flagged count', 'suspicious transactions', 'alert count')
      COMMENT = 'Number of transactions flagged for review',

    -- Loan metrics
    "Total Loans" AS COUNT(DISTINCT loans.LOAN_ID)
      WITH SYNONYMS ('loan count', 'number of loans', 'portfolio count')
      COMMENT = 'Total number of loans in the portfolio',

    "Total Loan Portfolio" AS SUM(loans.OUTSTANDING_BALANCE)
      WITH SYNONYMS ('loan book', 'total outstanding', 'portfolio balance', 'loan exposure')
      COMMENT = 'Total outstanding balance of all loans',

    "Average Loan Size" AS AVG(loans.ORIGINAL_AMOUNT)
      WITH SYNONYMS ('avg loan amount', 'mean loan size', 'average origination')
      COMMENT = 'Average original loan amount at origination',

    "Average Interest Rate" AS AVG(loans.INTEREST_RATE)
      WITH SYNONYMS ('avg rate', 'mean interest rate', 'portfolio yield')
      COMMENT = 'Average interest rate across the loan portfolio',

    "Delinquent Loans" AS COUNT(DISTINCT loans.LOAN_ID) FILTER (WHERE loans.DELINQUENCY_STATUS != 'Current')
      WITH SYNONYMS ('past due loans', 'delinquent count', 'problem loans')
      COMMENT = 'Number of loans that are past due',

    -- Loan payment metrics
    "Total Principal Collected" AS SUM(loan_payments.PRINCIPAL_PAID)
      WITH SYNONYMS ('principal payments', 'total paydown', 'principal collected')
      COMMENT = 'Total principal dollars collected across all loan payments',

    "Total Payments Collected" AS SUM(loan_payments.AMOUNT)
      WITH SYNONYMS ('payment volume', 'collections total', 'debt service collected')
      COMMENT = 'Total dollar amount of all loan payments collected',

    "Average Payment Amount" AS AVG(loan_payments.AMOUNT)
      WITH SYNONYMS ('avg payment', 'mean installment', 'average debt service')
      COMMENT = 'Average loan payment amount',

    -- Compliance metrics
    "Total Compliance Events" AS COUNT(DISTINCT compliance_events.EVENT_ID)
      WITH SYNONYMS ('compliance count', 'regulatory events', 'alert total')
      COMMENT = 'Total number of compliance events recorded',

    "Open Compliance Events" AS COUNT(DISTINCT compliance_events.EVENT_ID) FILTER (WHERE compliance_events.STATUS = 'Open')
      WITH SYNONYMS ('open alerts', 'unresolved compliance', 'pending events')
      COMMENT = 'Number of compliance events still open',

    "SARs Filed" AS COUNT(DISTINCT compliance_events.EVENT_ID) FILTER (WHERE compliance_events.SAR_FILED = TRUE)
      WITH SYNONYMS ('SAR count', 'suspicious activity reports', 'SAR filings')
      COMMENT = 'Number of Suspicious Activity Reports filed',

    "High Severity Events" AS COUNT(DISTINCT compliance_events.EVENT_ID) FILTER (WHERE compliance_events.SEVERITY IN ('High', 'Critical'))
      WITH SYNONYMS ('critical alerts', 'high priority events', 'severe compliance issues')
      COMMENT = 'Number of high or critical severity compliance events',

    -- Risk assessment metrics
    "Total Assessments" AS COUNT(DISTINCT risk_assessments.ASSESSMENT_ID)
      WITH SYNONYMS ('assessment count', 'reviews completed', 'risk evaluations')
      COMMENT = 'Total number of risk assessments performed',

    "High Risk Assessments" AS COUNT(DISTINCT risk_assessments.ASSESSMENT_ID) FILTER (WHERE risk_assessments.RISK_RATING_LEVEL IN ('High', 'Critical'))
      WITH SYNONYMS ('high risk count', 'elevated assessments', 'critical risk reviews')
      COMMENT = 'Number of assessments resulting in high or critical risk ratings',

    -- Support metrics
    "Total Support Cases" AS COUNT(DISTINCT support_cases.CASE_ID)
      WITH SYNONYMS ('case count', 'ticket count', 'support volume')
      COMMENT = 'Total number of support cases',

    "Open Support Cases" AS COUNT(DISTINCT support_cases.CASE_ID) FILTER (WHERE support_cases.STATUS = 'Open')
      WITH SYNONYMS ('open tickets', 'unresolved cases', 'pending cases')
      COMMENT = 'Number of support cases still open',

    "High Priority Cases" AS COUNT(DISTINCT support_cases.CASE_ID) FILTER (WHERE support_cases.PRIORITY IN ('High', 'Critical'))
      WITH SYNONYMS ('urgent cases', 'critical tickets', 'escalated cases')
      COMMENT = 'Number of high or critical priority support cases',

    -- Branch metrics
    "Total Branches" AS COUNT(DISTINCT branches.BRANCH_ID)
      WITH SYNONYMS ('branch count', 'number of locations', 'office count')
      COMMENT = 'Total number of bank branches',

    "Accounts Per Branch" AS COUNT(DISTINCT accounts.ACCOUNT_ID) / NULLIF(COUNT(DISTINCT branches.BRANCH_ID), 0)
      WITH SYNONYMS ('branch account density', 'avg accounts per location')
      COMMENT = 'Average number of accounts per branch',

    "Loans Per Branch" AS COUNT(DISTINCT loans.LOAN_ID) / NULLIF(COUNT(DISTINCT branches.BRANCH_ID), 0)
      WITH SYNONYMS ('branch loan density', 'avg loans per location')
      COMMENT = 'Average number of loans per branch'
  )

  COMMENT = 'Semantic view for Banc of California banking intelligence covering customers, accounts, transactions, loans, compliance, risk, support, and branch operations'

  AI_SQL_GENERATION (
    'You are a banking data analyst for Banc of California, a premier relationship-focused business bank headquartered in Santa Ana, California. When generating SQL, consider that this bank primarily serves commercial and small business clients. Use appropriate banking terminology and ensure all financial calculations follow standard banking conventions. When asked about performance, default to analyzing trends over time. When asked about risk, consider both credit risk and compliance risk dimensions.'
  )

  AI_QUESTION_CATEGORIZATION (
    'Categorize questions into: CUSTOMER_ANALYTICS (demographics, segments, tenure, retention), DEPOSIT_ANALYTICS (account balances, deposit trends, product mix), TRANSACTION_ANALYTICS (volume, patterns, channels, flagged activity), LOAN_PORTFOLIO (originations, balances, delinquency, rates), COMPLIANCE_RISK (BSA/AML, SARs, regulatory events, risk assessments), SUPPORT_OPERATIONS (case volumes, resolution, priorities), BRANCH_PERFORMANCE (regional metrics, branch comparisons). Use these categories to optimize query generation and provide contextual responses.'
  );

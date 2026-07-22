-- ============================================================================
-- BANC OF CALIFORNIA INTELLIGENCE AGENT
-- File: 09_ml_model_functions.sql
-- Execution Order: 9 of 10
-- Description: SQL UDFs for ontology resolution, customer analytics, and reporting
-- ============================================================================

USE DATABASE BANC_OF_CAL_DB;
USE SCHEMA ANALYTICS;
USE WAREHOUSE BANC_OF_CAL_WH;

-- ============================================================================
-- 1. FIBO Resolve Concept
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.FIBO_RESOLVE_CONCEPT(CONCEPT_TERM VARCHAR)
RETURNS OBJECT
AS
$$
    SELECT OBJECT_CONSTRUCT(
        'class_id', fc.CLASS_ID,
        'class_name', fc.CLASS_NAME,
        'domain', fc.DOMAIN,
        'subdomain', fc.SUBDOMAIN,
        'definition', fc.DEFINITION,
        'examples', fc.EXAMPLES,
        'synonyms', fc.SYNONYMS,
        'regulatory_context', fc.REGULATORY_CONTEXT,
        'iso_standard', fc.ISO_STANDARD,
        'data_elements', fc.DATA_ELEMENTS,
        'mappings', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'mapping_id', cm.MAPPING_ID,
                'source_system', cm.SOURCE_SYSTEM,
                'source_field', cm.SOURCE_FIELD,
                'mapping_type', cm.MAPPING_TYPE
            ))
            FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_CONCEPT_MAPPINGS cm
            WHERE cm.CLASS_ID = fc.CLASS_ID
        ),
        'regulatory_mappings', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'framework', rm.FRAMEWORK,
                'regulation', rm.REGULATION,
                'requirement', rm.REQUIREMENT,
                'compliance_level', rm.COMPLIANCE_LEVEL
            ))
            FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_REGULATORY_MAPPINGS rm
            WHERE rm.CLASS_ID = fc.CLASS_ID
        ),
        'relationships', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'relationship_type', r.RELATIONSHIP_TYPE,
                'target_class', tc.CLASS_NAME,
                'target_domain', tc.DOMAIN
            ))
            FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_RELATIONSHIPS r
            JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES tc
                ON r.TARGET_CLASS_ID = tc.CLASS_ID
            WHERE r.SOURCE_CLASS_ID = fc.CLASS_ID
        )
    )
    FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES fc
    WHERE LOWER(fc.CLASS_NAME) = LOWER(CONCEPT_TERM)
       OR LOWER(fc.SYNONYMS) LIKE '%' || LOWER(CONCEPT_TERM) || '%'
    LIMIT 1
$$;

-- ============================================================================
-- 2. FIBO Get Regulatory Requirements
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.FIBO_GET_REGULATORY_REQUIREMENTS(FRAMEWORK_NAME VARCHAR)
RETURNS ARRAY
AS
$$
    SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
        'class_name', fc.CLASS_NAME,
        'domain', fc.DOMAIN,
        'subdomain', fc.SUBDOMAIN,
        'definition', fc.DEFINITION,
        'framework', rm.FRAMEWORK,
        'regulation', rm.REGULATION,
        'requirement', rm.REQUIREMENT,
        'compliance_level', rm.COMPLIANCE_LEVEL,
        'effective_date', rm.EFFECTIVE_DATE
    ))
    FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_REGULATORY_MAPPINGS rm
    JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES fc
        ON rm.CLASS_ID = fc.CLASS_ID
    WHERE LOWER(rm.FRAMEWORK) = LOWER(FRAMEWORK_NAME)
$$;

-- ============================================================================
-- 3. FIBO Navigate Relationships
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.FIBO_NAVIGATE_RELATIONSHIPS(CLASS_NAME_INPUT VARCHAR)
RETURNS ARRAY
AS
$$
    SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
        'direction', rel.DIRECTION,
        'relationship_type', rel.RELATIONSHIP_TYPE,
        'related_class_name', rel.RELATED_CLASS_NAME,
        'related_domain', rel.RELATED_DOMAIN,
        'related_subdomain', rel.RELATED_SUBDOMAIN,
        'related_definition', rel.RELATED_DEFINITION
    ))
    FROM (
        SELECT
            'outgoing' AS DIRECTION,
            r.RELATIONSHIP_TYPE,
            tc.CLASS_NAME AS RELATED_CLASS_NAME,
            tc.DOMAIN AS RELATED_DOMAIN,
            tc.SUBDOMAIN AS RELATED_SUBDOMAIN,
            tc.DEFINITION AS RELATED_DEFINITION
        FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_RELATIONSHIPS r
        JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES sc
            ON r.SOURCE_CLASS_ID = sc.CLASS_ID
        JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES tc
            ON r.TARGET_CLASS_ID = tc.CLASS_ID
        WHERE LOWER(sc.CLASS_NAME) = LOWER(CLASS_NAME_INPUT)
        UNION ALL
        SELECT
            'incoming' AS DIRECTION,
            r.RELATIONSHIP_TYPE,
            sc.CLASS_NAME AS RELATED_CLASS_NAME,
            sc.DOMAIN AS RELATED_DOMAIN,
            sc.SUBDOMAIN AS RELATED_SUBDOMAIN,
            sc.DEFINITION AS RELATED_DEFINITION
        FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_RELATIONSHIPS r
        JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES sc
            ON r.SOURCE_CLASS_ID = sc.CLASS_ID
        JOIN BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES tc
            ON r.TARGET_CLASS_ID = tc.CLASS_ID
        WHERE LOWER(tc.CLASS_NAME) = LOWER(CLASS_NAME_INPUT)
    ) rel
$$;

-- ============================================================================
-- 4. Get Customer Risk Profile
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.GET_CUSTOMER_RISK_PROFILE(CUST_ID NUMBER)
RETURNS OBJECT
AS
$$
    SELECT OBJECT_CONSTRUCT(
        'customer', (
            SELECT OBJECT_CONSTRUCT(
                'customer_id', c.CUSTOMER_ID,
                'name', c.FIRST_NAME || ' ' || c.LAST_NAME,
                'segment', c.SEGMENT,
                'risk_rating', c.RISK_RATING,
                'kyc_status', c.KYC_STATUS,
                'onboarding_date', c.ONBOARDING_DATE,
                'relationship_manager', c.RELATIONSHIP_MANAGER
            )
            FROM BANC_OF_CAL_DB.RAW.CUSTOMERS c
            WHERE c.CUSTOMER_ID = CUST_ID
        ),
        'accounts', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'account_id', a.ACCOUNT_ID,
                'account_type', a.ACCOUNT_TYPE,
                'balance', a.BALANCE,
                'status', a.STATUS,
                'open_date', a.OPEN_DATE
            ))
            FROM BANC_OF_CAL_DB.RAW.ACCOUNTS a
            WHERE a.CUSTOMER_ID = CUST_ID
        ),
        'loans', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'loan_id', l.LOAN_ID,
                'loan_type', l.LOAN_TYPE,
                'original_amount', l.ORIGINAL_AMOUNT,
                'current_balance', l.CURRENT_BALANCE,
                'interest_rate', l.INTEREST_RATE,
                'status', l.STATUS,
                'delinquency_status', l.DELINQUENCY_STATUS
            ))
            FROM BANC_OF_CAL_DB.RAW.LOANS l
            WHERE l.CUSTOMER_ID = CUST_ID
        ),
        'compliance_events', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'event_id', ce.EVENT_ID,
                'event_type', ce.EVENT_TYPE,
                'event_category', ce.EVENT_CATEGORY,
                'severity', ce.SEVERITY,
                'status', ce.STATUS,
                'event_date', ce.EVENT_DATE,
                'regulatory_framework', ce.REGULATORY_FRAMEWORK
            ))
            FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS ce
            WHERE ce.CUSTOMER_ID = CUST_ID
        ),
        'risk_assessments', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'assessment_id', ra.ASSESSMENT_ID,
                'assessment_type', ra.ASSESSMENT_TYPE,
                'risk_score', ra.RISK_SCORE,
                'risk_level', ra.RISK_LEVEL,
                'assessment_date', ra.ASSESSMENT_DATE,
                'next_review_date', ra.NEXT_REVIEW_DATE
            ))
            FROM BANC_OF_CAL_DB.RAW.RISK_ASSESSMENTS ra
            WHERE ra.CUSTOMER_ID = CUST_ID
        ),
        'support_cases', (
            SELECT ARRAY_AGG(OBJECT_CONSTRUCT(
                'case_id', sc.CASE_ID,
                'category', sc.CATEGORY,
                'priority', sc.PRIORITY,
                'status', sc.STATUS,
                'created_date', sc.CREATED_DATE,
                'subject', sc.SUBJECT
            ))
            FROM BANC_OF_CAL_DB.RAW.SUPPORT_CASES sc
            WHERE sc.CUSTOMER_ID = CUST_ID
        )
    )
    FROM BANC_OF_CAL_DB.RAW.CUSTOMERS c
    WHERE c.CUSTOMER_ID = CUST_ID
    LIMIT 1
$$;

-- ============================================================================
-- 5. Get Portfolio Summary
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.GET_PORTFOLIO_SUMMARY()
RETURNS OBJECT
AS
$$
    SELECT OBJECT_CONSTRUCT(
        'total_customers', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.CUSTOMERS),
        'total_accounts', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.ACCOUNTS),
        'total_deposits', (SELECT SUM(BALANCE) FROM BANC_OF_CAL_DB.RAW.ACCOUNTS WHERE ACCOUNT_TYPE IN ('Checking', 'Savings', 'Money Market', 'CD')),
        'total_loans', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.LOANS),
        'total_loan_balance', (SELECT SUM(CURRENT_BALANCE) FROM BANC_OF_CAL_DB.RAW.LOANS),
        'total_transactions', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.TRANSACTIONS),
        'total_support_cases', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.SUPPORT_CASES),
        'total_compliance_events', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS),
        'customers_by_segment', (
            SELECT OBJECT_AGG(SEGMENT, CNT)
            FROM (SELECT SEGMENT, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.CUSTOMERS GROUP BY SEGMENT)
        ),
        'customers_by_risk_rating', (
            SELECT OBJECT_AGG(RISK_RATING, CNT)
            FROM (SELECT RISK_RATING, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.CUSTOMERS GROUP BY RISK_RATING)
        ),
        'accounts_by_type', (
            SELECT OBJECT_AGG(ACCOUNT_TYPE, CNT)
            FROM (SELECT ACCOUNT_TYPE, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.ACCOUNTS GROUP BY ACCOUNT_TYPE)
        ),
        'loans_by_type', (
            SELECT OBJECT_AGG(LOAN_TYPE, CNT)
            FROM (SELECT LOAN_TYPE, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.LOANS GROUP BY LOAN_TYPE)
        ),
        'avg_customer_balance', (SELECT AVG(BALANCE) FROM BANC_OF_CAL_DB.RAW.ACCOUNTS),
        'delinquent_loans', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.LOANS WHERE DELINQUENCY_STATUS != 'Current')
    )
$$;

-- ============================================================================
-- 6. Get Compliance Summary
-- ============================================================================

CREATE OR REPLACE FUNCTION BANC_OF_CAL_DB.ANALYTICS.GET_COMPLIANCE_SUMMARY()
RETURNS OBJECT
AS
$$
    SELECT OBJECT_CONSTRUCT(
        'total_events', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS),
        'open_events', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS WHERE STATUS IN ('Open', 'Under Review', 'In Progress')),
        'critical_events', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS WHERE SEVERITY = 'Critical'),
        'sars_filed', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS WHERE SAR_FILED = 'Yes'),
        'ctrs_filed', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS WHERE EVENT_TYPE = 'CTR Filing'),
        'events_by_category', (
            SELECT OBJECT_AGG(EVENT_CATEGORY, CNT)
            FROM (SELECT EVENT_CATEGORY, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS GROUP BY EVENT_CATEGORY)
        ),
        'events_by_severity', (
            SELECT OBJECT_AGG(SEVERITY, CNT)
            FROM (SELECT SEVERITY, COUNT(*) AS CNT FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS GROUP BY SEVERITY)
        ),
        'avg_resolution_days', (
            SELECT AVG(DATEDIFF('day', EVENT_DATE, RESOLUTION_DATE))
            FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS
            WHERE RESOLUTION_DATE IS NOT NULL
        ),
        'kyc_current', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.CUSTOMERS WHERE KYC_STATUS = 'Current'),
        'kyc_expired', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.CUSTOMERS WHERE KYC_STATUS = 'Expired'),
        'kyc_pending', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.CUSTOMERS WHERE KYC_STATUS = 'Pending Review'),
        'high_risk_customers', (SELECT COUNT(*) FROM BANC_OF_CAL_DB.RAW.CUSTOMERS WHERE RISK_RATING = 'High')
    )
$$;

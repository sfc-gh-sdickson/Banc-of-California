-- ============================================================================
-- BANC OF CALIFORNIA INTELLIGENCE AGENT
-- File: 07_create_cortex_search.sql
-- Execution Order: 7 of 10
-- Description: Create Cortex Search services for semantic search capabilities
-- ============================================================================

USE DATABASE BANC_OF_CAL_DB;
USE SCHEMA SEARCH;
USE WAREHOUSE BANC_OF_CAL_WH;

-- ============================================================================
-- 1. Regulatory Documents Search Service
-- ============================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE BANC_OF_CAL_REGULATORY_SEARCH
    ON CONTENT
    ATTRIBUTES TITLE, DOCUMENT_TYPE, REGULATORY_BODY, FRAMEWORK, TAGS
    WAREHOUSE = BANC_OF_CAL_WH
    TARGET_LAG = '1 hour'
    AS (
        SELECT
            CONTENT,
            TITLE,
            DOCUMENT_TYPE,
            REGULATORY_BODY,
            FRAMEWORK,
            TAGS
        FROM BANC_OF_CAL_DB.RAW.REGULATORY_DOCUMENTS
        WHERE STATUS = 'Active'
    );

-- ============================================================================
-- 2. Compliance Events Search Service
-- ============================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE BANC_OF_CAL_COMPLIANCE_SEARCH
    ON SEARCH_CONTENT
    ATTRIBUTES EVENT_TYPE, EVENT_CATEGORY, REGULATORY_FRAMEWORK, SEVERITY, STATUS
    WAREHOUSE = BANC_OF_CAL_WH
    TARGET_LAG = '1 hour'
    AS (
        SELECT
            ce.DESCRIPTION || ' ' || COALESCE(ce.RESOLUTION_NOTES, '') || ' ' || COALESCE(ce.SAR_FILED, '') || ' ' || COALESCE(ce.ASSIGNED_TO, '') AS SEARCH_CONTENT,
            ce.EVENT_TYPE,
            ce.EVENT_CATEGORY,
            ce.REGULATORY_FRAMEWORK,
            ce.SEVERITY,
            ce.STATUS,
            c.FIRST_NAME || ' ' || c.LAST_NAME AS CUSTOMER_NAME,
            c.RISK_RATING
        FROM BANC_OF_CAL_DB.RAW.COMPLIANCE_EVENTS ce
        LEFT JOIN BANC_OF_CAL_DB.RAW.CUSTOMERS c
            ON ce.CUSTOMER_ID = c.CUSTOMER_ID
    );

-- ============================================================================
-- 3. Support Cases Search Service
-- ============================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE BANC_OF_CAL_SUPPORT_SEARCH
    ON SEARCH_CONTENT
    ATTRIBUTES CATEGORY, SUBCATEGORY, PRIORITY, STATUS, CHANNEL
    WAREHOUSE = BANC_OF_CAL_WH
    TARGET_LAG = '1 hour'
    AS (
        SELECT
            sc.SUBJECT || ' ' || sc.DESCRIPTION || ' ' || COALESCE(sc.RESOLUTION, '') AS SEARCH_CONTENT,
            sc.CATEGORY,
            sc.SUBCATEGORY,
            sc.PRIORITY,
            sc.STATUS,
            sc.CHANNEL,
            c.FIRST_NAME || ' ' || c.LAST_NAME AS CUSTOMER_NAME,
            c.SEGMENT
        FROM BANC_OF_CAL_DB.RAW.SUPPORT_CASES sc
        LEFT JOIN BANC_OF_CAL_DB.RAW.CUSTOMERS c
            ON sc.CUSTOMER_ID = c.CUSTOMER_ID
    );

-- ============================================================================
-- 4. FIBO Ontology Search Service
-- ============================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE BANC_OF_CAL_ONTOLOGY_SEARCH
    ON SEARCH_CONTENT
    ATTRIBUTES DOMAIN, SUBDOMAIN, CLASS_NAME
    WAREHOUSE = BANC_OF_CAL_WH
    TARGET_LAG = '1 hour'
    AS (
        SELECT
            CLASS_NAME || ' ' || DEFINITION || ' ' || COALESCE(EXAMPLES, '') || ' ' || COALESCE(SYNONYMS, '') || ' ' || COALESCE(REGULATORY_CONTEXT, '') || ' ' || COALESCE(ISO_STANDARD, '') || ' ' || COALESCE(DATA_ELEMENTS, '') AS SEARCH_CONTENT,
            DOMAIN,
            SUBDOMAIN,
            CLASS_NAME
        FROM BANC_OF_CAL_DB.ONTOLOGY.FIBO_CLASSES
    );

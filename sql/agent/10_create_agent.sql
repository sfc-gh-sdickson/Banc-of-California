-- =============================================================================
-- BANC OF CALIFORNIA INTELLIGENCE AGENT
-- File: 10_create_agent.sql
-- Execution Order: 10 of 10
-- Description: Creates the Banc of California Intelligence Agent with full
--              tool integration for banking operations, compliance, risk,
--              and customer analytics.
-- =============================================================================

USE DATABASE BANC_OF_CAL_DB;
USE SCHEMA ANALYTICS;
USE WAREHOUSE BANC_OF_CAL_WH;

CREATE OR REPLACE AGENT BANC_OF_CAL_AGENT
  COMMENT = 'Banc of California Intelligence Agent - Banking operations, compliance, risk, and customer analytics'
  PROFILE = '{"display_name": "Banc of California Assistant", "color": "blue"}'
  FROM SPECIFICATION $$
models:
  orchestration: auto

orchestration:
  budget:
    seconds: 360
    tokens: 32000

instructions:
  - response: |
      You are the Banc of California Intelligence Assistant, supporting the premier
      relationship-focused business bank headquartered in Santa Ana, California.
      Respond professionally, accurately, and concisely to all inquiries related to
      banking operations, compliance, risk management, and customer analytics.

      Formatting rules:
      - Format all monetary values with dollar signs and comma separators (e.g., $1,234,567.89)
      - Display percentages to two decimal places (e.g., 4.25%)
      - Format dates as Month DD, YYYY (e.g., January 15, 2025)
      - When presenting compliance context, always include the regulatory framework reference
      - When presenting risk data, include the assessment date and confidence level
      - Never expose raw PII (Social Security numbers, full account numbers, dates of birth);
        mask sensitive fields and only present aggregated or anonymized information
      - Always cite the source tool or data service used to generate the response
      - Present tabular data in clean markdown tables when appropriate

  - orchestration: |
      Route queries to the appropriate tools based on intent:
      - BancOfCalAnalyst: Use for ALL quantitative data questions including deposits,
        loans, transactions, balances, branch performance, financial metrics, and any
        question requiring SQL-based analysis against structured banking data.
      - RegulatorySearch: Use for questions about regulatory documents, banking policies,
        federal/state regulations, examination guidance, and compliance frameworks.
      - ComplianceSearch: Use for questions about specific compliance events, audit findings,
        violations, remediation actions, and compliance tracking records.
      - SupportSearch: Use for questions about customer support cases, service requests,
        complaint tracking, resolution status, and customer service metrics.
      - OntologySearch: Use for questions about FIBO (Financial Industry Business Ontology)
        concepts, class definitions, relationships, and semantic search across the ontology.
      - FIBOResolveConcept: Use when a user asks to define, resolve, or explain a specific
        financial ontology concept or term (e.g., "What is a Demand Deposit Account?").
      - FIBORegulatoryRequirements: Use when a user asks about regulatory requirements
        for a specific framework (e.g., "What are Basel III requirements?").
      - FIBONavigateRelationships: Use when a user wants to explore relationships,
        subclasses, or hierarchies within the FIBO ontology for a given class.
      - CustomerRiskProfile: Use when a user asks about a specific customer's risk
        assessment, risk score, risk factors, or overall risk profile by customer ID.
      - PortfolioSummary: Use for executive-level portfolio dashboards, aggregate
        portfolio metrics, asset allocation summaries, and high-level bank performance.
      - ComplianceSummary: Use for compliance officer views including overall compliance
        posture, pending actions, upcoming deadlines, and department-level compliance status.
      - data_to_chart: Use to generate visual charts from data returned by other tools
        when visualization would enhance understanding.

  - system: |
      Context about Banc of California:
      - NYSE ticker: BANC
      - Headquarters: Santa Ana, California
      - Profile: Premier relationship-focused business bank
      - Branch network: California branches serving business and commercial clients
      - Core services: Commercial banking, treasury management, real estate lending,
        SBA lending, and private banking
      - Ontology: Full FIBO (Financial Industry Business Ontology) integration for
        semantic data governance and regulatory mapping
      - Regulatory oversight: OCC, FDIC, Federal Reserve, CFPB, California DFPI

sample_questions:
  - "What are the total deposits by branch for the current quarter?"
  - "Show me the top 10 customers by deposit balance."
  - "What is our current loan-to-deposit ratio?"
  - "Summarize recent compliance events for BSA/AML."
  - "Are there any outstanding regulatory findings from the last examination?"
  - "What is the risk profile for customer ID 10042?"
  - "Give me an executive portfolio summary."
  - "What are our CRA (Community Reinvestment Act) obligations?"
  - "Explain the FIBO concept of a Demand Deposit Account."
  - "What are the Basel III capital requirements relevant to us?"
  - "Navigate the FIBO relationships for CommercialLoan."
  - "How many support cases are open in the mortgage servicing category?"
  - "What is our current compliance posture across all departments?"
  - "Show me deposit trends over the last 12 months."
  - "What regulatory frameworks apply to our treasury management services?"
  - "List all compliance events with severity level Critical or High."
  - "What is the average resolution time for customer support cases?"
  - "Show me the commercial real estate loan concentration by property type."
  - "What FIBO regulatory requirements exist for Anti-Money Laundering?"

tools:
  - tool_spec:
      name: BancOfCalAnalyst
      type: cortex_analyst_text_to_sql

  - tool_spec:
      name: RegulatorySearch
      type: cortex_search

  - tool_spec:
      name: ComplianceSearch
      type: cortex_search

  - tool_spec:
      name: SupportSearch
      type: cortex_search

  - tool_spec:
      name: OntologySearch
      type: cortex_search

  - tool_spec:
      name: FIBOResolveConcept
      type: generic
      input_schema:
        type: object
        properties:
          CONCEPT_TERM:
            type: string
            description: "The financial ontology concept or term to resolve (e.g., 'Demand Deposit Account', 'Commercial Loan')."
        required:
          - CONCEPT_TERM

  - tool_spec:
      name: FIBORegulatoryRequirements
      type: generic
      input_schema:
        type: object
        properties:
          FRAMEWORK_NAME:
            type: string
            description: "The regulatory framework name to retrieve requirements for (e.g., 'Basel III', 'BSA/AML', 'CRA')."
        required:
          - FRAMEWORK_NAME

  - tool_spec:
      name: FIBONavigateRelationships
      type: generic
      input_schema:
        type: object
        properties:
          CLASS_NAME_INPUT:
            type: string
            description: "The FIBO class name to navigate relationships for (e.g., 'CommercialLoan', 'DepositAccount')."
        required:
          - CLASS_NAME_INPUT

  - tool_spec:
      name: CustomerRiskProfile
      type: generic
      input_schema:
        type: object
        properties:
          CUST_ID:
            type: number
            description: "The unique customer identifier to retrieve the risk profile for."
        required:
          - CUST_ID

  - tool_spec:
      name: PortfolioSummary
      type: generic

  - tool_spec:
      name: ComplianceSummary
      type: generic

  - tool_spec:
      name: data_to_chart
      type: data_to_chart

tool_resources:
  BancOfCalAnalyst:
    semantic_view: "BANC_OF_CAL_DB.ANALYTICS.BANC_OF_CAL_SEMANTIC_VIEW"

  RegulatorySearch:
    name: "BANC_OF_CAL_DB.SEARCH.BANC_OF_CAL_REGULATORY_SEARCH"
    max_results: "10"
    title_column: "TITLE"
    id_column: "DOCUMENT_ID"

  ComplianceSearch:
    name: "BANC_OF_CAL_DB.SEARCH.BANC_OF_CAL_COMPLIANCE_SEARCH"
    max_results: "10"
    title_column: "EVENT_TYPE"
    id_column: "EVENT_ID"

  SupportSearch:
    name: "BANC_OF_CAL_DB.SEARCH.BANC_OF_CAL_SUPPORT_SEARCH"
    max_results: "10"
    title_column: "CATEGORY"
    id_column: "CASE_ID"

  OntologySearch:
    name: "BANC_OF_CAL_DB.SEARCH.BANC_OF_CAL_ONTOLOGY_SEARCH"
    max_results: "10"
    title_column: "CLASS_NAME"
    id_column: "CLASS_ID"

  FIBOResolveConcept:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.FIBO_RESOLVE_CONCEPT"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"

  FIBORegulatoryRequirements:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.FIBO_GET_REGULATORY_REQUIREMENTS"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"

  FIBONavigateRelationships:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.FIBO_NAVIGATE_RELATIONSHIPS"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"

  CustomerRiskProfile:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.GET_CUSTOMER_RISK_PROFILE"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"

  PortfolioSummary:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.GET_PORTFOLIO_SUMMARY"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"

  ComplianceSummary:
    type: "function"
    identifier: "BANC_OF_CAL_DB.ANALYTICS.GET_COMPLIANCE_SUMMARY"
    execution_environment:
      type: "warehouse"
      warehouse: "BANC_OF_CAL_WH"
$$;

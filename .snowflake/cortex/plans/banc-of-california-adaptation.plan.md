# Plan: Adapt Cathay Bank Project for Banc of California

## Context

The Cathay Bank GitHub project is a complete Snowflake Intelligence Agent demo with 10 numbered SQL/notebook files, 4 SVG diagrams, full documentation, and a Streamlit doc-viewer app. This plan creates an identical project for Banc of California with all branding, synthetic data, and object names adapted.

### Complete File Inventory (must match exactly)

```
/
├── README.md
├── Snowflake_Logo.svg
├── banc-of-california-logo.png
├── agent.md
├── docs/
│   ├── AGENT_SETUP.md
│   ├── DEPLOYMENT_SUMMARY.md
│   ├── questions.md
│   └── images/
│       ├── architecture.svg
│       ├── deployment_flow.svg
│       ├── ml_models.svg
│       └── agent_tool_decision.svg        <-- WAS MISSING IN PRIOR PLAN
├── notebooks/
│   └── 08_ml_models.ipynb
├── doc-viewer/
│   ├── .streamlit/config.toml
│   ├── pyproject.toml
│   ├── snowflake.yml
│   └── streamlit_app.py
└── sql/
    ├── setup/
    │   ├── 01_database_and_schema.sql
    │   ├── 02_create_tables.sql
    │   └── 03_Financial_Industry_Business_Ontology.sql
    ├── data/
    │   └── 04_generate_synthetic_data.sql
    ├── views/
    │   ├── 05_create_views.sql
    │   └── 06_create_semantic_views.sql
    ├── search/
    │   └── 07_create_cortex_search.sql
    ├── models/
    │   └── 09_ml_model_functions.sql
    └── agent/
        └── 10_create_agent.sql
```

## Key Mappings

| Cathay Bank | Banc of California |
|---|---|
| `CATHAY_BANK_DB` | `BANC_OF_CAL_DB` |
| `CATHAY_BANK_WH` | `BANC_OF_CAL_WH` |
| `CATHAY_BANK_AGENT` | `BANC_OF_CAL_AGENT` |
| `CATHAY_BANK_SEMANTIC_VIEW` | `BANC_OF_CAL_SEMANTIC_VIEW` |
| `CATHAY_REGULATORY_SEARCH` | `BANC_OF_CAL_REGULATORY_SEARCH` |
| `CATHAY_COMPLIANCE_SEARCH` | `BANC_OF_CAL_COMPLIANCE_SEARCH` |
| `CATHAY_SUPPORT_SEARCH` | `BANC_OF_CAL_SUPPORT_SEARCH` |
| `CATHAY_ONTOLOGY_SEARCH` | `BANC_OF_CAL_ONTOLOGY_SEARCH` |
| Agent display: "Cathay Bank Assistant" | "Banc of California Assistant" |
| Tagline: "Inspiring Confidence, Enabling Dreams" | "Banc With Strength" |
| Logo file: `cathay-bank-logo.png` | `banc-of-california-logo.png` |
| ML models: `cathay_churn_model` | `banc_of_cal_churn_model` |
| ML models: `cathay_credit_risk_model` | `banc_of_cal_credit_risk_model` |
| ML models: `cathay_ltv_model` | `banc_of_cal_ltv_model` |
| Tool: `CathayBankAnalyst` | `BancOfCalAnalyst` |
| Doc-viewer stage: `"Cathay-Bank"` | `"Banc-of-California"` |
| Account prefix: `CB` | `BC` |

## About Banc of California

- **Headquarters:** 3 MacArthur Place, Santa Ana, CA 92707
- **Stock:** NYSE: BANC (Banc of California, Inc.)
- **Focus:** Premier relationship-focused business bank
- **Industries:** Media & Entertainment, Community Associations, Government Banking, Warehouse Lending, Commercial Real Estate
- **Tagline:** "Banc With Strength" / "Together We Win"
- **Routing:** 122 238 200
- **Phone:** 877-770-BANC (2262)
- **Branches:** ~30+ locations primarily in California
- **Services:** Business Banking, Personal Banking, Treasury Management, Commercial Real Estate

## Synthetic Data Adjustments

| Aspect | Cathay Bank | Banc of California |
|--------|------------|-------------------|
| Customer names | Chinese-American focused | Diverse Southern California |
| Languages | English, Mandarin, Cantonese | English, Spanish |
| Branches | 20 across 9 states | 20 across California (real locations from website) |
| Cities | LA, SF, NYC, Houston, etc. | Santa Ana, LA, Irvine, Beverly Hills, Glendale, etc. |
| Employers | Google, Apple, Meta, etc. | Disney, SpaceX, Kaiser, USC, Boeing, etc. |
| Products | "Cathay [Product]" | "Banc of Cal [Product]" |
| Account prefix | CB | BC |
| Regulatory docs | Reference "Cathay Bank" | Reference "Banc of California" |
| About text | Chinese-American community bank | Premier business bank |

## Branch Locations (from bancofcal.com)

20 real branches:
1. Santa Ana HQ - 3 MacArthur Place, Santa Ana, CA 92707
2. Anaheim - 2400 E. Katella Avenue Suite 125, Anaheim, CA 92806
3. Beverly Hills - (from website)
4. Brea - (from website)
5. Calabasas - (from website)
6. Carlsbad - (from website)
7. Cerritos - (from website)
8. Costa Mesa - (from website)
9. Encino - (from website)
10. Glendale - (from website)
11. Huntington Beach - (from website)
12. Irvine - (from website)
13. La Jolla - (from website)
14. Long Beach - (from website)
15. Los Angeles Downtown - (from website)
16. Pasadena - (from website)
17. Rancho Cucamonga - (from website)
18. Redlands - (from website)
19. Rosemead - (from website)
20. El Segundo - (from website)

## SVG Diagrams (4 total)

All SVGs will follow the established standards: white backgrounds, drop shadows, text fits inside boxes, arrows at edges, no overlapping elements. Each SVG will be rebranded with "BANC_OF_CAL_AGENT" and "Banc of California" where applicable.

1. **architecture.svg** - System architecture (same layout as Cathay: User -> Agent -> 4 tool blocks -> data layer)
2. **deployment_flow.svg** - 10-step deployment workflow 
3. **ml_models.svg** - ML pipeline (churn, credit risk, LTV)
4. **agent_tool_decision.svg** - Tool routing decision flow showing how BANC_OF_CAL_AGENT classifies intent and routes to FIBO Ontology, Cortex Analyst, Cortex Search, or Custom UDFs, including multi-tool chaining examples and decision signals legend

## Implementation Steps

Each file is adapted from the Cathay Bank reference in `/Users/sdickson/Banc of California/temp_cathay_reference/`. After all files are created, the reference clone will be removed.

## Verification

After creating all files:
1. Grep for any remaining "Cathay" or "cathay" references
2. Verify all SQL files reference `BANC_OF_CAL_DB` consistently
3. Confirm file count matches original (all 25+ files present)
4. Validate SVGs have no text overflow or overlapping elements
5. Check that agent.md template variables are updated for Banc of California

## Critical Files

- `sql/agent/10_create_agent.sql` - Agent spec with all tool routing, must reference correct objects
- `sql/data/04_generate_synthetic_data.sql` - Largest file, all synthetic data with Banc of Cal branding
- `sql/views/06_create_semantic_views.sql` - Semantic view with AI instructions referencing Banc of California
- `docs/images/agent_tool_decision.svg` - Complex SVG showing tool decision flow, rebranded
- `README.md` - Project face, must reference correct logo and all components

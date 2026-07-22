import warnings
warnings.filterwarnings('ignore')
from snowflake.snowpark import Session
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
from sklearn.ensemble import GradientBoostingClassifier, GradientBoostingRegressor
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, roc_auc_score, mean_absolute_error, r2_score

session = Session.builder.config('connection_name', 'AWS161').create()
print('Connected to Snowflake')
session.sql('USE DATABASE BANC_OF_CAL_DB').collect()
session.sql('USE WAREHOUSE BANC_OF_CAL_WH').collect()

print('Loading customer features...')
df = session.sql("""SELECT c.CUSTOMER_ID, c.CREDIT_SCORE, c.ANNUAL_INCOME, DATEDIFF('year', c.DATE_OF_BIRTH, CURRENT_DATE()) AS AGE, DATEDIFF('year', c.CUSTOMER_SINCE, CURRENT_DATE()) AS TENURE_YEARS, c.CUSTOMER_SEGMENT, c.EMPLOYMENT_STATUS, c.PREFERRED_LANGUAGE, c.RISK_RATING, c.IS_ACTIVE, COALESCE(a.ACCOUNT_COUNT, 0) AS ACCOUNT_COUNT, COALESCE(a.TOTAL_BALANCE, 0) AS TOTAL_BALANCE, COALESCE(a.AVG_BALANCE, 0) AS AVG_BALANCE, COALESCE(t.TXN_COUNT_90D, 0) AS TXN_COUNT_90D, COALESCE(t.TOTAL_DEBITS_90D, 0) AS TOTAL_DEBITS_90D, COALESCE(t.TOTAL_CREDITS_90D, 0) AS TOTAL_CREDITS_90D, COALESCE(l.LOAN_COUNT, 0) AS LOAN_COUNT, COALESCE(l.TOTAL_LOAN_BALANCE, 0) AS TOTAL_LOAN_BALANCE, COALESCE(s.SUPPORT_CASES, 0) AS SUPPORT_CASES, COALESCE(s.AVG_SATISFACTION, 3.0) AS AVG_SATISFACTION FROM BANC_OF_CAL_DB.RAW.CUSTOMERS c LEFT JOIN (SELECT CUSTOMER_ID, COUNT(*) AS ACCOUNT_COUNT, SUM(CURRENT_BALANCE) AS TOTAL_BALANCE, AVG(CURRENT_BALANCE) AS AVG_BALANCE FROM BANC_OF_CAL_DB.RAW.ACCOUNTS WHERE STATUS = 'ACTIVE' GROUP BY CUSTOMER_ID) a ON c.CUSTOMER_ID = a.CUSTOMER_ID LEFT JOIN (SELECT ac.CUSTOMER_ID, COUNT(*) AS TXN_COUNT_90D, SUM(CASE WHEN t.AMOUNT < 0 THEN ABS(t.AMOUNT) ELSE 0 END) AS TOTAL_DEBITS_90D, SUM(CASE WHEN t.AMOUNT > 0 THEN t.AMOUNT ELSE 0 END) AS TOTAL_CREDITS_90D FROM BANC_OF_CAL_DB.RAW.TRANSACTIONS t JOIN BANC_OF_CAL_DB.RAW.ACCOUNTS ac ON t.ACCOUNT_ID = ac.ACCOUNT_ID WHERE t.TRANSACTION_DATE >= DATEADD('day', -90, CURRENT_TIMESTAMP()) GROUP BY ac.CUSTOMER_ID) t ON c.CUSTOMER_ID = t.CUSTOMER_ID LEFT JOIN (SELECT CUSTOMER_ID, COUNT(*) AS LOAN_COUNT, SUM(CURRENT_BALANCE) AS TOTAL_LOAN_BALANCE FROM BANC_OF_CAL_DB.RAW.LOANS WHERE STATUS = 'ACTIVE' GROUP BY CUSTOMER_ID) l ON c.CUSTOMER_ID = l.CUSTOMER_ID LEFT JOIN (SELECT CUSTOMER_ID, COUNT(*) AS SUPPORT_CASES, AVG(SATISFACTION_SCORE) AS AVG_SATISFACTION FROM BANC_OF_CAL_DB.RAW.SUPPORT_CASES GROUP BY CUSTOMER_ID) s ON c.CUSTOMER_ID = s.CUSTOMER_ID""").to_pandas()
print(f'Customers: {df.shape[0]} rows, Churn: {(~df["IS_ACTIVE"]).mean():.2%}')

for col in ['CUSTOMER_SEGMENT','EMPLOYMENT_STATUS','PREFERRED_LANGUAGE','RISK_RATING']:
    df[col+'_ENC'] = LabelEncoder().fit_transform(df[col].fillna('Unknown'))

feats_c = ['CREDIT_SCORE','ANNUAL_INCOME','AGE','TENURE_YEARS','ACCOUNT_COUNT','TOTAL_BALANCE','AVG_BALANCE','TXN_COUNT_90D','TOTAL_DEBITS_90D','TOTAL_CREDITS_90D','LOAN_COUNT','TOTAL_LOAN_BALANCE','SUPPORT_CASES','AVG_SATISFACTION','CUSTOMER_SEGMENT_ENC','EMPLOYMENT_STATUS_ENC','PREFERRED_LANGUAGE_ENC','RISK_RATING_ENC']
X_c = df[feats_c].fillna(0); y_c = (~df['IS_ACTIVE']).astype(int)
Xtr,Xte,ytr,yte = train_test_split(X_c, y_c, test_size=0.2, random_state=42, stratify=y_c)
m1 = GradientBoostingClassifier(n_estimators=200,max_depth=5,learning_rate=0.1,subsample=0.8,random_state=42)
m1.fit(Xtr,ytr)
yp=m1.predict(Xte); ypr=m1.predict_proba(Xte)[:,1]
cm = {'accuracy':round(accuracy_score(yte,yp),4),'precision':round(precision_score(yte,yp,zero_division=0),4),'recall':round(recall_score(yte,yp,zero_division=0),4),'f1_score':round(f1_score(yte,yp,zero_division=0),4),'roc_auc':round(roc_auc_score(yte,ypr),4)}
print(f'Churn Model: acc={cm["accuracy"]}, auc={cm["roc_auc"]}')

print('Loading loan features...')
df_l = session.sql("""SELECT l.LOAN_ID, l.LOAN_TYPE, l.ORIGINAL_AMOUNT, l.CURRENT_BALANCE, l.INTEREST_RATE, l.TERM_MONTHS, l.MONTHLY_PAYMENT, DATEDIFF('month', l.ORIGINATION_DATE, CURRENT_DATE()) AS MONTHS_SINCE_ORIGINATION, COALESCE(l.LTV_RATIO, 0) AS LTV_RATIO, COALESCE(l.DTI_RATIO, 0) AS DTI_RATIO, l.DAYS_PAST_DUE, CASE WHEN l.STATUS = 'DEFAULT' THEN 1 ELSE 0 END AS IS_DEFAULT, c.CREDIT_SCORE, c.ANNUAL_INCOME, DATEDIFF('year', c.DATE_OF_BIRTH, CURRENT_DATE()) AS BORROWER_AGE, c.EMPLOYMENT_STATUS, COALESCE(p.LATE_PAYMENT_COUNT, 0) AS LATE_PAYMENT_COUNT, COALESCE(p.TOTAL_LATE_FEES, 0) AS TOTAL_LATE_FEES FROM BANC_OF_CAL_DB.RAW.LOANS l JOIN BANC_OF_CAL_DB.RAW.CUSTOMERS c ON l.CUSTOMER_ID = c.CUSTOMER_ID LEFT JOIN (SELECT LOAN_ID, SUM(CASE WHEN STATUS = 'Late' THEN 1 ELSE 0 END) AS LATE_PAYMENT_COUNT, SUM(LATE_FEE) AS TOTAL_LATE_FEES FROM BANC_OF_CAL_DB.RAW.LOAN_PAYMENTS GROUP BY LOAN_ID) p ON l.LOAN_ID = p.LOAN_ID""").to_pandas()
print(f'Loans: {df_l.shape[0]}, Default: {df_l["IS_DEFAULT"].mean():.2%}')
df_l['LOAN_TYPE_ENC'] = LabelEncoder().fit_transform(df_l['LOAN_TYPE'].fillna('X'))
df_l['EMPLOYMENT_ENC'] = LabelEncoder().fit_transform(df_l['EMPLOYMENT_STATUS'].fillna('X'))
feats_cr = ['ORIGINAL_AMOUNT','CURRENT_BALANCE','INTEREST_RATE','TERM_MONTHS','MONTHLY_PAYMENT','MONTHS_SINCE_ORIGINATION','LTV_RATIO','DTI_RATIO','DAYS_PAST_DUE','CREDIT_SCORE','ANNUAL_INCOME','BORROWER_AGE','LATE_PAYMENT_COUNT','TOTAL_LATE_FEES','LOAN_TYPE_ENC','EMPLOYMENT_ENC']
X_cr = df_l[feats_cr].fillna(0); y_cr = df_l['IS_DEFAULT']
Xtr2,Xte2,ytr2,yte2 = train_test_split(X_cr, y_cr, test_size=0.2, random_state=42, stratify=y_cr)
m2 = GradientBoostingClassifier(n_estimators=200,max_depth=4,learning_rate=0.1,subsample=0.8,random_state=42)
m2.fit(Xtr2,ytr2)
yp2=m2.predict(Xte2); ypr2=m2.predict_proba(Xte2)[:,1]
crm = {'accuracy':round(accuracy_score(yte2,yp2),4),'precision':round(precision_score(yte2,yp2,zero_division=0),4),'recall':round(recall_score(yte2,yp2,zero_division=0),4),'f1_score':round(f1_score(yte2,yp2,zero_division=0),4),'roc_auc':round(roc_auc_score(yte2,ypr2),4)}
print(f'Credit Risk: acc={crm["accuracy"]}, auc={crm["roc_auc"]}')

df['TRV'] = df['TOTAL_BALANCE'].fillna(0) + df['TOTAL_LOAN_BALANCE'].fillna(0)
feats_l = ['CREDIT_SCORE','ANNUAL_INCOME','AGE','TENURE_YEARS','ACCOUNT_COUNT','TOTAL_BALANCE','TXN_COUNT_90D','TOTAL_CREDITS_90D','LOAN_COUNT','TOTAL_LOAN_BALANCE','SUPPORT_CASES','AVG_SATISFACTION','CUSTOMER_SEGMENT_ENC','EMPLOYMENT_STATUS_ENC','RISK_RATING_ENC']
X_lv = df[feats_l].fillna(0); y_lv = df['TRV'].fillna(0)
Xtr3,Xte3,ytr3,yte3 = train_test_split(X_lv, y_lv, test_size=0.2, random_state=42)
m3 = GradientBoostingRegressor(n_estimators=200,max_depth=5,learning_rate=0.1,subsample=0.8,random_state=42)
m3.fit(Xtr3,ytr3)
yp3=m3.predict(Xte3)
lm = {'r2_score':round(r2_score(yte3,yp3),4),'mae':round(mean_absolute_error(yte3,yp3),2)}
print(f'LTV: r2={lm["r2_score"]}, mae=${lm["mae"]:,.2f}')

print('\nRegistering in ML Registry...')
from snowflake.ml.registry import Registry
reg = Registry(session=session, database_name='BANC_OF_CAL_DB', schema_name='ML')
reg.log_model(model=m1, model_name='banc_of_cal_churn_model', version_name='v1', sample_input_data=Xtr.head(10), metrics=cm, comment='Churn prediction GradientBoosting')
print('  banc_of_cal_churn_model/v1 registered')
reg.log_model(model=m2, model_name='banc_of_cal_credit_risk_model', version_name='v1', sample_input_data=Xtr2.head(10), metrics=crm, comment='Credit risk GradientBoosting')
print('  banc_of_cal_credit_risk_model/v1 registered')
reg.log_model(model=m3, model_name='banc_of_cal_ltv_model', version_name='v1', sample_input_data=Xtr3.head(10), metrics=lm, comment='Customer LTV GradientBoosting')
print('  banc_of_cal_ltv_model/v1 registered')
print('\n=== ALL 3 MODELS DEPLOYED TO BANC_OF_CAL_DB.ML ===')
session.close()

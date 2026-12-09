create database GarbhaAI;
Show tables;
select * from ivf_data_mysql_ready;
SELECT COUNT(*) AS total_records
FROM 
 ivf_data_mysql_ready;
 
-- Null check;
 SELECT
    SUM(patient_age IS NULL) AS patient_age_nulls,
    SUM(bhcg_day_12 IS NULL) AS bhcg12_nulls,
    SUM(fsh IS NULL) AS fsh_nulls,
    SUM(amh IS NULL) AS amh_nulls
FROM ivf_data_mysql_ready;
-- Descriptive Statistics (Numerical EDA)
SELECT
    ROUND(AVG(patient_age),2) AS mean_age,
    MIN(patient_age) AS min_age,
    MAX(patient_age) AS max_age,
    ROUND(STDDEV(patient_age),2) AS std_age
FROM ivf_data_mysql_ready;

-- Multiple numerical columns
SELECT
    ROUND(AVG(bhcg_day_12),2) AS mean_bhcg12,
    ROUND(AVG(bhcg_day_14),2) AS mean_bhcg14,
    ROUND(AVG(fsh),2) AS mean_fsh,
    ROUND(AVG(amh),2) AS mean_amh,
    ROUND(AVG(endometrial_thickness),2) AS mean_endo
FROM ivf_data_mysql_ready;

-- Categorical / Flag EDA
-- Pregnancy success rate
SELECT
    clinical_pregnancy_flag,
    COUNT(*) AS total
FROM ivf_data_mysql_ready
GROUP BY clinical_pregnancy_flag;
-- Live birth rate
SELECT
    ROUND(SUM(live_birth_flag)/COUNT(*)*100,2) AS live_birth_rate_pct
FROM ivf_data_mysql_ready;
-- AMH vs pregnancy
SELECT
    clinical_pregnancy_flag,
    ROUND(AVG(amh),2) AS mean_amh
FROM ivf_data_mysql_ready
GROUP BY clinical_pregnancy_flag;
-- Endometrial thickness vs success
SELECT
    clinical_pregnancy_flag,
    ROUND(AVG(endometrial_thickness),2) AS mean_endo
FROM ivf_data_mysql_ready
GROUP BY clinical_pregnancy_flag;

-- Number of embryos transferred vs twins
SELECT
    num_embryos_transferred,
    SUM(twin_flag) AS twin_cases
FROM ivf_data_mysql_ready
GROUP BY num_embryos_transferred;



-- Data Preprocessing  --
-- Fix wrong datatypes (TEXT → NUMERIC)

UPDATE ivf_data_mysql_ready
SET e2 = NULL
WHERE e2 = '';

SELECT e2
FROM ivf_data_mysql_ready
WHERE e2 IS NOT NULL
  AND e2 NOT REGEXP '^[0-9]+(\\.[0-9]+)?$';
  
  UPDATE ivf_data_mysql_ready
SET e2 = NULL
WHERE e2 = ''
   OR e2 = 'NA'
   OR e2 = 'null'
   OR e2 = 'NULL';



-- Handle missing values
-- Fill missing FSH with median

UPDATE ivf_data_mysql_ready
SET fsh = (
    SELECT AVG(fsh)
    FROM ivf_data_mysql_ready
    WHERE fsh IS NOT NULL
)
WHERE fsh IS NULL;

SELECT
    *
FROM ivf_data_mysql_ready
WHERE amh > (
    SELECT AVG(amh) + 3*STDDEV(amh) FROM ivf_data_mysql_ready
);







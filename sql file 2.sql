select * from `ivf_second_mysql_clean_for_mysql_eda`;
DESCRIBE ivf_second_mysql_clean_for_mysql_eda;
-- Total rows
SELECT COUNT(*) AS total_rows
FROM ivf_second_mysql_clean_for_mysql_eda;

-- Missing value analysis
SELECT
    SUM(basic_information_of_mother IS NULL) AS basic_info_nulls,
    SUM(coh_and_ivf IS NULL) AS coh_ivf_nulls,
    SUM(pregnancy_outcome IS NULL) AS pregnancy_outcome_nulls,
    SUM(obstetric IS NULL) AS obstetric_nulls
FROM ivf_second_mysql_clean_for_mysql_eda;

-- Check data completeness --
SELECT
    COUNT(basic_information_of_mother) AS basic_info_filled,
    COUNT(coh_and_ivf) AS coh_ivf_filled,
    COUNT(pregnancy_outcome) AS pregnancy_outcome_filled,
    COUNT(obstetric) AS obstetric_filled
FROM  ivf_second_mysql_clean_for_mysql_eda;

SELECT
    basic_information_of_mother,
    coh_and_ivf,
    pregnancy_outcome
FROM  ivf_second_mysql_clean_for_mysql_eda
LIMIT 10;

-- DATA PREPROCESSING --

ALTER TABLE ivf_second_mysql_clean_for_mysql_eda
DROP COLUMN unnamed_0;

ALTER TABLE ivf_second_mysql_clean_for_mysql_eda
ADD patient_age INT;

-- Extract numeric values from text --

UPDATE ivf_second_mysql_clean_for_mysql_eda
SET patient_age =
    REGEXP_SUBSTR(basic_information_of_mother, '[0-9]{2}');
    
ALTER TABLE ivf_second_mysql_clean_for_mysql_eda
MODIFY patient_age INT;

SELECT
    MIN(patient_age),
    MAX(patient_age),
    ROUND(AVG(patient_age),2)
FROM  ivf_second_mysql_clean_for_mysql_eda;












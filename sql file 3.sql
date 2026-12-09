CREATE TABLE biomarker_data (
    group_type TINYINT COMMENT '1=CHM, 2=non-CHM',
    bmp15_pg_ml DECIMAL(6,2),
    lif_pg_ml DECIMAL(8,2)
);
INSERT INTO biomarker_data (group_type, bmp15_pg_ml, lif_pg_ml) VALUES
(1,36.23,658.34),
(1,17.83,1621.10),
(1,20.96,1088.65),
(1,18.87,366.48),
(1,27.26,331.30),
(1,26.73,713.87),
(1,23.58,1029.78),
(1,49.51,452.55),
(1,6.98,1413.27),
(1,22.53,2175.53),
(1,11.09,468.49),
(1,27.26,2580.65),
(1,7.49,756.65),
(1,19.92,978.29),
(1,14.71,3670.33),
(1,16.27,1333.31),
(1,20.96,3480.56),
(1,17.83,1549.90),
(1,11.09,684.42),
(1,11.09,786.42),
(1,27.78,704.04),
(1,22.04,875.59),
(2,26.73,392.00),
(2,28.84,1609.81),
(2,5.46,1587.29),
(2,4.95,567.77),
(2,5.46,1769.47),
(2,6.47,1141.05),
(2,2.44,849.73),
(2,8.01,1877.83),
(2,10.57,1719.69),
(2,16.79,917.07),
(2,23.58,1712.06),
(2,5.96,690.95),
(2,19.39,1047.04),
(2,14.19,506.82),
(2,22.01,853.08),
(2,13.15,783.10),
(2,22.53,1572.31),
(2,14.19,3114.29),
(2,2.94,1453.61),
(2,31.72,1490.88);

-- Check table structure --
DESCRIBE biomarker_data;

SELECT COUNT(*) AS total_records
FROM biomarker_data;

-- Group distribution (CHM vs non-CHM) --
SELECT
    group_type,
    COUNT(*) AS total_patients
FROM biomarker_data
GROUP BY group_type;

-- Missing values check
SELECT
    SUM(bmp15_pg_ml IS NULL) AS bmp15_nulls,
    SUM(lif_pg_ml IS NULL) AS lif_nulls
FROM biomarker_data;

-- Descriptive statistics --
SELECT
    MIN(bmp15_pg_ml) AS min_bmp15,
    MAX(bmp15_pg_ml) AS max_bmp15,
    AVG(bmp15_pg_ml) AS mean_bmp15,
    STDDEV(bmp15_pg_ml) AS std_bmp15,
    
    MIN(lif_pg_ml) AS min_lif,
    MAX(lif_pg_ml) AS max_lif,
    AVG(lif_pg_ml) AS mean_lif,
    STDDEV(lif_pg_ml) AS std_lif
FROM biomarker_data;

-- Group-wise statistics --
SELECT
    group_type,
    COUNT(*) AS count,
    AVG(bmp15_pg_ml) AS mean_bmp15,
    STDDEV(bmp15_pg_ml) AS std_bmp15,
    AVG(lif_pg_ml) AS mean_lif,
    STDDEV(lif_pg_ml) AS std_lif
FROM biomarker_data
GROUP BY group_type;

-- Check distribution -- 
SELECT
    group_type,
    FLOOR(bmp15_pg_ml / 5) * 5 AS bmp15_range,
    COUNT(*) AS frequency
FROM biomarker_data
GROUP BY group_type, bmp15_range
ORDER BY bmp15_range;

-- DATA PREPROCESSING -- 
DELETE FROM biomarker_data
WHERE bmp15_pg_ml <= 0 OR lif_pg_ml <= 0;

-- Outlier detection -- 
-- Q1 (25th percentile)
WITH ordered AS (
    SELECT
        bmp15_pg_ml,
        ROW_NUMBER() OVER (ORDER BY bmp15_pg_ml) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM biomarker_data
)
SELECT
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS q1_bmp15,
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END) AS q3_bmp15
FROM ordered;

WITH ordered AS (
    SELECT
        lif_pg_ml,
        ROW_NUMBER() OVER (ORDER BY lif_pg_ml) AS rn,
        COUNT(*) OVER () AS total_rows
    FROM biomarker_data
)
SELECT
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS q1_lif,
    MAX(CASE WHEN rn = FLOOR(total_rows * 0.75) THEN lif_pg_ml END) AS q3_lif
FROM ordered;

WITH ranked AS (
    SELECT
        bmp15_pg_ml,
        lif_pg_ml,
        ROW_NUMBER() OVER (ORDER BY bmp15_pg_ml) AS rn_bmp,
        ROW_NUMBER() OVER (ORDER BY lif_pg_ml) AS rn_lif,
        COUNT(*) OVER () AS total_rows
    FROM biomarker_data
)
SELECT
    MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END)
    - MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END)
    AS iqr_bmp15,

    MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END)
    - MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END)
    AS iqr_lif
FROM ranked;

WITH stats AS (
    SELECT
        -- BMP15
        MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS q1_bmp,
        MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END) AS q3_bmp,

        -- LIF
        MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS q1_lif,
        MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END) AS q3_lif
    FROM (
        SELECT
            bmp15_pg_ml,
            lif_pg_ml,
            ROW_NUMBER() OVER (ORDER BY bmp15_pg_ml) AS rn_bmp,
            ROW_NUMBER() OVER (ORDER BY lif_pg_ml) AS rn_lif,
            COUNT(*) OVER () AS total_rows
        FROM biomarker_data
    ) t
)
SELECT
    q1_bmp,
    q3_bmp,
    (q3_bmp - q1_bmp) AS iqr_bmp,
    q1_lif,
    q3_lif,
    (q3_lif - q1_lif) AS iqr_lif,

    -- Bounds
    (q1_bmp - 1.5 * (q3_bmp - q1_bmp)) AS bmp15_lower,
    (q3_bmp + 1.5 * (q3_bmp - q1_bmp)) AS bmp15_upper,

    (q1_lif - 1.5 * (q3_lif - q1_lif)) AS lif_lower,
    (q3_lif + 1.5 * (q3_lif - q1_lif)) AS lif_upper
FROM stats;

WITH bounds AS (
    SELECT
        (q1_bmp - 1.5 * iqr_bmp) AS bmp_low,
        (q3_bmp + 1.5 * iqr_bmp) AS bmp_high,
        (q1_lif - 1.5 * iqr_lif) AS lif_low,
        (q3_lif + 1.5 * iqr_lif) AS lif_high
    FROM (
        SELECT
            MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS q1_bmp,
            MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END) AS q3_bmp,
            MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS q1_lif,
            MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END) AS q3_lif,
            MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END)
            - MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS iqr_bmp,
            MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END)
            - MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS iqr_lif
        FROM (
            SELECT
                bmp15_pg_ml,
                lif_pg_ml,
                ROW_NUMBER() OVER (ORDER BY bmp15_pg_ml) AS rn_bmp,
                ROW_NUMBER() OVER (ORDER BY lif_pg_ml) AS rn_lif,
                COUNT(*) OVER () AS total_rows
            FROM biomarker_data
        ) x
    ) y
)
SELECT
    *,
    CASE
        WHEN bmp15_pg_ml < bmp_low OR bmp15_pg_ml > bmp_high THEN 1
        ELSE 0
    END AS bmp15_outlier,

    CASE
        WHEN lif_pg_ml < lif_low OR lif_pg_ml > lif_high THEN 1
        ELSE 0
    END AS lif_outlier
FROM biomarker_data
CROSS JOIN bounds;

SELECT
    SUM(bmp15_outlier) AS bmp15_outliers,
    SUM(lif_outlier) AS lif_outliers
FROM (
    SELECT
        CASE WHEN bmp15_pg_ml < bmp_low OR bmp15_pg_ml > bmp_high THEN 1 ELSE 0 END AS bmp15_outlier,
        CASE WHEN lif_pg_ml < lif_low OR lif_pg_ml > lif_high THEN 1 ELSE 0 END AS lif_outlier
    FROM biomarker_data
    CROSS JOIN (
        SELECT
            (q1_bmp - 1.5 * iqr_bmp) AS bmp_low,
            (q3_bmp + 1.5 * iqr_bmp) AS bmp_high,
            (q1_lif - 1.5 * iqr_lif) AS lif_low,
            (q3_lif + 1.5 * iqr_lif) AS lif_high
        FROM (
            SELECT
                MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS q1_bmp,
                MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END) AS q3_bmp,
                MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS q1_lif,
                MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END) AS q3_lif,
                MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.75) THEN bmp15_pg_ml END)
                - MAX(CASE WHEN rn_bmp = FLOOR(total_rows * 0.25) THEN bmp15_pg_ml END) AS iqr_bmp,
                MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.75) THEN lif_pg_ml END)
                - MAX(CASE WHEN rn_lif = FLOOR(total_rows * 0.25) THEN lif_pg_ml END) AS iqr_lif
            FROM (
                SELECT
                    bmp15_pg_ml,
                    lif_pg_ml,
                    ROW_NUMBER() OVER (ORDER BY bmp15_pg_ml) AS rn_bmp,
                    ROW_NUMBER() OVER (ORDER BY lif_pg_ml) AS rn_lif,
                    COUNT(*) OVER () AS total_rows
                FROM biomarker_data
            ) t
        ) s
    ) b
) o;















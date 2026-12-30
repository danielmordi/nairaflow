CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS bronze.paysim_raw (
    step text, type text, amount text,
    name_orig text, oldbalance_org text, newbalance_orig text,
    name_dest text, oldbalance_dest text, newbalance_dest text,
    is_fraud text, is_flagged_fraud text,
    ingested_at timestamptz NOT NULL DEFAULT now(),
    source_file text NOT NULL,
    source_row bigint NOT NULL,
    UNIQUE (source_file, source_row)
);

CREATE TABLE IF NOT EXISTS silver.transactions (
    source_file text NOT NULL,
    source_row bigint NOT NULL,
    step integer NOT NULL,
    type text NOT NULL,
    amount numeric(18,2) NOT NULL CHECK (amount >= 0),
    name_orig text NOT NULL,
    oldbalance_org numeric(18,2) NOT NULL,
    newbalance_orig numeric(18,2) NOT NULL,
    name_dest text NOT NULL,
    oldbalance_dest numeric(18,2) NOT NULL,
    newbalance_dest numeric(18,2) NOT NULL,
    is_fraud boolean NOT NULL,
    is_flagged_fraud boolean NOT NULL,
    is_zero_amount boolean NOT NULL,
    PRIMARY KEY (source_file, source_row)
);

CREATE OR REPLACE VIEW gold.summary_by_type AS
SELECT type,
       COUNT(*) AS transactions,
       SUM(amount) AS total_amount,
       COUNT(*) FILTER (WHERE is_fraud) AS fraud_cases
FROM silver.transactions
GROUP BY type;

CREATE TABLE IF NOT EXISTS silver.rejected_rows (
    source_file text NOT NULL,
    source_row bigint NOT NULL,
    reasons text NOT NULL,
    PRIMARY KEY (source_file, source_row)
);
INSERT INTO silver.transactions
SELECT
    source_file, source_row,
    step::integer, type, amount::numeric,
    name_orig, oldbalance_org::numeric, newbalance_orig::numeric,
    name_dest, oldbalance_dest::numeric, newbalance_dest::numeric,
    is_fraud::boolean, is_flagged_fraud::boolean,
    amount::numeric = 0
FROM bronze.paysim_raw
ON CONFLICT (source_file, source_row) DO NOTHING;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM bronze.paysim_raw)
       <> (SELECT COUNT(*) FROM silver.transactions) THEN
        RAISE EXCEPTION 'Bronze and Silver row counts differ';
    END IF;
END $$;
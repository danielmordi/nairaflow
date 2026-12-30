INSERT INTO silver.transactions
SELECT
    source_file, source_row,
    step::integer, type, amount::numeric,
    name_orig, oldbalance_org::numeric, newbalance_orig::numeric,
    name_dest, oldbalance_dest::numeric, newbalance_dest::numeric,
    is_fraud::boolean, is_flagged_fraud::boolean,
    amount::numeric = 0
FROM bronze.paysim_raw AS b
WHERE NOT EXISTS (
    SELECT 1 FROM silver.rejected_rows AS r
    WHERE r.source_file = b.source_file
      AND r.source_row = b.source_row
)
ON CONFLICT (source_file, source_row) DO NOTHING;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM bronze.paysim_raw)
       <> (SELECT COUNT(*) FROM silver.transactions)
        + (SELECT COUNT(*) FROM silver.rejected_rows) THEN
        RAISE EXCEPTION 'Row counts do not reconcile';
    END IF;
END $$;
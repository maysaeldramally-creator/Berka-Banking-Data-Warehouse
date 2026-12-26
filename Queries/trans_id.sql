SELECT
    trans_id,
    COUNT(*) AS duplicate_count
FROM bronze.core_trans
GROUP BY trans_id
HAVING COUNT(*) > 1;
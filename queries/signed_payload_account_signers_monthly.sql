-- Signed payload signers (CAP-40, Protocol 19) on Stellar pubnet, all time.
-- Dataset: crypto-stellar.crypto_stellar (public). Run in the BigQuery console.
-- A signed payload signer's strkey starts with 'P'. It can appear in two places:
--   A) as an account signer (SetOptions)          -> account_signers
--   B) as a transaction extra signer (precondition) -> history_transactions.extra_signers
-- Signed payload signers cannot exist before Protocol 19 (June 2022), so the
-- closed_at filters below only cut scan cost; they drop no matching rows.

-- A2. Account signers: monthly activity.
SELECT
  DATE_TRUNC(DATE(closed_at), MONTH)        AS month,
  COUNTIF(NOT deleted)                      AS added_or_updated,
  COUNTIF(deleted)                          AS removed,
  COUNT(DISTINCT account_id)                AS accounts
FROM `crypto-stellar.crypto_stellar.account_signers`
WHERE STARTS_WITH(signer, 'P')
  AND closed_at >= '2022-05-01'
GROUP BY month
ORDER BY month;

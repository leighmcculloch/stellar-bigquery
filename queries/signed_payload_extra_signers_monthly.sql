-- Signed payload signers (CAP-40, Protocol 19) on Stellar pubnet, all time.
-- Dataset: crypto-stellar.crypto_stellar (public). Run in the BigQuery console.
-- A signed payload signer's strkey starts with 'P'. It can appear in two places:
--   A) as an account signer (SetOptions)          -> account_signers
--   B) as a transaction extra signer (precondition) -> history_transactions.extra_signers
-- Signed payload signers cannot exist before Protocol 19 (June 2022), so the
-- closed_at filters below only cut scan cost; they drop no matching rows.

-- B2. Transaction extra signers: monthly use of signed payload signers.
SELECT
  DATE_TRUNC(DATE(t.closed_at), MONTH)      AS month,
  COUNT(DISTINCT t.transaction_hash)        AS transactions,
  COUNTIF(t.successful)                     AS successful,
  COUNT(DISTINCT t.account)                 AS source_accounts
FROM `crypto-stellar.crypto_stellar.history_transactions` t,
  UNNEST(t.extra_signers) AS es
WHERE STARTS_WITH(es, 'P')
  AND t.closed_at >= '2022-05-01'
GROUP BY month
ORDER BY month;

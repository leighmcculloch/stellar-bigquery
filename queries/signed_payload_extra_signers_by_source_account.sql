-- Signed payload signers (CAP-40, Protocol 19) on Stellar pubnet, all time.
-- Dataset: crypto-stellar.crypto_stellar (public). Run in the BigQuery console.
-- A signed payload signer's strkey starts with 'P'. It can appear in two places:
--   A) as an account signer (SetOptions)          -> account_signers
--   B) as a transaction extra signer (precondition) -> history_transactions.extra_signers
-- Signed payload signers cannot exist before Protocol 19 (June 2022), so the
-- closed_at filters below only cut scan cost; they drop no matching rows.

-- B3. Who uses them: every source account with a signed-payload extra signer,
--     with one sample transaction per account (its most recent such tx).
SELECT
  t.account                                 AS source_account,
  COUNT(DISTINCT t.transaction_hash)        AS transactions,
  COUNTIF(t.successful)                     AS successful,
  MIN(t.closed_at)                          AS first_seen,
  MAX(t.closed_at)                          AS last_seen,
  ARRAY_AGG(STRUCT(t.transaction_hash, t.closed_at, t.successful, es AS signed_payload_signer)
            ORDER BY t.closed_at DESC LIMIT 1)[OFFSET(0)] AS sample_tx
FROM `crypto-stellar.crypto_stellar.history_transactions` t,
  UNNEST(t.extra_signers) AS es
WHERE STARTS_WITH(es, 'P')
  AND t.closed_at >= '2022-05-01'
GROUP BY source_account
ORDER BY transactions DESC;

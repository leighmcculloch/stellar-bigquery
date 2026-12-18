-- Signed payload signers (CAP-40, Protocol 19) on Stellar pubnet, all time.
-- Dataset: crypto-stellar.crypto_stellar (public). Run in the BigQuery console.
-- A signed payload signer's strkey starts with 'P'. It can appear in two places:
--   A) as an account signer (SetOptions)          -> account_signers
--   B) as a transaction extra signer (precondition) -> history_transactions.extra_signers
-- Signed payload signers cannot exist before Protocol 19 (June 2022), so the
-- closed_at filters below only cut scan cost; they drop no matching rows.

-- B1. Transaction extra signers: all-time totals, by signer type for context
--     (G = ed25519, T = pre-auth tx, X = sha256 hash, P = signed payload).
SELECT
  SUBSTR(es, 1, 1)                          AS signer_type,
  COUNT(*)                                  AS extra_signer_uses,
  COUNT(DISTINCT t.transaction_hash)        AS transactions,
  COUNTIF(t.successful)                     AS successful_uses,
  COUNT(DISTINCT t.account)                 AS distinct_source_accounts,
  COUNT(DISTINCT es)                        AS distinct_signers,
  MIN(t.closed_at)                          AS first_seen,
  MAX(t.closed_at)                          AS last_seen
FROM `crypto-stellar.crypto_stellar.history_transactions` t,
  UNNEST(t.extra_signers) AS es
WHERE t.closed_at >= '2022-05-01'
GROUP BY signer_type
ORDER BY extra_signer_uses DESC;

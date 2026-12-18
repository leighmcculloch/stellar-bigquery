-- Signed payload signers (CAP-40, Protocol 19) on Stellar pubnet, all time.
-- Dataset: crypto-stellar.crypto_stellar (public). Run in the BigQuery console.
-- A signed payload signer's strkey starts with 'P'. It can appear in two places:
--   A) as an account signer (SetOptions)          -> account_signers
--   B) as a transaction extra signer (precondition) -> history_transactions.extra_signers
-- Signed payload signers cannot exist before Protocol 19 (June 2022), so the
-- closed_at filters below only cut scan cost; they drop no matching rows.

-- A1. Account signers: all-time totals and how many are still in place.
WITH changes AS (
  SELECT account_id, signer, weight, deleted, closed_at, ledger_sequence
  FROM `crypto-stellar.crypto_stellar.account_signers`
  WHERE STARTS_WITH(signer, 'P')
    AND closed_at >= '2022-05-01'
),
latest AS (
  SELECT *
  FROM changes
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY account_id, signer ORDER BY ledger_sequence DESC, deleted DESC) = 1
)
SELECT
  (SELECT COUNT(*)                   FROM changes)                     AS signer_change_rows,
  (SELECT COUNT(DISTINCT signer)     FROM changes)                     AS distinct_p_signers_ever,
  (SELECT COUNT(DISTINCT account_id) FROM changes)                     AS accounts_ever_with_p_signer,
  (SELECT MIN(closed_at)             FROM changes)                     AS first_seen,
  (SELECT MAX(closed_at)             FROM changes)                     AS last_seen,
  (SELECT COUNT(*)                   FROM latest WHERE NOT deleted)    AS p_signers_active_now,
  (SELECT COUNT(DISTINCT account_id) FROM latest WHERE NOT deleted)    AS accounts_with_p_signer_now;

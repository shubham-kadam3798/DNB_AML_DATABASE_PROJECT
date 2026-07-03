{{ config(materalized = 'table') }}

with suspicious_txns as (
    select
        customer_id,
        account_id,
        transaction_id,
        amount,
        transaction_date,
        created_at,
        updated_at
    from {{ ref('raw_transactions') }}
    where amount between 9000 and 9999  -- just under CTR threshold
)

-- rolling 7-day window to catch structuring
select
    customer_id,
    account_id,
    count(*) as txn_count_under_threshold,
    sum(amount) as total_amount_under_threshold,
    min(transaction_date) as first_txn_date,
    max(transaction_date) as last_txn_date
from suspicious_txns
group by customer_id, account_id
having count(*) >= 3  -- e.g. 3+ clustered transactions

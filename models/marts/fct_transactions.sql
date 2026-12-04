{{ config(
    materialized='incremental',
    schema='MARTS',
    unique_key='txn_id',
    incremental_strategy='merge'
) }}

select
    txn_id, account_id, txn_type, amount,
    channel, txn_status, txn_ts, updated_at
from {{ source('core_banking', 'transactions') }}

{% if is_incremental() %}
  where updated_at >= (
      select dateadd('hour', -24, max(updated_at)) from {{ this }}
  )
{% endif %}
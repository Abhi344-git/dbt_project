{{
config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='rrn',
    database='APBB_BANK',
    schema='GOLD'
)
}}

with npci_silver as (

select *
from {{ ref('NPCI_silver') }}

),

npci_snapshot as (

select
rrn,
dbt_scd_id,
dbt_valid_from,
dbt_valid_to

from {{ ref('npci_transaction_snapshot') }}
where dbt_valid_to is null

),

final as (

select

-- surrogate key

sha2(npci_silver.rrn,256) as transaction_sk,

-- snapshot version key

npci_snapshot.dbt_scd_id as transaction_version_sk,

-- transaction details

npci_silver.rrn,
npci_silver.upi_txn_id,
npci_silver.txn_date,
npci_silver.txn_time,
npci_silver.settlement_date,
npci_silver.settlement_cycle,
npci_silver.product,
npci_silver.role,

-- measures

npci_silver.amount_paise,
(npci_silver.amount_paise / 100)::number(18,2) as amount_inr,

-- transaction status

npci_silver.response_code,
npci_silver.txn_status,

-- bank details

npci_silver.remitter_ifsc,
npci_silver.remitter_bank,
npci_silver.beneficiary_ifsc,
npci_silver.beneficiary_bank,

-- business keys

npci_silver.customer_id,
npci_silver.account_id,

-- system columns

npci_silver.sys_ingested_at,
npci_snapshot.dbt_valid_from,
npci_snapshot.dbt_valid_to

from npci_silver

left join npci_snapshot
on npci_silver.rrn = npci_snapshot.rrn

)

select *
from final
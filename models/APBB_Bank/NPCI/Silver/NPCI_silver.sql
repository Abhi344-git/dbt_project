{{
config(
materialized='incremental',
incremental_strategy='merge',
unique_key='rrn',
database='APBB_BANK',
schema='Silver'
)
}}

with validated_data as (
{{ npci_validation(ref('NPCI_bronze')) }}
)

select
rrn,
upi_txn_id,
txn_date,
txn_time,
settlement_date,
settlement_cycle,
product,
role,
amount_paise,
response_code,
txn_status,
remitter_ifsc,
remitter_bank,
beneficiary_ifsc,
beneficiary_bank,
customer_id,
account_id,
sys_batch_id,
sys_source_system,
sys_source_file_name,
sys_record_hash,
sys_ingested_at
from validated_data

where status_record = 'valid'

qualify row_number() over (
partition by rrn
order by sys_ingested_at desc,sys_record_hash desc
) = 1
{{
config(
materialized='incremental',
incremental_strategy='merge',
unique_key='sys_record_hash',
database='APBB_BANK',
schema='Quarantine'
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
sys_ingested_at,
original_record,
validation_error,
status_record
from validated_data

where status_record = 'invalid'

qualify row_number() over (
partition by sys_record_hash
order by sys_ingested_at desc
) = 1
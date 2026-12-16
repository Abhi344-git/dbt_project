{% macro npci_validation(source_table) %}

with npci_bronze as (
select *
from {{ source_table }}

{% if is_incremental() %}
where sys_ingested_at >= (
select coalesce(max(sys_ingested_at),'1900-01-01')
from {{ this }}
)
{% endif %}
),

cleaned as (
select
object_construct_keep_null(*) as original_record,

nullif(trim(rrn),'') as rrn,
nullif(trim(upi_txn_id),'') as upi_txn_id,
try_to_date(trim(txn_date)) as txn_date,
try_to_time(trim(txn_time)) as txn_time,
try_to_date(trim(settlement_date)) as settlement_date,
trim(settlement_cycle) as settlement_cycle,
upper(trim(product)) as product,
upper(trim(role)) as role,
try_cast(trim(amount_paise) as number(18,0)) as amount_paise,
trim(response_code) as response_code,
upper(trim(txn_status)) as txn_status,
upper(trim(remitter_ifsc)) as remitter_ifsc,
upper(trim(remitter_bank)) as remitter_bank,
upper(trim(beneficiary_ifsc)) as beneficiary_ifsc,
upper(trim(beneficiary_bank)) as beneficiary_bank,
nullif(trim(customer_id),'') as customer_id,
nullif(trim(account_id),'') as account_id,
sys_batch_id,
sys_source_system,
sys_source_file_name,
sys_record_hash,
sys_ingested_at
from npci_bronze
),

validated as (
select *,
nullif(array_to_string(
array_construct_compact(
iff(rrn is null,'missing rrn',null),
iff(upi_txn_id is null,'missing upi_txn_id',null),
iff(txn_date is null,'invalid txn_date',null),
iff(txn_time is null,'invalid txn_time',null),
iff(settlement_date is null,'invalid settlement_date',null),
iff(amount_paise is null,'invalid amount_paise',null),
iff(amount_paise <= 0,'non-positive amount',null),
iff(customer_id is null,'missing customer_id',null),
iff(account_id is null,'missing account_id',null)
),' | '),'') as validation_error
from cleaned
)

select *,
iff(validation_error is null,'valid','invalid') as status_record
from validated

{% endmacro %}
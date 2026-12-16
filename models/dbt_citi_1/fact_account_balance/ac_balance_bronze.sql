{{
    config(
        materialized='incremental',
        database='APBB_BANK',
        schema='BRONZE'
    )
}}

select *
from {{ source('NPCI_bronze', 'NPCI_SETTLEMENT_WIDE') }}

{% if is_incremental() %}
where sys_ingested_at > (
    select coalesce(max(sys_ingested_at), '1900-01-01')
    from {{ this }}
)
{% endif %}
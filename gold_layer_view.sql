CREATE OR ALTER VIEW jhughes.fa_gold_client_billing_view AS

    select 
        f.CLIENT_ID						    as client_id				
        ,CONTACT_NAME						as client_name
        ,datetrunc(mm, TIMESLIP_DATED_ON)	as work_month
        ,avg(INVOICE_TOTAL_VALUE)			as invoice_total_value		--average as this will be duplicated on every row with the same invoice_id
        ,count(distinct PROJECT_ID)			as no_projects				
        ,count(distinct USER_ID)			as no_consultants
        ,sum(HOURS)							as hours					--sum as granularity matches fact tabel
    from jhughes.fa_silver_timeslips_fact f
    left join jhughes.fa_silver_invoices i
        on f.INVOICE_ID = i.INVOICE_ID
    left join jhughes.fa_silver_clients c
        on f.CLIENT_ID = c.CLIENT_ID
    group by 
        f.client_id
        ,CONTACT_NAME
        ,datetrunc(mm, TIMESLIP_DATED_ON)
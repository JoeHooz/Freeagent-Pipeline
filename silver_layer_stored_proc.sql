CREATE OR ALTER PROCEDURE [jhughes].[generate_silver_layer] AS


BEGIN;


SET NOCOUNT ON;


BEGIN TRANSACTION;


--Create and populate the silver projects table 
    truncate table jhughes.fa_silver_projects

    insert into jhughes.fa_silver_projects (
        PROJECT_ID
    )
    select
        distinct cast(PROJECT_ID as int) as PROJECT_ID
    from [raw].[freeagent]
    where PROJECT_ID is not null;

--Create and populate silver invoices table (can use distinct as the nuneric fields are already duplicated across the same invoice id)
    truncate table jhughes.fa_silver_invoices

    insert into jhughes.fa_silver_invoices (
        INVOICE_ID, INVOICE_CREATED_AT, INVOICE_DATED_ON, INVOICE_UPDATED_AT, INVOICE_DUE_ON, INVOICE_PAID_ON, INVOICE_PAID_VALUE, INVOICE_TOTAL_VALUE, INVOICE_STATUS
    )
    select distinct
        cast (INVOICE_ID as int)						as	INVOICE_ID
        ,convert(datetime2, INVOICE_CREATED_AT, 127 )	as	INVOICE_CREATED_AT
        ,convert(datetime2, INVOICE_DATED_ON, 127)		as	INVOICE_DATED_ON
        ,convert(datetime2, INVOICE_UPDATED_AT, 127)	as	INVOICE_UPDATED_AT
        ,convert(datetime2, INVOICE_DUE_ON, 127)		as	INVOICE_DUE_ON
        ,convert(datetime2, INVOICE_PAID_ON, 127)		as	INVOICE_PAID_ON
        ,cast(INVOICE_PAID_VALUE as float)				as	INVOICE_PAID_VALUE
        ,cast(INVOICE_TOTAL_VALUE as float)				as	INVOICE_TOTAL_VALUE
        ,INVOICE_STATUS
    from [raw].[freeagent]
    where USER_ID is not null;

--Create and populate silver users table
    truncate table jhughes.fa_silver_users

    insert into jhughes.fa_silver_users (
        USER_ID, USER_CREATED_AT, USER_UPDATED_AT, FIRST_NAME, LAST_NAME, EMAIL
    )
    select distinct
        cast(USER_ID as int)						as USER_ID
        ,convert(datetime2, USER_CREATED_AT, 127)	as USER_CREATED_AT
        ,convert(datetime2, USER_UPDATED_AT, 127)	as USER_UPDATED_AT
        ,FIRST_NAME
        ,LAST_NAME
        ,EMAIL
    from [raw].[freeagent] 
    where USER_ID is not null;

--Create and populate silver tasks table
    truncate table jhughes.fa_silver_tasks

    insert into jhughes.fa_silver_tasks (
        TASK_ID, TASK_CREATED_AT, TASK_UPDATED_AT, IS_BILLABLE, BILLING_RATE, CURRENCY, TASK_NAME, BILLING_PERIOD
    )
    select distinct 
        cast(TASK_ID as int)						as TASK_ID
        ,convert(datetime2, TASK_CREATED_AT, 127)	as TASK_CREATED_AT
        ,convert(datetime2, TASK_UPDATED_AT, 127)	as TASK_UPDATED_AT
        ,cast(IS_BILLABLE as bit)					as IS_BILLABLE
        ,cast(BILLING_RATE as float)				as BILLING_RATE
        ,CURRENCY
        ,TASK_NAME
        ,BILLING_PERIOD
    from [raw].[freeagent] 
    where TASK_ID is not null;

--Create and populate silver clients table
    truncate table jhughes.fa_silver_clients

    insert into jhughes.fa_silver_clients (
        CONTACT_NAME, CLIENT_ID
    )
    select distinct
        CONTACT_NAME
        ,hashbytes('SHA2_256', contact_name) as CLIENT_ID
    from [raw].[freeagent]
    where hashbytes('SHA2_256', contact_name) is not null;

--Create and populate silver timeslips (fact) table 
    truncate table jhughes.fa_silver_timeslips_fact

    insert into jhughes.fa_silver_timeslips_fact (
        TIMESLIP_ID, TIMESLIP_DATED_ON, TIMESLIP_CREATED_AT, TIMESLIP_UPDATED_AT, HOURS, USER_ID, TASK_ID, PROJECT_ID, INVOICE_ID, CLIENT_ID, COMMENT
    )
    select
        cast(TIMESLIP_ID as int)						as TIMESLIP_ID
        ,convert(datetime2, TIMESLIP_DATED_ON, 127)		as TIMESLIP_DATED_ON
        ,convert(datetime2, TIMESLIP_CREATED_AT, 127)	as TIMESLIP_CREATED_AT
        ,convert(datetime2, TIMESLIP_UPDATED_AT, 127)	as TIMESLIP_UPDATED_AT
        ,cast(HOURS as float)							as HOURS
        ,cast(USER_ID as int)							as USER_ID
        ,cast(TASK_ID as int)							as TASK_ID
        ,cast(PROJECT_ID as int)						as PROJECT_ID
        ,cast(INVOICE_ID as int)						as INVOICE_ID
        ,CLIENT_ID
        ,COMMENT
    from [raw].[freeagent] r
    left join jhughes.fa_silver_clients c
    on r.CONTACT_NAME = c.CONTACT_NAME
    where TIMESLIP_ID is not null;


COMMIT TRANSACTION;


END;


GO


EXEC [jhughes].[generate_silver_layer];
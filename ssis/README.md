# SSIS package for INTF_RG_SCR_AR export

`Export_INTF_RG_SCR_AR.dtsx` copies data for `[dbo].[INTF_RG_SCR_AR]` from one SQL Server to another.

## Configuration

Before running the package, update these placeholders:

1. In the `DestinationSqlServer` connection manager:
   - `DESTINATION_SERVER`
   - `DESTINATION_DATABASE`
2. In the Execute SQL Task statement:
   - `SOURCE_LINKED_SERVER`
   - `SOURCE_DATABASE`

The package runs on the destination SQL Server connection and selects from the source through a SQL Server linked server:

```sql
[SOURCE_LINKED_SERVER].[SOURCE_DATABASE].[dbo].[INTF_RG_SCR_AR]
```

## Behavior

The package performs a full refresh of the destination table:

1. Starts a transaction.
2. Truncates `[dbo].[INTF_RG_SCR_AR]` on the destination.
3. Inserts all rows from the source table into the destination table.
4. Commits the transaction.

The destination table must already exist. Use `../sql/create_intf_rg_scr_ar.sql` to create it before running the package.

If the destination table is referenced by foreign keys and cannot be truncated, replace `TRUNCATE TABLE` in the package SQL with a `DELETE FROM [dbo].[INTF_RG_SCR_AR]` statement.

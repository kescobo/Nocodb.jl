# [API Reference](@id api)

## Configuration

```@docs
NocoCfg
NocoDB
configure!
Nocodb.load_config
```

## Query DSL

```@docs
DBFilter
@dbf_str
Nocodb.DBCompoundFilter
DBSort
build_query
```

## Records

```@docs
list_records
create_record
create_records
update_record
delete_record
```

## Meta — Tables

```@docs
list_tables
get_table
create_table
update_table
delete_table
```

## Meta — Fields

```@docs
list_fields
create_field
update_field
delete_field
```

## Meta — Views

```@docs
list_views
create_view
delete_view
```

## Exceptions

```@docs
NocoBadRequest
NocoUnauthorized
NocoNotFound
NocoRateLimit
NocoServerError
```

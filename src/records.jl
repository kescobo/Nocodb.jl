const DATA_BASE = "/api/v3/db/data/nch"

"""
    list_records(client, table_id; where, sort, fields, limit, offset)

Return a page of rows from `table_id`. All keyword arguments are optional and
map directly to [`build_query`](@ref).

Returns the parsed JSON response, typically a `Dict` with `"list"` and
`"pageInfo"` keys.

```julia
# All active users, sorted by name, first 50
list_records(client, "md_users";
    where  = dbf"Status,eq,active",
    sort   = DBSort("Name"),
    limit  = 50,
)
```

!!! note "No single-record endpoint in v3"
    NocoDB's v3 API has no `GET /records/{id}` endpoint. To fetch one row by
    primary key use a `where` filter and `limit=1`.
"""
function list_records(client::NocoDB, table_id::String; where=nothing,
                      sort=nothing, fields=nothing, limit=nothing, offset=nothing)
    _request_with_retry(client, :GET, "$DATA_BASE/$table_id/records";
                        query=build_query(;where,sort,fields,limit,offset))
end

"""
    create_record(client, table_id, record)

Insert a single row into `table_id`. `record` should be a `Dict` mapping
column names to values.

Returns the created row as a `Dict`.

```julia
create_record(client, "md_tasks", Dict("Title" => "Buy milk", "Done" => false))
```
"""
function create_record(client::NocoDB, table_id::String, record)
    _request_with_retry(client, :POST, "$DATA_BASE/$table_id/records"; body=record)
end

"""
    create_records(client, table_id, records)

Insert multiple rows in a single request. `records` must be an `AbstractVector`
of `Dict`s.

Returns the list of created rows.

```julia
create_records(client, "md_tasks", [
    Dict("Title" => "Buy milk"),
    Dict("Title" => "Walk dog"),
])
```
"""
function create_records(client::NocoDB, table_id::String, records::AbstractVector)
    _request_with_retry(client, :POST, "$DATA_BASE/$table_id/records"; body=records)
end

"""
    update_record(client, table_id, row_id, changes)

Apply a partial update to a single row identified by `row_id`. `changes` is a
`Dict` containing only the columns to update.

Returns the updated row.

```julia
update_record(client, "md_tasks", 42, Dict("Done" => true))
```
"""
function update_record(client::NocoDB, table_id::String, row_id, changes::AbstractDict)
    _request_with_retry(client, :PATCH, "$DATA_BASE/$table_id/records/$row_id"; body=changes)
end

"""
    delete_record(client, table_id, row_id)

Delete the row identified by `row_id` from `table_id`. Returns `nothing` on success.

```julia
delete_record(client, "md_tasks", 42)
```
"""
function delete_record(client::NocoDB, table_id::String, row_id)
    _request_with_retry(client, :DELETE, "$DATA_BASE/$table_id/records/$row_id")
end

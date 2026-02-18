const META_BASE = "/api/v3/meta"

# ── Tables ────────────────────────────────────────────────────────────────────

"""
    list_tables(client, base_id)

Return all tables in the given base as a parsed JSON response
(a `Dict` with a `"list"` key).
"""
list_tables(client, base_id) =
    _request_with_retry(client, :GET, "$META_BASE/bases/$base_id/tables")

"""
    get_table(client, base_id, table_id)

Return the metadata `Dict` for a single table, identified by its ID.
Performs a [`list_tables`](@ref) call and filters client-side.

Throws [`NocoNotFound`](@ref) if no table with that ID exists in the base.
"""
function get_table(client, base_id, table_id)
    tables = get(list_tables(client, base_id), "list", [])
    t = findfirst(t -> t["id"] == table_id, tables)
    isnothing(t) && throw(NocoNotFound(table_id))
    tables[t]
end

"""
    create_table(client, base_id, defn)

Create a new table in the given base. `defn` is a `Dict` following the NocoDB
table-creation schema (requires at minimum `"title"`).

Returns the created table metadata.
"""
create_table(client, base_id, defn::AbstractDict) =
    _request_with_retry(client, :POST, "$META_BASE/bases/$base_id/tables"; body=defn)

"""
    update_table(client, base_id, table_id, changes)

Apply a partial metadata update to a table. `changes` is a `Dict` of fields to update.
"""
update_table(client, base_id, table_id, changes) =
    _request_with_retry(client, :PATCH, "$META_BASE/bases/$base_id/tables/$table_id"; body=changes)

"""
    delete_table(client, base_id, table_id)

Permanently delete a table and all its data. Returns `nothing` on success.
"""
delete_table(client, base_id, table_id) =
    _request_with_retry(client, :DELETE, "$META_BASE/bases/$base_id/tables/$table_id")

# ── Fields ────────────────────────────────────────────────────────────────────

"""
    list_fields(client, table_id)

Return all fields (columns) for the given table.
"""
list_fields(client, table_id) =
    _request_with_retry(client, :GET, "$META_BASE/tables/$table_id/fields")

"""
    create_field(client, table_id, defn)

Add a new field to a table. `defn` must include at minimum `"title"` and `"uidt"`
(the NocoDB UI data type, e.g. `"SingleLineText"`, `"Number"`, `"DateTime"`).
"""
create_field(client, table_id, defn::AbstractDict) =
    _request_with_retry(client, :POST, "$META_BASE/tables/$table_id/fields"; body=defn)

"""
    update_field(client, table_id, field_id, changes)

Apply a partial metadata update to a field.
"""
update_field(client, table_id, field_id, changes) =
    _request_with_retry(client, :PATCH, "$META_BASE/tables/$table_id/fields/$field_id"; body=changes)

"""
    delete_field(client, table_id, field_id)

Delete a field from a table. Returns `nothing` on success.
"""
delete_field(client, table_id, field_id) =
    _request_with_retry(client, :DELETE, "$META_BASE/tables/$table_id/fields/$field_id")

# ── Views ─────────────────────────────────────────────────────────────────────

"""
    list_views(client, table_id)

Return all views for the given table.
"""
list_views(client, table_id) =
    _request_with_retry(client, :GET, "$META_BASE/tables/$table_id/views")

"""
    create_view(client, table_id, defn)

Create a new view for a table. `defn` must include at minimum `"title"` and
`"type"` (`"grid"`, `"gallery"`, `"form"`, or `"kanban"`).
"""
create_view(client, table_id, defn::AbstractDict) =
    _request_with_retry(client, :POST, "$META_BASE/tables/$table_id/views"; body=defn)

"""
    delete_view(client, table_id, view_id)

Delete a view. Returns `nothing` on success.
"""
delete_view(client, table_id, view_id) =
    _request_with_retry(client, :DELETE, "$META_BASE/tables/$table_id/views/$view_id")

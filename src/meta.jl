const META_BASE = "/api/v3/meta"

# Tables
list_tables(client, base_id)                      = _request_with_retry(client, :GET,    "$META_BASE/bases/$base_id/tables")
create_table(client, base_id, defn::AbstractDict) = _request_with_retry(client, :POST,   "$META_BASE/bases/$base_id/tables"; body=defn)
update_table(client, base_id, table_id, changes)  = _request_with_retry(client, :PATCH,  "$META_BASE/bases/$base_id/tables/$table_id"; body=changes)
delete_table(client, base_id, table_id)           = _request_with_retry(client, :DELETE, "$META_BASE/bases/$base_id/tables/$table_id")

function get_table(client, base_id, table_id)
    tables = get(list_tables(client, base_id), "list", [])
    t = findfirst(t -> t["id"] == table_id, tables)
    isnothing(t) && throw(NocoNotFound(table_id))
    tables[t]
end

# Fields
list_fields(client, table_id)                      = _request_with_retry(client, :GET,    "$META_BASE/tables/$table_id/fields")
create_field(client, table_id, defn::AbstractDict) = _request_with_retry(client, :POST,   "$META_BASE/tables/$table_id/fields"; body=defn)
update_field(client, table_id, field_id, changes)  = _request_with_retry(client, :PATCH,  "$META_BASE/tables/$table_id/fields/$field_id"; body=changes)
delete_field(client, table_id, field_id)           = _request_with_retry(client, :DELETE, "$META_BASE/tables/$table_id/fields/$field_id")

# Views
list_views(client, table_id)                      = _request_with_retry(client, :GET,    "$META_BASE/tables/$table_id/views")
create_view(client, table_id, defn::AbstractDict) = _request_with_retry(client, :POST,   "$META_BASE/tables/$table_id/views"; body=defn)
delete_view(client, table_id, view_id)            = _request_with_retry(client, :DELETE, "$META_BASE/tables/$table_id/views/$view_id")

module Nocodb

export configure!, NocoDB, NocoCfg
export DBFilter, DBSort, build_query, @dbf_str
export list_records, create_record, create_records, update_record, delete_record
export list_tables, get_table, create_table, update_table, delete_table
export list_fields, create_field, update_field, delete_field
export list_views, create_view, delete_view
export NocoBadRequest, NocoUnauthorized, NocoNotFound, NocoRateLimit, NocoServerError

using HTTP, JSON, Preferences

include("config.jl")
include("client.jl")
include("query.jl")
include("records.jl")
include("meta.jl")


end

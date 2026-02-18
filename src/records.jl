const DATA_BASE = "/api/v3/db/data/nch"

function list_records(client::NocoDB, table_id::String; where=nothing,
                      sort=nothing, fields=nothing, limit=nothing, offset=nothing)
    _request_with_retry(client, :GET, "$DATA_BASE/$table_id/records";
                        query=build_query(;where,sort,fields,limit,offset))
end

function create_record(client::NocoDB, table_id::String, record)
    _request_with_retry(client, :POST, "$DATA_BASE/$table_id/records"; body=record)
end

function create_records(client::NocoDB, table_id::String, records::AbstractVector)
    _request_with_retry(client, :POST, "$DATA_BASE/$table_id/records"; body=records)
end

function update_record(client::NocoDB, table_id::String, row_id, changes::AbstractDict)
    _request_with_retry(client, :PATCH, "$DATA_BASE/$table_id/records/$row_id"; body=changes)
end

function delete_record(client::NocoDB, table_id::String, row_id)
    _request_with_retry(client, :DELETE, "$DATA_BASE/$table_id/records/$row_id")
end

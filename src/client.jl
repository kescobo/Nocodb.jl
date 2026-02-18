struct NocoBadRequest   <: Exception; status::Int; body::String; end
struct NocoUnauthorized <: Exception; body::String; end
struct NocoNotFound     <: Exception; id::String; end
struct NocoRateLimit    <: Exception; end
struct NocoServerError  <: Exception; status::Int; body::String; end

struct NocoDB
    cfg::NocoCfg
end

NocoDB() = NocoDB(load_config())
NocoDB(base_url::AbstractString, api_token::AbstractString) =
    NocoDB(NocoCfg(rstrip(String(base_url), '/'), String(api_token)))

function _auth_headers(cfg::NocoCfg)
    ["Authorization" => "Bearer $(cfg.api_token)", "Content-Type" => "application/json"]
end

function _request(client::NocoDB, method::Symbol, path::String;
                  query::Vector{Pair{String,String}} = Pair{String,String}[],
                  body = nothing,
                  _http = HTTP.request)
    url     = client.cfg.base_url * path
    headers = _auth_headers(client.cfg)
    payload = isnothing(body) ? UInt8[] : Vector{UInt8}(codeunits(JSON.json(body)))
    resp    = _http(string(method), url, headers, payload;
                    query, status_exception = false)
    status  = resp.status
    rbody   = String(resp.body)
    status in (200, 201, 204) ? (isempty(rbody) ? nothing : JSON.parse(rbody)) :
    status == 400 ? throw(NocoBadRequest(status, rbody))  :
    status == 401 ? throw(NocoUnauthorized(rbody))        :
    status == 404 ? throw(NocoNotFound(""))               :
    status == 429 ? throw(NocoRateLimit())                :
    throw(NocoServerError(status, rbody))
end

function _request_with_retry(client, method, path; kwargs...)
    try
        _request(client, method, path; kwargs...)
    catch e
        e isa NocoRateLimit ? (sleep(30); _request(client, method, path; kwargs...)) : rethrow()
    end
end

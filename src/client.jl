"""
    NocoBadRequest <: Exception

Raised on HTTP 400. The `body` field contains the raw response text from the server.
"""
struct NocoBadRequest   <: Exception; status::Int; body::String; end

"""
    NocoUnauthorized <: Exception

Raised on HTTP 401. Usually means the API token is missing or invalid.
"""
struct NocoUnauthorized <: Exception; body::String; end

"""
    NocoNotFound <: Exception

Raised on HTTP 404 or when a client-side lookup (e.g. [`get_table`](@ref)) finds
no matching record. The `id` field carries the identifier that was searched for,
if known.
"""
struct NocoNotFound     <: Exception; id::String; end

"""
    NocoRateLimit <: Exception

Raised on HTTP 429. The internal retry logic catches this automatically and
retries once after a 30-second pause before re-raising.
"""
struct NocoRateLimit    <: Exception; end

"""
    NocoServerError <: Exception

Raised on any HTTP 5xx response. The `status` and `body` fields carry the
response code and raw body respectively.
"""
struct NocoServerError  <: Exception; status::Int; body::String; end

"""
    NocoDB(cfg)
    NocoDB()
    NocoDB(base_url, api_token)

Client handle for a NocoDB instance. Pass one to every data and meta function.

The no-argument constructor calls [`load_config`](@ref) to resolve credentials
from Preferences or environment variables. The two-argument form is convenient
for scripts or tests where credentials are already in hand.

```julia
# From environment / Preferences
client = NocoDB()

# Explicit credentials
client = NocoDB("https://noco.example.com", "my-api-token")
```
"""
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

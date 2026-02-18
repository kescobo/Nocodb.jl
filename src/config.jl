"""
    NocoCfg(base_url, api_token)

Holds the connection parameters for a NocoDB instance.
`base_url` is stored without a trailing slash.
Construct one directly or let [`NocoDB`](@ref) / [`load_config`](@ref) do it for you.
"""
struct NocoCfg
    base_url::String
    api_token::String
end

"""
    load_config() -> NocoCfg

Build a [`NocoCfg`](@ref) from the environment.

Resolution order (first non-empty value wins):
1. Preferences (set via [`configure!`](@ref))
2. `NOCODB_URL` / `NOCODB_TOKEN` environment variables

Throws an `ErrorException` if either value is missing.
"""
function load_config()::NocoCfg
    url   = @load_preference("base_url",  get(ENV, "NOCODB_URL",   ""))
    token = @load_preference("api_token", get(ENV, "NOCODB_TOKEN", ""))
    isempty(url)   && error("NocoDB base URL not set. Use NOCODB_URL env var or Nocodb.configure!()")
    isempty(token) && error("NocoDB API token not set. Use NOCODB_TOKEN env var or Nocodb.configure!()")
    NocoCfg(rstrip(url, '/'), token)
end

"""
    configure!(; base_url, api_token)

Persist connection settings for the current Julia project using
[Preferences.jl](https://github.com/JuliaPackaging/Preferences.jl).
Settings survive across sessions and take precedence over environment variables.

```julia
Nocodb.configure!(base_url="https://noco.example.com", api_token="your-token")
```
"""
function configure!(; base_url::String, api_token::String)
    @set_preferences!("base_url" => base_url, "api_token" => api_token)
end

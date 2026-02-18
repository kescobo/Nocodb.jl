struct NocoCfg
    base_url::String
    api_token::String
end

function load_config()::NocoCfg
    url   = @load_preference("base_url",  get(ENV, "NOCODB_URL",   ""))
    token = @load_preference("api_token", get(ENV, "NOCODB_TOKEN", ""))
    isempty(url)   && error("NocoDB base URL not set. Use NOCODB_URL env var or Nocodb.configure!()")
    isempty(token) && error("NocoDB API token not set. Use NOCODB_TOKEN env var or Nocodb.configure!()")
    NocoCfg(rstrip(url, '/'), token)
end

function configure!(; base_url::String, api_token::String)
    @set_preferences!("base_url" => base_url, "api_token" => api_token)
end

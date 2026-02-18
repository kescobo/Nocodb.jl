@testset "config" begin
    # ENV var resolution
    withenv("NOCODB_URL" => "https://example.com/", "NOCODB_TOKEN" => "tok") do
        cfg = Nocodb.load_config()
        @test cfg.base_url   == "https://example.com"  # trailing slash stripped
        @test cfg.api_token  == "tok"
    end

    # Error on missing URL
    withenv("NOCODB_URL" => "", "NOCODB_TOKEN" => "tok") do
        @test_throws ErrorException Nocodb.load_config()
    end

    # Error on missing token
    withenv("NOCODB_URL" => "https://example.com", "NOCODB_TOKEN" => "") do
        @test_throws ErrorException Nocodb.load_config()
    end

    # NocoDB convenience constructor strips trailing slash
    client = NocoDB("https://example.com/", "mytoken")
    @test client.cfg.base_url  == "https://example.com"
    @test client.cfg.api_token == "mytoken"
end

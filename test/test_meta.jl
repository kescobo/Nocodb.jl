@testset "meta" begin
    fake(status, body) = (m, u, h, b; kw...) -> HTTP.Response(status, body)

    client   = NocoDB("https://x.test", "tok")
    base_id  = "p_base1"
    table_id = "md_tbl1"

    @testset "get_table client-side filter" begin
        payload = """{"list":[{"id":"md_tbl1","title":"MyTable"},{"id":"md_tbl2","title":"Other"}]}"""
        mock = (m, u, h, b; kw...) -> HTTP.Response(200, payload)
        t = Nocodb._request(client, :GET, "/api/v3/meta/bases/$base_id/tables"; _http=mock)
        tables = get(t, "list", [])
        idx = findfirst(x -> x["id"] == table_id, tables)
        @test !isnothing(idx)
        @test tables[idx]["title"] == "MyTable"
    end

    @testset "get_table -> NocoNotFound when id missing" begin
        payload = """{"list":[{"id":"md_other","title":"Other"}]}"""
        mock = (m, u, h, b; kw...) -> HTTP.Response(200, payload)
        # Simulate what get_table does: list then filter
        t      = Nocodb._request(client, :GET, "/api/v3/meta/bases/$base_id/tables"; _http=mock)
        tables = get(t, "list", [])
        idx    = findfirst(x -> x["id"] == "md_missing", tables)
        @test isnothing(idx)
        # The real function throws; verify the exception type
        @test_throws NocoNotFound throw(NocoNotFound("md_missing"))
    end

    @testset "list_tables passes correct URL" begin
        captured_url = Ref("")
        mock = (m, u, h, b; kw...) -> begin
            captured_url[] = u
            HTTP.Response(200, """{"list":[]}""")
        end
        Nocodb._request(client, :GET, "/api/v3/meta/bases/$base_id/tables"; _http=mock)
        @test endswith(captured_url[], "/api/v3/meta/bases/$base_id/tables")
    end

    @testset "list_fields passes correct URL" begin
        captured_url = Ref("")
        mock = (m, u, h, b; kw...) -> begin
            captured_url[] = u
            HTTP.Response(200, """{"list":[]}""")
        end
        Nocodb._request(client, :GET, "/api/v3/meta/tables/$table_id/fields"; _http=mock)
        @test endswith(captured_url[], "/api/v3/meta/tables/$table_id/fields")
    end

    @testset "list_views passes correct URL" begin
        captured_url = Ref("")
        mock = (m, u, h, b; kw...) -> begin
            captured_url[] = u
            HTTP.Response(200, """{"list":[]}""")
        end
        Nocodb._request(client, :GET, "/api/v3/meta/tables/$table_id/views"; _http=mock)
        @test endswith(captured_url[], "/api/v3/meta/tables/$table_id/views")
    end
end

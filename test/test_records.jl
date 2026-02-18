@testset "records" begin
    fake(status, body) = (m, u, h, b; kw...) -> HTTP.Response(status, body)

    client = NocoDB("https://x.test", "tok")
    tid    = "md_abc123"

    @testset "list_records path and query" begin
        captured = Ref{Any}(nothing)
        mock = (m, u, h, b; kw...) -> begin
            captured[] = (method=m, url=u, query=get(kw, :query, []))
            HTTP.Response(200, """{"list":[],"pageInfo":{}}""")
        end
        result = Nocodb._request(client, :GET, "/api/v3/db/data/nch/$tid/records";
                                 query=build_query(; limit=5, offset=0),
                                 _http=mock)
        @test captured[].method == "GET"
        @test occursin(tid, captured[].url)
        @test ("limit" => "5") in captured[].query
        @test result["list"] == []
    end

    @testset "create_records serialises array body" begin
        received_body = Ref{Any}(nothing)
        mock = (m, u, h, b; kw...) -> begin
            received_body[] = String(b)
            HTTP.Response(200, """[{"Id":1}]""")
        end
        records = [Dict("Name" => "Alice"), Dict("Name" => "Bob")]
        Nocodb._request(client, :POST, "/api/v3/db/data/nch/$tid/records";
                        body=records, _http=mock)
        parsed = JSON.parse(received_body[])
        @test parsed isa Vector
        @test length(parsed) == 2
        @test parsed[1]["Name"] == "Alice"
    end

    @testset "429 -> NocoRateLimit" begin
        @test_throws NocoRateLimit Nocodb._request(client, :GET, "/some/path";
                                                   _http=fake(429, "rate limited"))
    end

    @testset "400 -> NocoBadRequest" begin
        @test_throws NocoBadRequest Nocodb._request(client, :GET, "/some/path";
                                                    _http=fake(400, "bad request"))
    end

    @testset "401 -> NocoUnauthorized" begin
        @test_throws NocoUnauthorized Nocodb._request(client, :GET, "/some/path";
                                                      _http=fake(401, "unauthorized"))
    end

    @testset "404 -> NocoNotFound" begin
        @test_throws NocoNotFound Nocodb._request(client, :GET, "/some/path";
                                                  _http=fake(404, "not found"))
    end

    @testset "500 -> NocoServerError" begin
        @test_throws NocoServerError Nocodb._request(client, :GET, "/some/path";
                                                     _http=fake(500, "server error"))
    end

    @testset "204 returns nothing" begin
        result = Nocodb._request(client, :DELETE, "/some/path";
                                 _http=fake(204, ""))
        @test isnothing(result)
    end
end

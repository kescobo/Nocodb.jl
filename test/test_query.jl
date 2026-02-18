@testset "query" begin
    @testset "DBFilter" begin
        f = DBFilter("Name", "eq", "Alice")
        @test string(f) == "(Name,eq,Alice)"

        # Symbol column
        f2 = DBFilter(:Age, "gt", 18)
        @test string(f2) == "(Age,gt,18)"

        # Invalid op
        @test_throws ErrorException DBFilter("col", "badop", "val")
    end

    @testset "@dbf_str" begin
        f = dbf"Name,eq,Alice"
        @test f isa DBFilter
        @test string(f) == "(Name,eq,Alice)"

        @test_throws LoadError eval(:(dbf"only,two"))
    end

    @testset "DBCompoundFilter" begin
        f1 = dbf"a,eq,1"
        f2 = dbf"b,neq,2"
        f3 = dbf"c,lt,3"

        @test string(f1 & f2) == "(a,eq,1)~and(b,neq,2)"
        @test string(f1 | f2) == "(a,eq,1)~or(b,neq,2)"

        # Nested
        @test string((f1 | f2) & f3) == "(a,eq,1)~or(b,neq,2)~and(c,lt,3)"
    end

    @testset "DBSort" begin
        @test string(DBSort("Name"))             == "Name"
        @test string(DBSort("Name"; desc=true))  == "-Name"
        @test string(DBSort(:Age;  desc=true))   == "-Age"
    end

    @testset "build_query" begin
        q = build_query(; limit=10, offset=5)
        @test ("limit" => "10") in q
        @test ("offset" => "5") in q

        q2 = build_query(; where=dbf"x,eq,1", fields=["a","b"])
        @test ("where"  => "(x,eq,1)") in q2
        @test ("fields" => "a,b")      in q2

        # Sort vector
        sorts = [DBSort("Name"), DBSort("Age"; desc=true)]
        q3 = build_query(; sort=sorts)
        @test ("sort" => "Name,-Age") in q3

        # Empty query
        @test build_query() == Pair{String,String}[]
    end
end

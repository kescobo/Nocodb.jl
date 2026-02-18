@testset "query" begin
    @testset "Filter" begin
        f = Filter("Name", "eq", "Alice")
        @test Nocodb._filter_str(f) == "(Name,eq,Alice)"

        # Symbol column
        f2 = Filter(:Age, "gt", 18)
        @test Nocodb._filter_str(f2) == "(Age,gt,18)"

        # Invalid op
        @test_throws ErrorException Filter("col", "badop", "val")
    end

    @testset "CompoundFilter" begin
        f1 = Filter("a", "eq", "1")
        f2 = Filter("b", "neq", "2")
        f3 = Filter("c", "lt", "3")

        compound = and(f1, f2)
        @test Nocodb._filter_str(compound) == "(a,eq,1)~and(b,neq,2)"

        compound_or = or(f1, f2)
        @test Nocodb._filter_str(compound_or) == "(a,eq,1)~or(b,neq,2)"

        # Nested
        nested = and(or(f1, f2), f3)
        @test Nocodb._filter_str(nested) == "(a,eq,1)~or(b,neq,2)~and(c,lt,3)"
    end

    @testset "Sort" begin
        s_asc  = Sort("Name")
        s_desc = Sort("Name"; desc=true)
        @test Nocodb._sort_str(s_asc)  == "Name"
        @test Nocodb._sort_str(s_desc) == "-Name"

        # Symbol
        @test Nocodb._sort_str(Sort(:Age; desc=true)) == "-Age"
    end

    @testset "build_query" begin
        q = build_query(; limit=10, offset=5)
        @test ("limit" => "10") in q
        @test ("offset" => "5") in q

        q2 = build_query(; where=Filter("x","eq","1"), fields=["a","b"])
        @test ("where"  => "(x,eq,1)") in q2
        @test ("fields" => "a,b")      in q2

        # Sort vector
        sorts = [Sort("Name"), Sort("Age"; desc=true)]
        q3 = build_query(; sort=sorts)
        @test ("sort" => "Name,-Age") in q3

        # Empty query
        @test build_query() == Pair{String,String}[]
    end
end

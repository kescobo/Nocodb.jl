const FILTER_OPS = ("eq","neq","lt","lte","gt","gte",
                    "like","nlike","is","isnot","in","notin",
                    "isblank","isnotblank")

struct Filter
    col::String; op::String; val::String
    function Filter(col, op, val)
        op in FILTER_OPS || error("Unknown op: $op")
        new(String(col), String(op), string(val))
    end
end
Filter(col::Symbol, op, val) = Filter(string(col), op, val)

struct CompoundFilter
    combinator::String
    parts::Vector{Union{Filter,CompoundFilter}}
end
and(fs...) = CompoundFilter("and", collect(Union{Filter,CompoundFilter}, fs))
or(fs...)  = CompoundFilter("or",  collect(Union{Filter,CompoundFilter}, fs))

_filter_str(f::Filter)          = "($(f.col),$(f.op),$(f.val))"
_filter_str(cf::CompoundFilter) = join(_filter_str.(cf.parts), "~$(cf.combinator)")

struct Sort
    col::String; desc::Bool
    Sort(col; desc::Bool=false) = new(String(col), desc)
end
Sort(col::Symbol; kw...) = Sort(string(col); kw...)
_sort_str(s::Sort) = s.desc ? "-$(s.col)" : s.col

function build_query(;
        where  = nothing,
        sort   = nothing,
        fields = nothing,
        limit  = nothing,
        offset = nothing)::Vector{Pair{String,String}}
    q = Pair{String,String}[]
    isnothing(where)  || push!(q, "where"  => _filter_str(where))
    isnothing(sort)   || push!(q, "sort"   => (sort isa Vector ?
                                    join(_sort_str.(sort), ",") : _sort_str(sort)))
    isnothing(fields) || push!(q, "fields" => join(fields, ","))
    isnothing(limit)  || push!(q, "limit"  => string(limit))
    isnothing(offset) || push!(q, "offset" => string(offset))
    q
end

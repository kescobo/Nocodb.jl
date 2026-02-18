const FILTER_OPS = ("eq","neq","lt","lte","gt","gte",
                    "like","nlike","is","isnot","in","notin",
                    "isblank","isnotblank")

struct DBFilter
    col::String; op::String; val::String
    function DBFilter(col, op, val)
        op in FILTER_OPS || error("Unknown op: $op")
        new(String(col), String(op), string(val))
    end
end
DBFilter(col::Symbol, op, val) = DBFilter(string(col), op, val)

macro dbf_str(s)
    parts = strip.(split(s, ","))
    length(parts) == 3 || error("dbf string must be \"col,op,val\", got: \"$s\"")
    col, op, val = parts
    :(DBFilter($col, $op, $val))
end

struct DBCompoundFilter
    combinator::String
    parts::Vector{Union{DBFilter,DBCompoundFilter}}
end

const _FilterLike = Union{DBFilter,DBCompoundFilter}
Base.:&(a::_FilterLike, b::_FilterLike) = DBCompoundFilter("and", _FilterLike[a, b])
Base.:|(a::_FilterLike, b::_FilterLike) = DBCompoundFilter("or",  _FilterLike[a, b])

Base.string(f::DBFilter)          = "($(f.col),$(f.op),$(f.val))"
Base.string(cf::DBCompoundFilter) = join(string.(cf.parts), "~$(cf.combinator)")

struct DBSort
    col::String; desc::Bool
    DBSort(col; desc::Bool=false) = new(String(col), desc)
end
DBSort(col::Symbol; kw...) = DBSort(string(col); kw...)
Base.string(s::DBSort) = s.desc ? "-$(s.col)" : s.col

function build_query(;
        where  = nothing,
        sort   = nothing,
        fields = nothing,
        limit  = nothing,
        offset = nothing)::Vector{Pair{String,String}}
    q = Pair{String,String}[]
    isnothing(where)  || push!(q, "where"  => string(where))
    isnothing(sort)   || push!(q, "sort"   => (sort isa Vector ?
                                    join(string.(sort), ",") : string(sort)))
    isnothing(fields) || push!(q, "fields" => join(fields, ","))
    isnothing(limit)  || push!(q, "limit"  => string(limit))
    isnothing(offset) || push!(q, "offset" => string(offset))
    q
end

const FILTER_OPS = ("eq","neq","lt","lte","gt","gte",
                    "like","nlike","is","isnot","in","notin",
                    "isblank","isnotblank")

"""
    DBFilter(col, op, val)

A single NocoDB row filter. `col` is the column name, `op` is one of the
supported filter operators, and `val` is the comparison value.

Supported operators: `eq`, `neq`, `lt`, `lte`, `gt`, `gte`, `like`, `nlike`,
`is`, `isnot`, `in`, `notin`, `isblank`, `isnotblank`.

Prefer the [`@dbf_str`](@ref) macro for static filters:

```julia
dbf"Status,eq,active"          # DBFilter("Status", "eq", "active")
DBFilter(:Score, "gt", 90)     # dynamic value, symbol column name
```

Combine filters with `&` (AND) and `|` (OR):

```julia
dbf"Status,eq,active" & DBFilter(:Score, "gt", 90)
dbf"Region,eq,US" | dbf"Region,eq,EU"
```
"""
struct DBFilter
    col::String; op::String; val::String
    function DBFilter(col, op, val)
        op in FILTER_OPS || error("Unknown op: $op")
        new(String(col), String(op), string(val))
    end
end
DBFilter(col::Symbol, op, val) = DBFilter(string(col), op, val)

"""
    dbf"col,op,val"

String macro that constructs a [`DBFilter`](@ref) from a compact `"col,op,val"` literal.

```julia
dbf"Name,eq,Alice"
dbf"Score,gte,100"
dbf"Email,isblank,"     # ops with no value still need the trailing comma
```

For filters with runtime values use the `DBFilter` constructor directly.
"""
macro dbf_str(s)
    parts = strip.(split(s, ","))
    length(parts) == 3 || error("dbf string must be \"col,op,val\", got: \"$s\"")
    col, op, val = parts
    :(DBFilter($col, $op, $val))
end

"""
    DBCompoundFilter

The result of combining two [`DBFilter`](@ref) or `DBCompoundFilter` values with
`&` or `|`. You will not normally construct this directly.
"""
struct DBCompoundFilter
    combinator::String
    parts::Vector{Union{DBFilter,DBCompoundFilter}}
end

const _FilterLike = Union{DBFilter,DBCompoundFilter}

Base.:&(a::_FilterLike, b::_FilterLike) = DBCompoundFilter("and", _FilterLike[a, b])
Base.:|(a::_FilterLike, b::_FilterLike) = DBCompoundFilter("or",  _FilterLike[a, b])

Base.string(f::DBFilter)          = "($(f.col),$(f.op),$(f.val))"
Base.string(cf::DBCompoundFilter) = join(string.(cf.parts), "~$(cf.combinator)")

"""
    DBSort(col; desc=false)

Specifies a sort column for [`list_records`](@ref). Pass a vector of `DBSort`
values to `build_query` to sort by multiple columns.

```julia
DBSort("Name")              # ascending
DBSort(:CreatedAt; desc=true)   # descending, symbol column name
```
"""
struct DBSort
    col::String; desc::Bool
    DBSort(col; desc::Bool=false) = new(String(col), desc)
end
DBSort(col::Symbol; kw...) = DBSort(string(col); kw...)
Base.string(s::DBSort) = s.desc ? "-$(s.col)" : s.col

"""
    build_query(; where, sort, fields, limit, offset) -> Vector{Pair{String,String}}

Assemble NocoDB query parameters from keyword arguments. All arguments are optional.

| Keyword  | Type                              | Description                              |
|----------|-----------------------------------|------------------------------------------|
| `where`  | `DBFilter` / `DBCompoundFilter`   | Row filter expression                    |
| `sort`   | `DBSort` or `Vector{DBSort}`      | Sort order; vector for multi-column sort |
| `fields` | `Vector{String}`                  | Columns to return (projection)           |
| `limit`  | `Integer`                         | Max rows per page                        |
| `offset` | `Integer`                         | Row offset for pagination                |

```julia
build_query(
    where  = dbf"Status,eq,active" & DBFilter(:Score, "gt", 50),
    sort   = [DBSort("Name"), DBSort(:Score; desc=true)],
    fields = ["Name", "Score", "Status"],
    limit  = 25,
    offset = 0,
)
```
"""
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

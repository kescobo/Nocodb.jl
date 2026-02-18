# Nocodb.jl

A Julia wrapper for the [NocoDB](https://nocodb.com) REST API (v3).

NocoDB is an open-source Airtable alternative that turns any database into a
spreadsheet-style interface. This package gives you idiomatic Julia access to
its HTTP API — filtering, sorting, paginating records, and managing table
schema — without writing raw HTTP calls.

## Package structure

| Module area | What it covers |
|-------------|----------------|
| **Configuration** | Credentials, `NocoDB` client handle |
| **Query DSL** | `DBFilter`, `DBSort`, `@dbf_str`, `build_query` |
| **Records API** | CRUD on rows (`list_records`, `create_record`, …) |
| **Meta API** | Tables, fields, views (`list_tables`, `list_fields`, …) |

## Quick example

```julia
using Nocodb

client = NocoDB("https://noco.example.com", ENV["NOCO_TOKEN"])

# Fetch active tasks, sorted by due date
data = list_records(client, "md_tasks";
    where  = dbf"Status,eq,active",
    sort   = DBSort(:DueDate),
    fields = ["Title", "DueDate", "Assignee"],
    limit  = 100,
)

for row in data["list"]
    println(row["Title"], " — due ", row["DueDate"])
end
```

See the [Tutorial](@ref tutorial) for a full walkthrough, or jump straight to
the [API Reference](@ref api).
"""

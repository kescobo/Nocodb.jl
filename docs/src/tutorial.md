# [Tutorial](@id tutorial)

This page walks through a realistic end-to-end workflow: connecting to NocoDB,
inspecting schema, reading records with filters, and writing data back.

## 1. Credentials

You need a running NocoDB instance and an API token (generate one under
*Team & Settings → API tokens*).

**Option A — environment variables (recommended for scripts)**

```bash
export NOCODB_URL=https://noco.example.com
export NOCODB_TOKEN=my-secret-token
```

Then construct the client with no arguments:

```julia
using Nocodb
client = NocoDB()
```

**Option B — persist with Preferences (recommended for interactive use)**

Run once per Julia project:

```julia
using Nocodb
Nocodb.configure!(base_url="https://noco.example.com", api_token="my-secret-token")
```

Settings are written to `LocalPreferences.toml` in your project and survive
across sessions.

**Option C — pass credentials directly**

Useful in tests or when credentials come from another source:

```julia
client = NocoDB("https://noco.example.com", my_token_variable)
```

---

## 2. Exploring the schema

Every NocoDB workspace is organised as: *workspace → base → table → field/view*.
Use the meta API to discover IDs before working with records.

```julia
# List all tables in a base (you get the base ID from the NocoDB UI URL)
tables = list_tables(client, "p_mybase123")
for t in tables["list"]
    println(t["id"], "  ", t["title"])
end
# md_abc123  Tasks
# md_def456  Projects

# Inspect the fields of a table
fields = list_fields(client, "md_abc123")
for f in fields["list"]
    println(f["title"], " (", f["uidt"], ")")
end
# Title (SingleLineText)
# DueDate (Date)
# Status (SingleSelect)
# Assignee (Collaborator)
```

---

## 3. Reading records

### Basic list

```julia
data = list_records(client, "md_abc123")
rows = data["list"]   # Vector of Dicts
println(length(rows), " rows returned")
```

### Filtering with `@dbf_str` and `DBFilter`

Use the `dbf"col,op,val"` string macro for static conditions, and `DBFilter`
directly when the value is a runtime variable:

```julia
# Static filter
open_tasks = list_records(client, "md_abc123";
    where = dbf"Status,eq,Open")

# Runtime value
cutoff = Dates.format(today(), "yyyy-mm-dd")
overdue = list_records(client, "md_abc123";
    where = dbf"Status,eq,Open" & DBFilter("DueDate", "lt", cutoff))
```

Combine filters with `&` (AND) and `|` (OR). Operator precedence follows
normal Julia rules, so use parentheses to be explicit:

```julia
where = (dbf"Status,eq,Open" | dbf"Status,eq,InProgress") &
        DBFilter("Assignee", "eq", "alice@example.com")
```

### Sorting

```julia
# Single column, ascending
list_records(client, "md_abc123"; sort = DBSort("DueDate"))

# Multiple columns — a vector is evaluated left to right
list_records(client, "md_abc123";
    sort = [DBSort("Priority"; desc=true), DBSort("DueDate")])
```

### Projection and pagination

```julia
# Only fetch the columns you need
page1 = list_records(client, "md_abc123";
    fields = ["Title", "Status", "DueDate"],
    limit  = 25,
    offset = 0,
)

page_info = page1["pageInfo"]
# => Dict with "totalRows", "page", "pageSize", "isFirstPage", "isLastPage"
```

### Fetching a single row by ID

NocoDB v3 has no `GET /records/{id}` endpoint. Use a `where` filter instead:

```julia
row_id = 42
result = list_records(client, "md_abc123";
    where = DBFilter("Id", "eq", row_id),
    limit = 1,
)
row = first(result["list"])
```

---

## 4. Writing records

### Create one row

```julia
new_row = create_record(client, "md_abc123", Dict(
    "Title"    => "Write documentation",
    "Status"   => "Open",
    "DueDate"  => "2026-03-01",
))
println("Created row ID: ", new_row["Id"])
```

### Create many rows at once

```julia
create_records(client, "md_abc123", [
    Dict("Title" => "Task A", "Status" => "Open"),
    Dict("Title" => "Task B", "Status" => "Open"),
])
```

### Update a row

Pass only the fields you want to change:

```julia
update_record(client, "md_abc123", new_row["Id"], Dict("Status" => "Done"))
```

### Delete a row

```julia
delete_record(client, "md_abc123", new_row["Id"])
```

---

## 5. Error handling

All API errors are typed exceptions, so you can match on exactly the failure
you care about:

```julia
try
    list_records(client, "md_bad_id")
catch e
    if e isa NocoNotFound
        @warn "Table not found"
    elseif e isa NocoUnauthorized
        error("Check your API token")
    elseif e isa NocoRateLimit
        # _request_with_retry already retried once; back off further if needed
        sleep(60)
    elseif e isa NocoServerError
        @error "Server error $(e.status)" body=e.body
    else
        rethrow()
    end
end
```

---

## 6. Managing schema programmatically

The meta API lets you create and modify tables, fields, and views from code —
useful for bootstrapping a new base or running migrations.

```julia
# Create a table
tbl = create_table(client, "p_mybase123", Dict("title" => "Contacts"))

# Add a field
create_field(client, tbl["id"], Dict(
    "title" => "Email",
    "uidt"  => "Email",
))

# Create a grid view
create_view(client, tbl["id"], Dict(
    "title" => "All Contacts",
    "type"  => "grid",
))
```

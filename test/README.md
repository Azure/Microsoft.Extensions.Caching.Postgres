# Microsoft.Extensions.Caching.Postgres Tests

These tests include functional tests that run against a real Postgres database. Database tests are skipped unless `PGCACHETESTS_ENABLED=1` is set before running the test process. Service-registration tests do not require a database.

## Pre-requisites

1. A functional Postgres database.

## Running the tests

Configure `ConnectionString`, `SchemaName`, and `TableName` in `config.json` for a dedicated test database. Set `CreateIfNotExists` to `true` to let the tests create the cache table. The database itself must already exist. Tests write and delete cache entries; do not point them at a production cache.

From the repository root, run the tests using an installed target runtime:

Tests target .NET 6, 8, 9, 10, and 11, and .NET Framework 4.8.1. Use the .NET 11 SDK to build; select the runtime with `--framework` (for example, `net11.0`).

The .NET 6 target uses Microsoft.NET.Test.Sdk 17.13.0 and xunit.runner.visualstudio 3.0.2 because newer releases no longer provide a compatible testhost/adapter. Other targets use the current releases. Running .NET 6 tests requires the .NET 6 runtime; the .NET 11 SDK alone is not sufficient.

```powershell
$env:PGCACHETESTS_ENABLED = "1"
try {
    dotnet test .\test\Microsoft.Extensions.Caching.Postgres.Tests.csproj --framework net10.0
}
finally {
    Remove-Item Env:\PGCACHETESTS_ENABLED
}
```

Without that opt-in, the following command runs service-registration tests and skips database tests:

```powershell
dotnet test .\test\Microsoft.Extensions.Caching.Postgres.Tests.csproj --framework net10.0
```

Expiration tests use a fake clock rather than real delays. They preserve the current inclusive boundary: an entry is available at its exact expiration timestamp, and sliding expiration can be extended by a read or refresh at that timestamp. An entry is expired only after that timestamp.

When both expirations are set, the stored deadline is the earlier of the sliding deadline and the absolute expiration, including immediately after creating or replacing an entry. Reading or refreshing an expired entry must not revive it.

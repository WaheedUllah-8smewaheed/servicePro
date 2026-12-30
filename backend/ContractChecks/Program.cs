using System.Reflection;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Routing;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;

var failures = new List<string>();
void Check(bool condition, string message)
{
    if (!condition) failures.Add(message);
}

void Compare(string label, IEnumerable<string> expected, IEnumerable<string> actual)
{
    foreach (var missing in expected.Except(actual)) failures.Add($"{label} missing {missing}");
    foreach (var extra in actual.Except(expected)) failures.Add($"{label} unexpected {extra}");
}

var target = new Dictionary<string, bool>();
foreach (var controller in typeof(UserResponseDto).Assembly.GetTypes().Where(t => t.IsSubclassOf(typeof(ControllerBase))))
{
    var prefix = controller.GetCustomAttribute<RouteAttribute>()!.Template;
    foreach (var action in controller.GetMethods())
        foreach (var route in action.GetCustomAttributes<HttpMethodAttribute>())
        {
            var path = route.Template!.StartsWith('/') ? route.Template : $"/{prefix}/{route.Template}";
            path = Regex.Replace(path, @"\{\w+:long\}", "{int}");
            path = Regex.Replace(path, @"\{\w+:guid\}", "{uuid}");
            var key = route.HttpMethods.Single() + " " + path;
            var anonymous = action.IsDefined(typeof(AllowAnonymousAttribute)) || controller.IsDefined(typeof(AllowAnonymousAttribute));
            if (!target.TryAdd(key, anonymous))
                Check(target[key] == anonymous && key == "PATCH /api/v1/workers/me/profile/", "Conflicting action " + key);
        }
}

var baseline = System.Text.Json.JsonSerializer.Deserialize<Contract>(
    File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "contracts.json")),
    new System.Text.Json.JsonSerializerOptions { PropertyNameCaseInsensitive = true })!;
Compare("HTTP operations", baseline.Operations.Keys, target.Keys);
foreach (var (key, anonymous) in baseline.Operations)
    Check(target.TryGetValue(key, out var value) && anonymous == value, "Access mismatch " + key);

// Inspect relational metadata without a connection string or a running database.
using var db = new ServiceHubDbContext(new DbContextOptionsBuilder<ServiceHubDbContext>().UseNpgsql().Options);
var mapped = db.Model.GetRelationalModel().Tables.ToDictionary(t => t.Name);
Compare("Tables", baseline.Schema.Keys, mapped.Keys);
foreach (var (name, columns) in baseline.Schema)
{
    if (!mapped.TryGetValue(name, out var table)) continue;
    Compare(name, columns.Select(c => c.Key + ":" + c.Value),
        table.Columns.Select(c => c.Name + ":" + c.StoreType + (c.IsNullable ? "?" : "")));
}
Console.WriteLine($"Checked {target.Count} HTTP operations and {mapped.Count} tables.");
BehaviorChecks.Run(Check);
await BehaviorChecks.CheckDatabaseErrorsAsync(Check);
await PortalChecks.RunAsync(Check);
if (args is ["--frontend", var directory])
    FlutterChecks.Run(target.Keys.ToHashSet(), Check, Path.GetFullPath(directory));
else if (args is ["--schema", var path])
{
    if (failures.Count != 0) throw new InvalidOperationException("Contract checks failed.");
    using var file = new StreamWriter(File.Open(path, FileMode.CreateNew, FileAccess.Write));
    file.WriteLine("-- PostgreSQL reference generated offline from the .NET application model.");
    file.WriteLine("-- For an empty database only. Restore existing deployments from pg_dump instead.");
    file.WriteLine("BEGIN;");
    file.WriteLine(db.Database.GenerateCreateScript());
    file.WriteLine("COMMIT;");
}
else if (args.Length > 0)
    throw new ArgumentException("Use --frontend <lib>, --schema <new file> or omit arguments.");
foreach (var failure in failures) Console.Error.WriteLine(failure);
Console.WriteLine($"Failures: {failures.Count}");
return failures.Count == 0 ? 0 : 1;

internal record Contract(Dictionary<string, bool> Operations, Dictionary<string, Dictionary<string, string>> Schema);


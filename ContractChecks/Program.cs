using System.Reflection;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Routing;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.DTOs;

var root = new DirectoryInfo(AppContext.BaseDirectory);
while (root != null && !Directory.Exists(Path.Combine(root.FullName, "servicehub/backend/apps")))
    root = root.Parent;
if (root == null) throw new DirectoryNotFoundException("Run from the migration workspace.");
Directory.SetCurrentDirectory(root.FullName);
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

var source = new Dictionary<string, bool>();
var apps = Directory.GetDirectories("servicehub/backend/apps");
foreach (var app in apps.Where(a => File.Exists(Path.Combine(a, "urls.py"))))
{
    var routes = File.ReadAllText(Path.Combine(app, "urls.py"));
    if (Path.GetFileName(app) == "accounts")
        routes += Regex.Match(File.ReadAllText("servicehub/backend/config/urls.py"),
            @"(?s)api_v1_patterns = \[.*?\]").Value;
    var views = File.ReadAllText(Path.Combine(app, "views.py"));
    foreach (Match match in Regex.Matches(routes, @"path\(\s*'([^']+)',\s*(\w+)\.as_view\("))
    {
        var path = Regex.Replace(match.Groups[1].Value, @"<(int|uuid):\w+>", "{$1}");
        var view = match.Groups[2].Value;
        if (view == "TokenRefreshView")
        {
            source.Add("POST /api/v1/" + path, true);
            continue;
        }
        var body = Regex.Match(views, @$"(?ms)^class {view}\(.*?(?=^class |\z)").Value;
        var verbs = Regex.Matches(body, @"(?m)^    def (get|post|patch|put|delete)\(")
            .Select(m => m.Groups[1].Value.ToUpperInvariant()).ToList();
        if (body.Contains("generics.ListAPIView")) verbs.Add("GET");
        Check(verbs.Count != 0, "Unresolved Django view " + view);
        foreach (var verb in verbs)
            source.Add($"{verb} /api/v1/{path}", body.Contains("permissions.AllowAny"));
    }
}
var admin = target.Keys.Where(k => k.Contains("/api/v1/admin/")).ToArray();
Check(admin.Length == 9 && admin.All(k => !target[k]), "Staff action declarations");
Compare("API", source.Keys, target.Keys.Except(admin));
foreach (var (key, anonymous) in source)
    Check(target.TryGetValue(key, out var value) && value == anonymous, "Access mismatch " + key);
Check(source.Count == 38, $"Review Django inventory size {source.Count}");
Console.WriteLine($"Compared {source.Count} Django operations, {admin.Length} separate staff actions.");

// Use relational metadata only. No connection string, database queries or host startup.
using var db = new ServiceHubDbContext(new DbContextOptionsBuilder<ServiceHubDbContext>().UseNpgsql().Options);
var mapped = db.Model.GetRelationalModel().Tables.ToDictionary(t => t.Name);
var tables = new Dictionary<string, List<string>>();
var constraints = 0;
foreach (var app in apps.Where(a => File.Exists(Path.Combine(a, "models.py"))))
{
    var models = File.ReadAllText(Path.Combine(app, "models.py"));
    foreach (Match model in Regex.Matches(models, @"(?ms)^class (\w+)\((models\.Model|AbstractBaseUser)[^)]*\):.*?(?=^class |\z)"))
    {
        var name = model.Groups[1].Value.ToLowerInvariant();
        var table = Path.GetFileName(app) + "_" + name;
        var fields = tables[table] = ["id"];
        if (name == "user") fields.AddRange(["password", "last_login", "is_superuser"]);
        foreach (Match field in Regex.Matches(model.Value, @"(?ms)^    (\w+) = models\.(\w+)\((.*?)(?=^    \S|\z)"))
        {
            var column = field.Groups[1].Value;
            var type = field.Groups[2].Value;
            if (type == "ManyToManyField")
            {
                var related = Regex.Match(model.Value[field.Index..], @"ManyToManyField\((\w+)").Groups[1].Value;
                tables[table + "_" + column] = ["id", name + "_id", related.ToLowerInvariant() + "_id"];
                continue;
            }
            if (type is "ForeignKey" or "OneToOneField") column += "_id";
            if (column != "id") fields.Add(column);
            var actual = mapped.GetValueOrDefault(table)?.FindColumn(column);
            if (actual == null) continue;
            var argsText = field.Groups[3].Value;
            string Number(string key, string fallback = "") =>
                Regex.Match(argsText, key + @"\s*=\s*(\d+)") is { Success: true } number
                    ? number.Groups[1].Value : fallback;
            var expected = type switch
            {
                "BooleanField" => "boolean",
                "DateTimeField" => "timestamp with time zone",
                "UUIDField" => "uuid",
                "TextField" => "text",
                "PositiveIntegerField" => "integer",
                "PositiveSmallIntegerField" => "smallint",
                "DecimalField" => $"numeric({Number("max_digits")},{Number("decimal_places")})",
                "ForeignKey" or "OneToOneField" => column == "payment_id" ? "uuid" : "bigint",
                "SlugField" or "EmailField" or "ImageField" or "CharField" =>
                    $"character varying({Number("max_length", type == "ImageField" ? "100" : "50")})",
                _ => throw new NotSupportedException(type),
            };
            Check(actual.StoreType == expected, $"{table}.{column} expected {expected}, mapped {actual.StoreType}");
            Check(actual.IsNullable == Regex.IsMatch(argsText, @"\bnull\s*=\s*True"), $"{table}.{column} nullability");
            constraints++;
        }
    }
}
Check(tables.Count == 17, "Review table inventory");
Compare("Tables", tables.Keys, mapped.Keys);
foreach (var (name, fields) in tables) Compare(name, fields, mapped.GetValueOrDefault(name)?.Columns.Select(c => c.Name) ?? []);
Console.WriteLine($"Compared {tables.Count} tables, {tables.Values.Sum(v => v.Count)} columns and {constraints} explicit field types and nullability.");

BehaviorChecks.Run(Check);
var clientGaps = new List<string>();
FlutterChecks.Run(target.Keys.ToHashSet(), Check, clientGaps);
if (args is ["--matrix"])
{
    List<string> report =
    [
        "# Backend contract inventory",
        "",
        "Generated by ContractChecks from Django declarations and compiled .NET metadata. These are declaration checks only.",
        "",
        "| Operation | Django access | .NET access |",
        "| --- | --- | --- |",
    ];
    static string Access(Dictionary<string, bool> entries, string key) =>
        entries.TryGetValue(key, out var anonymous) ? anonymous ? "Public" : "Authenticated" : "No API route";
    foreach (var key in source.Keys.Union(target.Keys).Order(StringComparer.Ordinal))
        report.Add($"| `{key}` | {Access(source, key)} | {Access(target, key)} |");
    report.AddRange(["", "The nine admin operations replace staff actions in the Django admin UI. The access column only checks anonymous access declarations.", "",
        "| Application table | Django columns | EF columns |", "| --- | ---: | ---: |"]);
    foreach (var name in tables.Keys.Union(mapped.Keys).Order(StringComparer.Ordinal))
        report.Add($"| `{name}` | {tables.GetValueOrDefault(name)?.Count} | {mapped.GetValueOrDefault(name)?.Columns.Count()} |");
    File.WriteAllLines("servicehub/docs/contract-inventory.md", report);
}
foreach (var failure in failures) Console.Error.WriteLine(failure);
foreach (var gap in clientGaps) Console.Error.WriteLine(gap);
Console.WriteLine($"{failures.Count} check failures, {clientGaps.Count} client compatibility blockers.");
return failures.Count != 0 ? 1 : clientGaps.Count != 0 ? 2 : 0;

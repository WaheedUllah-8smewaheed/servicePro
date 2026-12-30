using System.Text.Json;
using System.Text.RegularExpressions;
using ServiceHubApi.DTOs;

internal static class FlutterChecks
{
    public static void Run(HashSet<string> operations, Action<bool, string> check, string client)
    {
        var routes = operations.Select(k => k.Split(' ')[1]).ToHashSet();
        static string[] Fields(params Type[] types) => types.SelectMany(t => t.GetProperties())
            .Select(p => JsonNamingPolicy.SnakeCaseLower.ConvertName(p.Name)).ToArray();

        // Several generated files contain multiple related DTOs.
        Dictionary<string, string[]> models = new()
        {
            ["user"] = Fields(typeof(UserResponseDto)),
            ["area"] = Fields(typeof(AreaResponseDto)),
            ["category"] = Fields(typeof(CategoryResponseDto)),
            ["worker_profile"] = Fields(typeof(WorkerOwnerResponseDto)),
            ["worker_public_profile"] = Fields(typeof(WorkerPublicResponseDto)),
            ["job"] = Fields(typeof(JobResponseDto), typeof(JobReviewResponseDto)),
            ["job_image"] = Fields(typeof(JobImageResponseDto)),
            ["accepted_worker"] = Fields(typeof(AcceptedWorkerResponseDto)),
            ["paginated_jobs"] = Fields(typeof(JobPageResponseDto)),
            ["review"] = Fields(typeof(ReviewResponseDto)),
            ["wallet"] = Fields(typeof(WalletResponseDto), typeof(WalletTransactionResponseDto)),
            ["offer"] = [.. Fields(typeof(OfferResponseDto), typeof(OfferMineResponseDto)), "count", "next", "previous", "results"],
            ["auth_response"] = ["user", "is_new_user", "access", "refresh"],
        };
        var catalog = File.ReadAllText($"{client}/core/network/api_endpoints.dart");
        check(catalog.Contains("apiVersion = '/api/v1'"), client + " API prefix");
        var paths = Regex.Matches(catalog, @"String (\w+)(?:\([^)]*\))?\s*=>?\s*'\$apiVersion(/[^']+)'");
        var endpoints = new Dictionary<string, string>();
        check(paths.Count == 31, client + " endpoint inventory " + paths.Count);
        foreach (Match match in paths)
        {
            var path = match.Groups[2].Value;
            var normalized = Regex.Replace(path, @"\$\w+", path.StartsWith("/payments/") ? "{uuid}" : "{int}");
            check(routes.Contains("/api/v1" + normalized), client + " missing " + normalized);
            endpoints.Add(match.Groups[1].Value, "/api/v1" + normalized);
        }

        var calls = Directory.GetFiles(client, "*.dart", SearchOption.AllDirectories)
            .Where(f => f.EndsWith("_remote_datasource.dart") || f.EndsWith("auth_interceptor.dart"))
            .SelectMany(f => Regex.Matches(File.ReadAllText(f),
                @"\.(get|post|patch|put|delete)(?:<[^;()]+>)?\(\s*ApiEndpoints\.(\w+)")).ToList();
        foreach (var call in calls)
        {
            var key = call.Groups[1].Value.ToUpperInvariant() + " " + endpoints[call.Groups[2].Value];
            check(operations.Contains(key), client + " missing " + key);
        }
        check(calls.Count >= 25, client + " inspect request coverage");
        Console.WriteLine($"{client}: checked {calls.Count} direct HTTP calls.");

        var form = File.ReadAllText($"{client}/features/worker_profile/data/datasources/worker_profile_remote_datasource.dart");
        check(form.Contains("'business_photo'"), "Missing business photo multipart field");
        var checkedKeys = 0;
        void CheckFields(string file, string[] allowed)
        {
            var keys = Regex.Matches(File.ReadAllText(file), @"json\['(\w+)'\]")
                .Select(m => m.Groups[1].Value).Distinct().ToArray();
            check(keys.Length > 0, file + " no JSON keys");
            foreach (var key in keys) check(allowed.Contains(key), $"{file} unmatched key {key}");
            checkedKeys += keys.Length;
        }

        var files = Directory.GetFiles(client, "*_dto.g.dart", SearchOption.AllDirectories);
        check(files.Length == models.Count, client + " DTO inventory");
        foreach (var file in files)
            CheckFields(file, models[Path.GetFileName(file).Replace("_dto.g.dart", "")]);
        var payments = $"{client}/features/payments/data/datasources/payments_remote_datasource.dart";

        CheckFields(payments, Fields(typeof(PaymentResponseDto), typeof(PaymentMethodResponseDto), typeof(PlatformAccountResponseDto)));
        CheckFields($"{client}/features/wallet/data/datasources/wallet_remote_datasource.dart",
            Fields(typeof(WalletTopUpRequestResponseDto), typeof(PlatformAccountResponseDto)));
        Console.WriteLine($"{client}: {paths.Count} paths and {checkedKeys} JSON key references.");
    }
}

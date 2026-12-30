using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace ServiceHubApi.Data;

internal static class SignupStorageCheck
{
    public static async Task<int> RunAsync(string connectionString)
    {
        var options = new DbContextOptionsBuilder<ServiceHubDbContext>().UseNpgsql(connectionString).Options;
        await using var db = new ServiceHubDbContext(options);
        try
        {
            await using var transaction = await db.Database.BeginTransactionAsync();
            await db.Database.ExecuteSqlRawAsync("SET TRANSACTION READ ONLY");
            // PostgreSQL resolves every mapped column without returning any customer data.
            await db.AccountsUser.AsNoTracking().Take(0).ToListAsync();
            await db.WorkersWorkerprofile.AsNoTracking().Take(0).ToListAsync();
            await db.WalletWallet.AsNoTracking().Take(0).ToListAsync();
            var canInsert = await db.Database.SqlQueryRaw<bool>("""
                SELECT has_table_privilege('accounts_user', 'INSERT')
                   AND has_table_privilege('workers_workerprofile', 'INSERT')
                   AND has_table_privilege('wallet_wallet', 'INSERT') AS "Value"
                """).SingleAsync();
            await transaction.RollbackAsync();
            Console.WriteLine("Connected. Account, worker profile and wallet columns resolved.");
            Console.WriteLine(canInsert ? "Table INSERT grants present." : "Missing a required table INSERT grant.");
            return canInsert ? 0 : 1;
        }
        catch (Exception error) when (error is NpgsqlException || error.GetBaseException() is TimeoutException
            || error.InnerException is NpgsqlException)
        {
            var cause = error as NpgsqlException ?? error.InnerException as NpgsqlException;
            Console.Error.WriteLine($"Signup database check failed: {cause?.SqlState ?? error.GetBaseException().GetType().Name}");
            return 1;
        }
    }
}

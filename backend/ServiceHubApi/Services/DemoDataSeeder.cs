using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using ServiceHubApi.Data;
using ServiceHubApi.Models.Entities;

namespace ServiceHubApi.Services;

internal sealed class DemoDataSeeder(
    ServiceHubDbContext db,
    WalletService wallets,
    IPasswordHasher<AccountsUser> hasher,
    IConfiguration configuration)
{
    public async Task RunAsync()
    {
        await using var transaction = await db.Database.BeginTransactionAsync();
        // Serialize concurrent seed commands, including inserts for missing rows.
        await db.Database.ExecuteSqlRawAsync("SELECT pg_advisory_xact_lock(73142001)");

        var categories = new Dictionary<string, WorkersCategory>();
        foreach (var (slug, name, urdu) in new[]
        {
            ("plumber", "Plumber", "پلمبر"),
            ("electrician", "Electrician", "الیکٹریشن"),
            ("ac-technician", "AC Technician", "اے سی ٹیکنیشن"),
            ("cleaner", "Cleaner", "صفائی والا"),
            ("carpenter", "Carpenter", "کارپینٹر"),
            ("painter", "Painter", "پینٹر"),
        })
        {
            categories[slug] = await db.WorkersCategory.SingleOrDefaultAsync(c => c.Slug == slug)
                ?? db.WorkersCategory.Add(new WorkersCategory
                {
                    Slug = slug,
                    Name = name,
                    NameUr = urdu,
                    IsActive = true,
                }).Entity;
        }

        var areas = new Dictionary<string, WorkersArea>();
        async Task AddAreasAsync(string city, string[] names)
        {
            foreach (var name in names)
            {
                areas[name] = await db.WorkersArea.SingleOrDefaultAsync(a => a.City == city && a.Name == name)
                    ?? db.WorkersArea.Add(new WorkersArea { City = city, Name = name, IsActive = true }).Entity;
            }
        }

        await AddAreasAsync("Islamabad", ["F-6", "F-7", "F-8", "F-10", "F-11", "G-9", "G-10",
            "G-11", "I-8", "DHA Phase 2", "Bahria Town"]);
        await AddAreasAsync("Rawalpindi", ["Saddar", "Commercial Market", "Satellite Town", "Westridge"]);
        await db.SaveChangesAsync();

        await GetUserAsync("03000000000", "System Superadmin", "admin");
        await GetUserAsync("03001111111", "Ali Ahmed", "customer");
        await GetUserAsync("03002222222", "Fatima Khan", "customer");

        await SeedWorkerAsync("03003333333", "Tariq Mehmood", 8,
            "Certified master plumber with 8+ years of residential & commercial plumbing experience.",
            categories["plumber"], [areas["F-7"], areas["F-10"], areas["G-11"], areas["Saddar"]]);
        await SeedWorkerAsync("03004444444", "Kamran Electrician", 6,
            "Experienced electrician handling UPS, wiring, breaker repairs, and solar connections.",
            categories["electrician"], [areas["F-8"], areas["F-11"], areas["G-10"], areas["Commercial Market"]]);
        await SeedWorkerAsync("03005555555", "Zahid AC Expert", 7,
            "Specialist in AC servicing, gas refilling, inverter AC installation, and deep coil cleaning.",
            categories["ac-technician"], [areas["F-6"], areas["I-8"], areas["Bahria Town"], areas["Westridge"]]);

        await AddAccountAsync("bank_transfer", "PK00DUMM0000000000000000", "Kasib Demo Escrow Pvt Ltd",
            "Demo National Bank (Test Only)",
            "DEMO ONLY: Copy this dummy IBAN, include your Kasib reference code " +
            "(e.g. SP-XXXXXX) in remarks, and upload a screenshot + TXN ID. " +
            "Tip: TXN ending with 000 simulates rejection.");
        await AddAccountAsync("raast", "03000000000", "Kasib Demo Raast", "Raast Instant (Test Only)",
            "DEMO ONLY: Send to dummy Raast ID 03000000000 with your reference code, " +
            "then upload proof + TXN ID. Tip: TXN ending with 000 simulates rejection.");
        await db.SaveChangesAsync();
        await transaction.CommitAsync();
    }

    private async Task<AccountsUser> GetUserAsync(string phone, string name, string role)
    {
        var existing = await db.AccountsUser.SingleOrDefaultAsync(u => u.Phone == phone);
        if (existing != null)
        {
            return existing;
        }

        var user = new AccountsUser
        {
            Phone = phone,
            Name = name,
            Role = role,
            Password = string.Empty,
            IsActive = true,
            CreatedAt = DateTime.UtcNow,
        };
        if (role == "admin")
        {
            var password = configuration["Seed:AdminPassword"];
            if (string.IsNullOrWhiteSpace(password))
            {
                throw new InvalidOperationException("Set Seed__AdminPassword to create the demo administrator.");
            }

            user.IsStaff = user.IsSuperuser = true;
            user.Password = hasher.HashPassword(user, password);
        }

        db.AccountsUser.Add(user);
        await db.SaveChangesAsync();
        return user;
    }

    private async Task SeedWorkerAsync(string phone, string name, int years, string bio,
        WorkersCategory category, WorkersArea[] areas)
    {
        var user = await GetUserAsync(phone, name, "worker");
        var profile = await db.WorkersWorkerprofile.SingleOrDefaultAsync(p => p.UserId == user.Id)
            ?? db.WorkersWorkerprofile.Add(new WorkersWorkerprofile
            {
                UserId = user.Id,
                Bio = bio,
                ExperienceYears = years,
                IsAvailable = true,
                CnicNumber = "37405-1234567-1",
                RejectionReason = string.Empty,
            }).Entity;
        profile.VerificationStatus = profile.Tier = "verified";
        await db.SaveChangesAsync();

        if (!await db.WorkersWorkerprofileCategories.AnyAsync(
            c => c.WorkerprofileId == profile.Id && c.CategoryId == category.Id))
        {
            db.WorkersWorkerprofileCategories.Add(new WorkersWorkerprofileCategories
            {
                WorkerprofileId = profile.Id,
                CategoryId = category.Id,
            });
        }

        var linked = await db.WorkersWorkerprofileAreas.Where(a => a.WorkerprofileId == profile.Id)
            .Select(a => a.AreaId).ToListAsync();
        foreach (var area in areas.Where(a => !linked.Contains(a.Id)))
        {
            db.WorkersWorkerprofileAreas.Add(new WorkersWorkerprofileAreas
            {
                WorkerprofileId = profile.Id,
                AreaId = area.Id,
            });
        }

        await db.SaveChangesAsync();
        var wallet = await wallets.GetOrCreateWalletForUpdateAsync(user.Id, CancellationToken.None);
        if (wallet.Balance < 500m)
        {
            await wallets.AddTransactionToLockedWalletAsync(wallet, 500m - wallet.Balance, "bonus",
                "SEED-SIGNUP-BONUS", "Initial promotional test bid credits", false, CancellationToken.None);
        }
    }

    private async Task AddAccountAsync(string method, string identifier, string title, string bank, string instructions)
    {
        if (await db.PaymentsPlatformaccount.AnyAsync(a => a.Method == method && a.AccountIdentifier == identifier))
        {
            return;
        }

        var now = DateTime.UtcNow;
        db.PaymentsPlatformaccount.Add(new PaymentsPlatformaccount
        {
            Method = method,
            AccountIdentifier = identifier,
            AccountTitle = title,
            BankName = bank,
            Instructions = instructions,
            IsActive = true,
            CreatedAt = now,
            UpdatedAt = now,
        });
    }
}

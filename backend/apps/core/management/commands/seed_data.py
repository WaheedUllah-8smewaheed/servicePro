from decimal import Decimal
from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils.text import slugify

from apps.accounts.models import User, RoleChoices
from apps.workers.models import Category, Area, WorkerProfile, VerificationStatus, WorkerTier
from apps.wallet.models import Wallet, TransactionType
from apps.wallet.services import create_wallet_transaction
from apps.payments.services import ensure_default_platform_accounts

class Command(BaseCommand):
    help = "Seeds initial categories, operational areas, superuser, test customers, and test workers."

    def handle(self, *args, **options):
        self.stdout.write(self.style.NOTICE("Starting database seeding for Service Pro..."))

        with transaction.atomic():
            # 1. Categories
            categories_data = [
                {"name": "Plumber", "name_ur": "پلمبر", "slug": "plumber"},
                {"name": "Electrician", "name_ur": "الیکٹریشن", "slug": "electrician"},
                {"name": "AC Technician", "name_ur": "اے سی ٹیکنیشن", "slug": "ac-technician"},
                {"name": "Cleaner", "name_ur": "صفائی والا", "slug": "cleaner"},
                {"name": "Carpenter", "name_ur": "کارپینٹر", "slug": "carpenter"},
                {"name": "Painter", "name_ur": "پینٹر", "slug": "painter"},
            ]

            category_objs = {}
            for item in categories_data:
                cat, _ = Category.objects.get_or_create(
                    slug=item["slug"],
                    defaults={"name": item["name"], "name_ur": item["name_ur"], "is_active": True}
                )
                category_objs[item["slug"]] = cat
            self.stdout.write(self.style.SUCCESS(f"Seeded {len(category_objs)} categories."))

            # 2. Areas (Islamabad & Rawalpindi)
            areas_data = [
                ("Islamabad", "F-6"),
                ("Islamabad", "F-7"),
                ("Islamabad", "F-8"),
                ("Islamabad", "F-10"),
                ("Islamabad", "F-11"),
                ("Islamabad", "G-9"),
                ("Islamabad", "G-10"),
                ("Islamabad", "G-11"),
                ("Islamabad", "I-8"),
                ("Islamabad", "DHA Phase 2"),
                ("Islamabad", "Bahria Town"),
                ("Rawalpindi", "Saddar"),
                ("Rawalpindi", "Commercial Market"),
                ("Rawalpindi", "Satellite Town"),
                ("Rawalpindi", "Westridge"),
            ]

            area_objs = []
            for city, name in areas_data:
                area, _ = Area.objects.get_or_create(
                    city=city,
                    name=name,
                    defaults={"is_active": True}
                )
                area_objs.append(area)
            self.stdout.write(self.style.SUCCESS(f"Seeded {len(area_objs)} operational areas."))

            # 3. Superuser
            admin_phone = "03000000000"
            if not User.objects.filter(phone=admin_phone).exists():
                admin_user = User.objects.create_superuser(
                    phone=admin_phone,
                    password="admin123",
                    name="System Superadmin"
                )
                self.stdout.write(self.style.SUCCESS(f"Created Superuser: Phone: {admin_phone} | Password: admin123"))
            else:
                self.stdout.write(self.style.NOTICE(f"Superuser {admin_phone} already exists."))

            # 4. Test Customers
            customers_data = [
                {"phone": "03001111111", "name": "Ali Ahmed"},
                {"phone": "03002222222", "name": "Fatima Khan"},
            ]

            for c in customers_data:
                user, created = User.objects.get_or_create(
                    phone=c["phone"],
                    defaults={"name": c["name"], "role": RoleChoices.CUSTOMER}
                )
                if created:
                    self.stdout.write(self.style.SUCCESS(f"Created Customer: {user.name} ({user.phone})"))

            # 5. Test Workers (Verified, with 500 bid credits)
            workers_data = [
                {
                    "phone": "03003333333",
                    "name": "Tariq Mehmood",
                    "categories": ["plumber"],
                    "areas": ["F-7", "F-10", "G-11", "Saddar"],
                    "bio": "Certified master plumber with 8+ years of residential & commercial plumbing experience.",
                    "experience_years": 8,
                },
                {
                    "phone": "03004444444",
                    "name": "Kamran Electrician",
                    "categories": ["electrician"],
                    "areas": ["F-8", "F-11", "G-10", "Commercial Market"],
                    "bio": "Experienced electrician handling UPS, wiring, breaker repairs, and solar connections.",
                    "experience_years": 6,
                },
                {
                    "phone": "03005555555",
                    "name": "Zahid AC Expert",
                    "categories": ["ac-technician"],
                    "areas": ["F-6", "I-8", "Bahria Town", "Westridge"],
                    "bio": "Specialist in AC servicing, gas refilling, inverter AC installation, and deep coil cleaning.",
                    "experience_years": 7,
                },
            ]

            for w in workers_data:
                worker_user, created = User.objects.get_or_create(
                    phone=w["phone"],
                    defaults={"name": w["name"], "role": RoleChoices.WORKER}
                )

                profile, _ = WorkerProfile.objects.get_or_create(
                    user=worker_user,
                    defaults={
                        "bio": w["bio"],
                        "experience_years": w["experience_years"],
                        "verification_status": VerificationStatus.VERIFIED,
                        "tier": WorkerTier.VERIFIED,
                        "is_available": True,
                        "cnic_number": "37405-1234567-1",
                    }
                )
                # Ensure verified
                profile.verification_status = VerificationStatus.VERIFIED
                profile.tier = WorkerTier.VERIFIED
                profile.save()

                # Attach categories
                for cat_slug in w["categories"]:
                    if cat_slug in category_objs:
                        profile.categories.add(category_objs[cat_slug])

                # Attach areas
                for a_name in w["areas"]:
                    matching = [a for a in area_objs if a.name == a_name]
                    if matching:
                        profile.areas.add(matching[0])

                # Ensure wallet has 500 credits
                wallet, _ = Wallet.objects.get_or_create(worker=worker_user)
                if wallet.balance < Decimal('500.00'):
                    topup_amount = Decimal('500.00') - wallet.balance
                    create_wallet_transaction(
                        wallet=wallet,
                        amount=topup_amount,
                        transaction_type=TransactionType.BONUS,
                        reference="SEED-SIGNUP-BONUS",
                        note="Initial promotional test bid credits"
                    )
                wallet.refresh_from_db()

                self.stdout.write(self.style.SUCCESS(f"Created Verified Worker: {worker_user.name} ({worker_user.phone}) with {wallet.balance} credits"))

            ensure_default_platform_accounts()
            self.stdout.write(self.style.SUCCESS("Seeded dummy PlatformAccount configurations (Bank Transfer & Raast)."))

        self.stdout.write(self.style.SUCCESS("\nDatabase seeding completed successfully!"))

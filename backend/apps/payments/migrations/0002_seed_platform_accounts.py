from django.db import migrations


def seed_platform_accounts(apps, schema_editor):
    PlatformAccount = apps.get_model('payments', 'PlatformAccount')
    defaults = [
        {
            'method': 'bank_transfer',
            'account_title': 'ServiceHub Demo Escrow Pvt Ltd',
            'account_identifier': 'PK00DUMM0000000000000000',
            'bank_name': 'Demo National Bank (Test Only)',
            'instructions': (
                'DEMO ONLY: Copy this dummy IBAN, include your ServiceHub reference code '
                '(e.g. SH-XXXXXX) in remarks, and upload a screenshot + TXN ID. '
                'Tip: TXN ending with 000 simulates rejection.'
            ),
        },
        {
            'method': 'raast',
            'account_title': 'ServiceHub Demo Raast',
            'account_identifier': '03000000000',
            'bank_name': 'Raast Instant (Test Only)',
            'instructions': (
                'DEMO ONLY: Send to dummy Raast ID 03000000000 with your reference code, '
                'then upload proof + TXN ID. Tip: TXN ending with 000 simulates rejection.'
            ),
        },
    ]
    for item in defaults:
        PlatformAccount.objects.get_or_create(
            method=item['method'],
            account_identifier=item['account_identifier'],
            defaults={
                'account_title': item['account_title'],
                'bank_name': item['bank_name'],
                'instructions': item['instructions'],
                'is_active': True,
            },
        )


def unseed_platform_accounts(apps, schema_editor):
    PlatformAccount = apps.get_model('payments', 'PlatformAccount')
    PlatformAccount.objects.filter(
        account_identifier__in=['PK00DUMM0000000000000000', '03000000000']
    ).delete()


class Migration(migrations.Migration):

    dependencies = [
        ('payments', '0001_initial'),
    ]

    operations = [
        migrations.RunPython(seed_platform_accounts, unseed_platform_accounts),
    ]

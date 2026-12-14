from django.db import migrations


def rebrand_platform_accounts(apps, schema_editor):
    PlatformAccount = apps.get_model('payments', 'PlatformAccount')
    PlatformAccount.objects.filter(
        account_identifier='PK00DUMM0000000000000000',
    ).update(
        account_title='Service Pro Demo Escrow Pvt Ltd',
        instructions=(
            'DEMO ONLY: Copy this dummy IBAN, include your Service Pro reference code '
            '(e.g. SP-XXXXXX) in remarks, and upload a screenshot + TXN ID. '
            'Tip: TXN ending with 000 simulates rejection.'
        ),
    )
    PlatformAccount.objects.filter(
        account_identifier='03000000000',
    ).update(
        account_title='Service Pro Demo Raast',
    )


def restore_legacy_platform_accounts(apps, schema_editor):
    PlatformAccount = apps.get_model('payments', 'PlatformAccount')
    PlatformAccount.objects.filter(
        account_identifier='PK00DUMM0000000000000000',
    ).update(
        account_title='ServiceHub Demo Escrow Pvt Ltd',
        instructions=(
            'DEMO ONLY: Copy this dummy IBAN, include your ServiceHub reference code '
            '(e.g. SH-XXXXXX) in remarks, and upload a screenshot + TXN ID. '
            'Tip: TXN ending with 000 simulates rejection.'
        ),
    )
    PlatformAccount.objects.filter(
        account_identifier='03000000000',
    ).update(
        account_title='ServiceHub Demo Raast',
    )


class Migration(migrations.Migration):

    dependencies = [
        ('payments', '0002_seed_platform_accounts'),
    ]

    operations = [
        migrations.RunPython(
            rebrand_platform_accounts,
            restore_legacy_platform_accounts,
        ),
    ]

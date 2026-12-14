from django.db import migrations, models
import apps.core.validators


class Migration(migrations.Migration):

    dependencies = [
        ('workers', '0001_initial'),
    ]

    operations = [
        migrations.AddField(
            model_name='workerprofile',
            name='business_photo',
            field=models.ImageField(
                blank=True,
                null=True,
                upload_to='workers/business/',
                validators=[apps.core.validators.validate_image_file],
            ),
        ),
    ]

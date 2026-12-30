# PostgreSQL backup and restore

This folder contains Windows backup tools and the [offline schema reference](schema.sql). Actual PostgreSQL files remain managed by the database server. The schema reference contains 17 application tables and no records. It was generated from the EF model and has not been applied or compared against a running database. Use a full dump for moving an existing deployment. Do not apply schema.sql before restoring a dump.

## Preparation

Use PostgreSQL client tools compatible with the server. The wrapper runs the local PowerShell script with a process-only RemoteSigned execution policy. It searches PG_BIN, PATH and the standard PostgreSQL 16 installation. Use `-PgBin` to select another installation. The Tools action only reports versions.

```powershell
.\postgres.cmd -Action Tools
```

Configure PostgreSQL authentication outside this project using the current user's `%APPDATA%\postgresql\pgpass.conf` or `PGPASSFILE`. The format for each entry is `hostname:port:database:username:password`. Restrict access to the account running the backup. The script disables password prompts. For restore allow access to the maintenance database and the new database. Use a role with the necessary read or creation privileges.

## Back up

Run from this folder. Replace the example database and user with the names for your instance. The defaults are localhost and port 5432. Use `-Server` and `-Port` to override them.

```powershell
.\postgres.cmd -Action Backup -Database servicepro -User postgres
```

The default output is a new timestamped directory inside `backups`. Set `-Folder` to a private backup parent to store it elsewhere. Uploads default to `../backend/ServiceHubApi/media`. Pass `-MediaRoot` pointing to the actual server uploads directory if different. Pause writes during the backup window so file changes and database references agree. A remote database backup still reads media from the local filesystem or a mounted share.

A completed backup contains `database.dump` from pg_dump in custom format, `media.zip`, and SHA-256 checksums for both. Protect the files as sensitive data, encrypt stored copies and keep an independent copy off the application machine. Neither file is encrypted by this script. A failed command may leave a partial directory. Only use backups that pass verification.

## Verify and restore

Use the exact folder printed by Backup. Verify checks the hashes, ZIP listing and PostgreSQL archive listing for representative public tables without connecting to a server. A successful restore rehearsal is still needed to prove recoverability.

```powershell
.\postgres.cmd -Action Verify -Folder ".\backups\servicepro-YYYYMMDD-HHMMSS-fff"
.\postgres.cmd -Action Restore -Folder ".\backups\servicepro-YYYYMMDD-HHMMSS-fff" -Database servicepro_rehearsal -User postgres
```

Restore only trusted dumps. Restore creates a new database and stops if the target already exists. It runs pg_restore in one transaction, skipping source owner and grant assignments. Roles and cluster settings must be provisioned separately. A failed restore can leave an empty database. No drop, overwrite or automatic retry occurs.

Extract media.zip into a new private uploads directory and set `Media__Root` on the API. Configure the restored database through `ConnectionStrings__ServiceHub`. Check record counts, wallet balances, payment history, file access and application behavior before switching traffic. Preserve the original database and uploads for rollback.

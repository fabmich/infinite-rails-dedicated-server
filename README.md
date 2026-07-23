# Infinite Rails Server Docker

Simple Docker setup for self-hosting an Infinite Rails dedicated server.

## Start

```bash
docker compose up -d
```

## Important settings

- **Game port:** the server runs on port `64888`.
- **Worlds folder:** `./Worlds` stores persistent save data on the host.
- **config.txt:** mounted from the host and used for server settings.
- **Backups:** the optional backup container saves copies into `./World_backups`.
- **Backup schedule:** `BACKUP_CRON` controls how often backups run, default set to every 10 minutes.
- **Max backup copies:** `MAX_COPIES` sets how many backup versions are kept.
- **seed:** world seed value in `config.txt`; use `-1` for a random seed on first run.
- **autobackup:** built-in game setting in `config.txt` for automatic saves.

## Optional backups

The game does not include built-in rotation for multiple save backups, so this project includes an optional backup container.

When enabled, it periodically copies world data into `./World_backups` so you can keep multiple restore points. If you do not want backups, just comment out or remove the `infinite-rails-backup-job` service from `docker-compose.yaml`.


## Building your own image

This repository does not include the game server files. You can download them from the official game website, which links to the Google Drive archive.

Extract the server files into the project root so they are available at:

```text
./InfiniteRailsServerLinux
```

This matches the path expected by the `Dockerfile`.

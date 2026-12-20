# Infinite Rails dedicated server in Docker

Runs the official [Infinite Rails](https://infiniterails.com/#server) dedicated server in one container that:

- downloads the server from Steam by itself (free, no Steam account needed),
- keeps it up to date, also while it runs,
- backs up your worlds and deletes the oldest backups,
- saves the world before it stops.

The image contains no game files, so it does not have to be rebuilt when a new game version comes out.

## Start

You need `docker-compose.yaml` from this repository, about 3 GB of disk space and 3 GB of free memory.

```bash
docker compose up -d
```

The first start downloads about 700 MB. Watch it with:

```bash
docker compose logs -f
```

Players join on port `64888` (UDP). Open port `65002` (TCP) too if the server should show as online in the in-game server list.

## Files

| Folder | What is in it |
| --- | --- |
| `config/` | `config.txt`, `whitelist.txt`, `blacklist.txt`, `accounts.txt` |
| `worlds/` | the world, in the folder `ServerWorld_<id>` |
| `world_backups/` | the backups |
| `server-files` (Docker volume) | the game itself; if you delete it, the newest version is downloaded again |

The server creates `config/config.txt` on the first start. Edit it and run `docker compose restart`. Every setting is described in the server's own README:

```bash
docker compose exec infinite-rails-server cat /server/README.txt
```

`seed` and `terrain` only count when the world is created, so set them before the first start. For that, create `config/config.txt` yourself with only the settings you want, for example `{ "seed": 1234 }`.

The container changes three values in this file on every start: `autoUpdate` is always `false`, because the container does the updates, and `animalsEnabled` and `weatherEnabled` come from `docker-compose.yaml` (see below).

## Settings of the container

Set these under `environment` in `docker-compose.yaml`. The defaults are what you get without the line; the compose file here turns animals and weather on.

| Variable | Default | Meaning |
| --- | --- | --- |
| `PUID`, `PGID` | `1000` | owner of the files in the folders above |
| `TZ` | UTC | time zone, used in backup names and by `"dayDuration": "REALTIME"` |
| `ANIMALS_ENABLED` | empty | `true` or `false`; only counts when the world is created. Empty = use `config.txt` |
| `WEATHER_ENABLED` | empty | `true` or `false`. Empty = use `config.txt` |
| `AUTO_UPDATE` | `true` | update on start and while running; `false` = stay on the installed version |
| `UPDATE_CHECK_MINUTES` | `30` | how often to ask Steam for a new version |
| `UPDATE_WARN_MINUTES` | `5` | how long before the update restart players are warned; with nobody online it restarts at once |
| `BACKUP_INTERVAL_MINUTES` | `10` | how often to back up, `0` = never |
| `MAX_COPIES` | `12` | how many automatic backups to keep |

### World settings (physics)

The options from the single player menu, such as derailing, coupling and fuel, are stored in the world, not in `config.txt`. Each has a line in `docker-compose.yaml`:

| Variable | Values | Normal |
| --- | --- | --- |
| `WORLD_CREATIVE` | `true`, `false` | `isCreativeMode` in `config.txt` |
| `WORLD_AUTOCONNECT` | `true`, `false` | `false` |
| `WORLD_PREFILL_AIR_PIPE` | `true`, `false` | `false` |
| `WORLD_FUEL_CONSUMPTION` | `0.1` to `5` | `1` |
| `WORLD_RIGIDIZE_ON_TRACK_END` | `true`, `false` | `true` |
| `WORLD_RIGIDIZE_IN_CURVES` | `true`, `false` | `true` |
| `WORLD_DERAIL_IN_TIGHT_CURVES` | `true`, `false` | `false` |
| `WORLD_DERAIL_TOLERANCE` | `0.5` to `5` | `1` (real physics) |
| `WORLD_INFINITE_SOURCES` | `true`, `false` | `false` (`true` = coal and oil never run out) |

Empty means: keep what the world has. A value is set again on every start, so it wins over a change made in the game. Emptying it later doesn't undo it, because the world remembers the last value. Only `WORLD_CREATIVE` is different: when it is empty, `isCreativeMode` in `config.txt` decides on every start.

An admin can also change them in the game chat with `/worldset <name> <value>`; `/worldset` alone lists them.

### Staying on one version

Set `AUTO_UPDATE: "false"` and run `docker compose up -d`. The server then stays on the version it has installed. To update later, set it back to `"true"` and run the command again.

You can't pick an older version: Steam offers only the newest one, so a first install always gets that. The installed version is in the `server-files` volume, so don't delete it (`docker compose down -v` does) if you want to keep the version.

## Server commands

```bash
docker compose exec infinite-rails-server console "/say Hello everybody"
```

The answer is in the log. `console "/help"` lists all commands.

## Backups

| File in `world_backups/` | Made | Kept |
| --- | --- | --- |
| `infinite-rails-worlds_<date>.tar.gz` | every `BACKUP_INTERVAL_MINUTES`, if something changed | newest `MAX_COPIES` |
| `pre-update_<date>.tar.gz` | before a new game version starts for the first time | newest 5 |
| `manual_<date>.tar.gz` | when you run the command below | forever |

```bash
docker compose exec infinite-rails-server backup
```

Anything else in that folder is never deleted.

### Restoring a backup

Stop the server and put the current world aside:

```bash
docker compose stop
```

```bash
mv worlds worlds.old && mkdir worlds
```

Unpack the backup you want (use its real name) and start again:

```bash
tar -xzf world_backups/infinite-rails-worlds_DATE.tar.gz -C worlds
```

```bash
docker compose up -d --force-recreate
```

A backup from the old version of this project is a folder with a `ServerWorld_<id>.json` in it. Copy that file into the empty `worlds` folder instead; the server converts it.

## Upgrading from the old image

Before this version the game files were part of the image and the backups ran in a second container. With the old `docker-compose.yaml` the new image refuses to start and changes nothing.

1. Stop the old containers: `docker compose down`
2. Copy your `Worlds` folder somewhere safe.
3. Get the new `docker-compose.yaml`.
4. Move your settings: `mkdir config && mv config.txt whitelist.txt blacklist.txt config/`
5. Rename the folders, they are lowercase now: `mv Worlds worlds && mv World_backups world_backups`. Without this the server starts with a new, empty world.
6. Start it: `docker compose up -d`

The server converts the old world file to its new format on the first start. The old version of the server can't read the new format, so keep your copy until you have checked the world.

## Building and publishing the image

```bash
docker compose build --pull
```

```bash
docker login
```

```bash
docker compose push
```

Only needed when something in this repository changes, or now and then for Debian security updates.

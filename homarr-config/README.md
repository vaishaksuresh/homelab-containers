# Homarr "home" board

`home-board.json` is an export of the board shown at https://dashboard.heb.bet: its layout,
widgets, apps, and the Uptime Kuma and What's Up Docker integrations (neither needs a login).
Integration secrets are never exported.

Clock cities, time zones and the weather location are replaced with placeholders. Restoring
over an existing board keeps the values already set there; on a fresh install, set them again
in the widgets' settings.

Homarr's live data stays in `../homarr/`, which is gitignored.

Run these on the Docker host, from this folder (on the NAS, `docker` is at
`/share/CACHEDEV1_DATA/.qpkg/container-station/bin/docker`).

**Export** after changing the board in the UI:

```bash
docker exec -i homarr node -e "$(cat home_board.js)" export > home-board.json
```

**Restore** (replaces the `home` board and makes it the default for desktop and mobile):

```bash
docker exec -i homarr node -e "$(cat home_board.js)" apply < home-board.json
```

- **Back up first:** copy `../homarr/appdata/db/db.sqlite` before restoring.
- **Fresh install:** finish Homarr's setup wizard before restoring.
- **Versions:** the script writes to Homarr's database directly. It was tested on Homarr
  2.17.1; a later version may change the tables.

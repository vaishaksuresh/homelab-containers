# Home Assistant dashboard

`home-dashboard.yaml` is a copy of the **Home** dashboard. It lists cameras and devices, and
this repo is public, so the file is gitignored. Keep a copy on the NAS.

**This is only the layout.** Integrations, devices, entity names, users and history live in
`../home-assistant/config`. To recreate Home Assistant, restore that folder first (see
[BACKUP.md](../docs/BACKUP.md)); it already includes the dashboard and the default setting.

## Restore only the dashboard

The cards refer to entity IDs, so the same devices must be set up with the same IDs.

1. In **Settings > Dashboards**, add a new dashboard from scratch. Name it `Home` and set its
   URL to `home-dashboard` (the links between pages use it).
2. Open it, choose **Edit**, then **Raw configuration editor** from the menu, and replace
   everything with the contents of `home-dashboard.yaml`.
3. In your user profile, set **Home** as the default dashboard.

## Update the copy

Copy the contents of the raw configuration editor into `home-dashboard.yaml`.

# Home Assistant backups

Home Assistant backs itself up daily and keeps the last 7 in `home-assistant/config/backups`
on the QNAP. The backups hold passwords and tokens and are not encrypted, so keep them out of git.

The `ha-backup-copy` container runs [copy-backups.sh](copy-backups.sh), which checks every hour
and copies new backups to the `habackups` share on the UniFi NAS. It compares each copy with the
original. Copies of automatic backups are deleted after 30 days (`KEEP_DAYS` in the script), but
only while new backups are still arriving. Copies of backups you made by hand are kept.

## Set up the copy

1. On the UniFi NAS, create a shared drive called `habackups`. Under **Settings > Services > NFS**,
   allow `10.0.20.196` to read and write only that drive.
2. Put its NFS path in `.env` as `HA_BACKUP_NFS_PATH`.
3. Run `docker compose up -d --no-deps ha-backup-copy`.

## Check it

`docker ps` shows the container as `unhealthy` after 3 hours without a successful check: a copy
failed, the UniFi NAS is unreachable, or Home Assistant has made no backup for 2 days. See why
with `docker logs ha-backup-copy`. If the UniFi NAS was off when the QNAP started, the container
may not have started; run step 3 again.

## Restore

On a new Home Assistant install, choose to restore from a backup on the welcome screen and upload
the newest `.tar` file.

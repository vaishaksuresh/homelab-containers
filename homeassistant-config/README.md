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

# Anakin

## Secrets

Secrets are encrypted with [agenix](https://github.com/ryantm/agenix) in `secrets/` and decrypted to `/run/agenix/` on activation, using anakin's post-quantum age key in `/etc/age/key.txt`. `secrets/agenix-rules.nix` lists who can decrypt each file (cassian's key in `~/.config/age/key.txt` and anakin's key). Both private keys are backed up in Bitwarden.

```bash
cd anakin/secrets
agenix -i ~/.config/age/key.txt -e gatus.env.age # edit (or create: also add it to agenix-rules.nix)
agenix -i ~/.config/age/key.txt -r              # re-encrypt all after changing keys in agenix-rules.nix
```

Services do not restart on a secret change; restart them manually after deploying.

After reinstalling anakin, restore `/etc/age/key.txt` from Bitwarden (owner root, mode 600) before deploying. Or generate a new key with `age-keygen -o /etc/age/key.txt`, update `anakin` in `secrets/agenix-rules.nix` and run `agenix -i ~/.config/age/key.txt -r` from cassian.

Do not use SSH keys in `agenix-rules.nix`: they are [not post-quantum](https://age-encryption.org/pq-warning), and age refuses to mix them with post-quantum keys. `agenix -c` only supports SSH keys, so it does not work here.

## Setup

### Syncthing

GUI password and node identity (`cert.pem`, `key.pem`) are in `secrets/syncthing-*.age`. To generate a new node identity:

```bash
syncthing generate --home /tmp/syncthing
# then encrypt /tmp/syncthing/{cert,key}.pem into secrets/syncthing-{cert,key}.pem.age
```

### Caddy

`secrets/caddy.env.age`:

```bash
CLOUDFLARE_API_TOKEN=""
```

### Gatus

`secrets/gatus.env.age`, with a Gmail app password from https://myaccount.google.com/apppasswords (requires 2-step verification):

```bash
GMAIL_APP_PASSWORD=""
PRIVATE_SITE_1="" # host of a site to monitor that should not be public
```

### OpenCloud

`secrets/opencloud.env.age` (only used on first start; after that, change the password in OpenCloud itself):

```bash
ADMIN_PASSWORD='' # password of the admin user
```

### Paperless

Create the admin user once: `sudo paperless-manage createsuperuser`. Documents dropped in `/var/lib/paperless/consume` are imported.

### Koito and multi-scrobbler

multi-scrobbler sends Spotify plays to Koito. `secrets/koito.env.age` (only used on first start):

```bash
KOITO_DEFAULT_USERNAME="vigovlugt"
KOITO_DEFAULT_PASSWORD=""
```

`secrets/multi-scrobbler.env.age`, using the "multi-scrobbler" app from https://developer.spotify.com/dashboard with redirect URI `https://multi-scrobbler.vigovlugt.com/callback`:

```bash
SPOTIFY_CLIENT_ID=""
SPOTIFY_CLIENT_SECRET=""
KOITO_TOKEN="" # Koito > Settings > API Keys
ADMIN_SETUP_PW="" # password of the admin user
```

Then log in to multi-scrobbler and click (Re)authenticate on the Spotify card.

To import Spotify history, put `Streaming_History_Audio_*.json` in `/var/lib/private/koito/import` and restart koito.

### Dawarich

A fresh install creates the admin `demo@dawarich.app` with password `safepassword`: change both immediately. The current login is in `secrets/dawarich-login.env.age`, which is only a note and not used by the config.

To get place names, set `PHOTON_API_HOST` in `services.dawarich.environment`. This sends every location to that server.

### Radicale

CalDAV and CardDAV server at `https://radicale.vigovlugt.com`. Create calendars and address books in its web interface, then add that URL with the same login in the client (DAVx5, Thunderbird).

Users are in `secrets/radicale-users.age`, one `user:password` per line. Look up the password with `agenix -i ~/.config/age/key.txt -d radicale-users.age`.

### vdirsyncer

Syncs the Radicale calendar `calendar` with the shared Google calendar "Vigo en Emy" every 10 minutes, in both directions. When both sides changed the same event, Google's version is kept. Everything in the Radicale calendar is visible in the Google one.

The Google login is in `secrets/vdirsyncer-google-oauth.json.age` (`client_id`, `client_secret` and `refresh_token`). It uses the same OAuth client as Gmail (see [MCP servers](#mcp-servers)), but its own refresh token with the scope `calendar`. The project needs the CalDAV API enabled. Revoking `personal-mode-app` in the Google account breaks both.

To get a new refresh token, run `vdirsyncer discover` on a desktop with a config that has a `google_calendar` storage, and take it from the token file.

```bash
sudo systemctl start vdirsyncer@calendar # sync now
journalctl -u vdirsyncer@calendar
```

### Memos

Private timeline for quick notes at `https://memos.vigovlugt.com`. The first account created becomes the admin: create it right after deploying, then disable user registration in the settings.

### MCP servers

`modules/home/mcp.nix` configures MCP servers for Claude Code and opencode. Each host has its own Memos access token, named `<host>-mcp` in Memos, in `anakin/secrets/memos-token.age` and `cassian/secrets/memos-token.age` (only the token, no variable name).

Dawarich has one API key per account, so `dawarich-api-key.age` is the same on both hosts. After generating a new key in Dawarich (Account > API access), update both files.

Home Assistant needs the Model Context Protocol integration, added in its web interface. Each host has its own long-lived access token, named `<host>-mcp` in Home Assistant, in `home-assistant-token.age`.

`modules/home/karakeep.nix` adds the Karakeep server, which runs on the client. Update it together with Karakeep. Each host has its own API key, named `<host>-mcp` in Karakeep, in `karakeep-api-key.age`.

`modules/home/paperless.nix` adds a community Paperless server, which runs on the client. Update it together with Paperless, and read its changes first. Paperless has one API token per account (user menu > My Profile), so `paperless-token.age` is the same on both hosts.

`modules/home/radicale.nix` adds a community CalDAV and CardDAV server, which also runs on the client. It logs in with the normal Radicale password, so when that changes in `radicale-users.age`, change `radicale-password.age` on both hosts too.

`modules/home/miniflux.nix` adds a community Miniflux server, which also runs on the client. Each host has its own key, named `<host>-mcp` under the `vigovlugt` account (not `admin`, which has no feeds), in `miniflux-api-key.age`.

`modules/home/immich.nix` adds a community Immich server, which also runs on the client. Each host has its own key with all permissions, named `<host>-mcp` in Immich, in `immich-api-key.age`.

`modules/home/opencloud.nix` adds OpenCloud's own server, which also runs on the client. Each host has its own app token for the `vigovlugt` account, in `opencloud-token.age`. They expire in December 2036 and are both labelled `Generated via CLI`. Manage them under App Tokens in OpenCloud's account settings.

`modules/home/gmail.nix` adds Google's own Gmail server, for Claude Code only. Both hosts use the same OAuth client and refresh token, in `gmail-oauth.json.age` (`client_id`, `client_secret` and `refresh_token`). The client is `gwscli` in the Google Cloud project `skilled-orbit-519121-b8`. The token has the scopes `gmail.modify` and `gmail.settings.basic`, so it can read, send and trash mail and change filters, but not delete mail permanently. Revoke it under `personal-mode-app` at https://myaccount.google.com/connections.

`modules/home/mxroute.nix` adds a community IMAP and SMTP server for `vigo@vigovlugt.com`, which runs on the client. It logs in with the mailbox password, so when that changes at MXroute, update `mxroute-password.age` on both hosts.

`modules/home/browse.nix` adds browse, which lets agents use Firefox. It is only on cassian, since it needs a desktop.

### Claude Code Remote Control

Runs Claude Code sessions in `~/claude`, controlled from https://claude.ai/code or the Claude app. After reinstalling, set it up once on anakin, then restart the service:

```bash
mkdir -p ~/claude && cd ~/claude
claude                # log in and trust the directory
claude remote-control # accept the confirmation, then stop it with Ctrl+C
sudo systemctl restart claude-remote-control
```

### Heartbeat

Pings the `anakin-heartbeat` check from `infra/` every 5 minutes, using `HEALTHCHECKSIO_PING_KEY` from the restic secret.

### Backup

`secrets/restic.env.age`:

```bash
# anakin-backup
AWS_ACCESS_KEY_ID=""
AWS_SECRET_ACCESS_KEY=""
RESTIC_PASSWORD=""
RESTIC_REPOSITORY=""
HEALTHCHECKSIO_UUID=""
```

#### Setup new repository

1. Run `sudo -s`, then `set -o allexport && source /run/agenix/restic-env && set +o allexport`
2. Run `sudo -E restic init`

```
systemctl stop opencloud
restic backup /var/lib/opencloud
systemctl start opencloud
restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
```

## Backup

### Setup

See [this](#backup)

### Backup

`sudo systemctl start restic-backup`
`journalctl -u restic-backup -f`

### Restore

1. `sudo -s`, then `set -o allexport && source /run/agenix/restic-env && set +o allexport`
2. `sudo -E restic restore latest --target /`

Restore one folder
`sudo -E restic restore latest --target / --include /var/lib/opencloud`

See snapshots
`sudo -E restic snapshots`

### Prune

`sudo -E restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune`

### TODO

Create pulumi for cloudflare healthchecksio tailscale

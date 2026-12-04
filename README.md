# Server Schedulers
Centralized repository for managing and deploying scheduled automation jobs across home lab servers. Organizes systemd service and timer configurations by job, with host-specific deployment scripts for consistent, scalable automation management.

## Structure

```text
jobs/<job-name>/<job-name>.service   # what to run
jobs/<job-name>/<job-name>.timer     # when to run it
installers/install-<host>.sh         # deploys that host's jobs as systemd units

# macOS hosts (pro01) use launchd instead of systemd:
jobs/<job-name>/<job-name>.plist     # what to run and when (LaunchAgent)
```

## Jobs

| Job | Host | Schedule | Command |
| --- | --- | --- | --- |
| `youtube-social` | air01 | Daily at 09:00 | `venv/bin/python3 main.py --group social` in `/home/kd/tools/upload-video-to-youtube` |
| `youtube-segments` | air01 | Daily at 08:30 | `venv/bin/python3 main.py --group segments` in `/home/kd/tools/upload-video-to-youtube` |
| `social-crosspost` | air01 | Daily at 10:00 | `.venv/bin/python main.py` in `/home/kd/tools/upload-videos-to-social-tool` |
| `fetch-content-from-riverside` | pro01 | Daily at 19:00 | `.venv/bin/python main.py` in `/Users/kd/tools/fetch-content-from-riverside` |

## Deploying to a host

Clone repository to target host in tools directory
```bash
git clone git@github.com:kevindowdy/server-schedulers.git
```

Run the matching installer as root on the target host after pulling this repo:

```bash
sudo installers/install-air01.sh
```

It copies that host's unit files into `/etc/systemd/system`, reloads the systemd daemon, and enables + starts each job's timer.

### pro01 (macOS)

pro01 is a Mac, so jobs run as per-user launchd agents. Run the installer as your normal user (not root, no `sudo`):

```bash
installers/install-pro01.sh
```

It copies each job's plist into `~/Library/LaunchAgents/local.server-schedulers.<job>.plist`, creates `~/Library/Logs/server-schedulers/`, and (re)loads the agent with `launchctl bootstrap`. Safe to re-run after editing a plist. Job output goes to `~/Library/Logs/server-schedulers/<job>.log`.

Test the installer (stubbed `launchctl`, temp `HOME`; run as non-root): `bash tests/install-pro01.test.sh`

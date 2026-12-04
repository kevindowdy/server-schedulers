# Changelog

## [Unreleased]

### Added

- `fetch-content-from-riverside` job: launchd agent running `.venv/bin/python main.py` daily at 07:00 on pro01.
- `installers/install-pro01.sh`: deploys pro01's jobs as per-user LaunchAgents and loads them with `launchctl`.
- `tests/install-pro01.test.sh`: installer test using a stubbed `launchctl`.

## [0.1.0] - 2026-10-23


### Added

- `youtube-social` job: systemd service and timer running `main.py --group social` daily at 09:00 on air01.
- `youtube-segments` job: systemd service and timer running `main.py --group segments` daily at 08:30 on air01.
- `social-crosspost` job: systemd service and timer running `main.py` daily at 10:00 on air01.
- `installers/install-air01.sh`: deploys air01's job units to `/etc/systemd/system` and enables their timers.

## [0.0.0] - 2026-10-22

### Added

- Initial project template: source layout, test scaffolding, CI/CD workflows, and contributor documentation.

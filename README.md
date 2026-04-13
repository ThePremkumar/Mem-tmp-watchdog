# Mem-tmp-watchdog

A lightweight Linux shell script that monitors available memory and automatically cleans up `/tmp` when memory runs low.

## How It Works

The watchdog script (`shell_script.sh`) performs the following steps every time it runs:

1. **Checks available memory** — reads free and total RAM using `free -h`.
2. **Compares against a threshold** — if free memory drops below **1 GB** of the total memory, a cleanup is triggered.
3. **Inspects `/tmp`** — checks how much disk space `/tmp` is consuming.
4. **Cleans up `/tmp`** — if `/tmp` exceeds **500 MB**, it runs `rm -rf /tmp/*` to free space.

---

## Prerequisites

- Linux system with `bash`, `free`, `awk`, `du`, `bc` installed (standard on most distros)
- `sudo` / root access (required to delete files in `/tmp` and to install the systemd service)

---

## Installation

```bash
git clone https://github.com/ThePremkumar/Mem-tmp-watchdog.git
cd Mem-tmp-watchdog
chmod +x shell_script.sh
```

---

## Running the Script Manually

```bash
sudo ./shell_script.sh
```

You will see output like:

```
Available memory: 3.2Gi
Total memory: 16Gi
Converted free: 3.2
Converted total: 16
Result: 0
Done
```

---

## Running as a Background Service (systemd)

To have the watchdog run automatically in the background on every boot, set it up as a **systemd service with a timer**.

### Step 1 — Copy the script to a system location

```bash
sudo cp shell_script.sh /usr/local/bin/mem-tmp-watchdog.sh
sudo chmod +x /usr/local/bin/mem-tmp-watchdog.sh
```

### Step 2 — Create the systemd service unit

```bash
sudo nano /etc/systemd/system/mem-tmp-watchdog.service
```

Paste the following:

```ini
[Unit]
Description=Memory and /tmp Watchdog
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/mem-tmp-watchdog.sh
StandardOutput=journal
StandardError=journal
```

### Step 3 — Create the systemd timer unit

The timer controls how often the service runs. The example below runs it **every 5 minutes**.

```bash
sudo nano /etc/systemd/system/mem-tmp-watchdog.timer
```

Paste the following:

```ini
[Unit]
Description=Run mem-tmp-watchdog every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=mem-tmp-watchdog.service

[Install]
WantedBy=timers.target
```

### Step 4 — Enable and start the timer

```bash
# Reload systemd to pick up the new units
sudo systemctl daemon-reload

# Enable the timer to start on boot
sudo systemctl enable mem-tmp-watchdog.timer

# Start the timer immediately (no reboot needed)
sudo systemctl start mem-tmp-watchdog.timer
```

### Step 5 — Verify it is running

```bash
# Check timer status
sudo systemctl status mem-tmp-watchdog.timer

# Check the last service run
sudo systemctl status mem-tmp-watchdog.service

# View logs
sudo journalctl -u mem-tmp-watchdog.service -n 50
```

---

## Running as a Cron Job (alternative)

If you prefer `cron` over systemd, add a crontab entry to run the script every 5 minutes:

```bash
sudo crontab -e
```

Add this line:

```
*/5 * * * * /usr/local/bin/mem-tmp-watchdog.sh >> /var/log/mem-tmp-watchdog.log 2>&1
```

To view the cron log:

```bash
tail -f /var/log/mem-tmp-watchdog.log
```

---

## Stopping and Disabling the Background Service

```bash
# Stop the timer
sudo systemctl stop mem-tmp-watchdog.timer

# Disable it from starting on boot
sudo systemctl disable mem-tmp-watchdog.timer
```

---

## Configuration

The thresholds are currently hardcoded in `shell_script.sh`:

| Variable | Default | Description |
|---|---|---|
| `threshold` | 1 GB | Free memory below this triggers a `/tmp` check |
| `tmp_val_mb` check | 500 MB | `/tmp` must exceed this size before cleanup runs |

To change them, open the script and edit lines 18 and 30:

```bash
# Line 18 — memory threshold (currently 1 GB in bytes)
threshold=$(( 1 * 1024 * 1024 * 1024 ))

# Line 30 — /tmp size threshold in MB
if [ "$tmp_val_mb" -gt 500 ]; then
```

---

## License

MIT

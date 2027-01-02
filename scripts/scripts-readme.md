## Notes related to the shell script


### minecraft-backup
- Uses variables from opt/docker/minecraft/backup.env 
- Make sure the user executing the script has ownership of, or permission to create, the backup directory (i.e. BACKUP_DIR)
- Run inside user's crontab: 0 0 * * * /path-to-script/backup-minecraft.sh

### Scheduled downtime
- Puts the server to sleep between 00:30 and 05:30
- Starting at 00:20, it sends warnings to minecraft server
- Makes sure backup-minecraft.sh is not running
- Stores output in /var/log/downtime.log
- run inside /etc/cron.d/nightly-off: 20 0 * * * root /usr/local/bin/downtime.sh >> /var/log/downtime.log 2>&1
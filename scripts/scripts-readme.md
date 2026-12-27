## Notes related to the shell script
- Scripts are run by cron daily
    - (0 0 * * * /path-to-script/backup-minecraft.sh)
    - (30 0 * * * /path-to-script/downtime.sh)

### minecraft-backup
- Uses variables from opt/docker/minecraft/backup.env 
- Make sure the user executing the script has ownership of, or permission to create, the backup directory (i.e. BACKUP_DIR)


### Scheduled downtime
- Puts the server to sleep between 00:30 and 05:30
- Starting at 00:20, it sends warnings to minecraft server
- Makes sure backup-minecraft.sh is not running
# wp-cli-toolkit

**`wp-health.sh`: a read-only WordPress check from the shell with [WP-CLI](https://wp-cli.org/).** Useful before an update, after a hack, or when taking over a site you don't know.

It reports:

- WordPress and PHP version, `WP_DEBUG`
- **Core file checksums** against wordpress.org (finds modified or injected core files)
- Pending core, plugin and theme updates
- Inactive plugins and themes
- **Every administrator account** (spot one you don't recognise)
- Database table check, size and autoloaded options size
- Overdue WP-Cron events
- World-writable files and **PHP files inside uploads**

Nothing is changed. Plugins and themes are skipped while it runs, so even a broken site can be checked.

## Use

```bash
# run as the site's user, never as root
sudo -u example ./wp-health.sh /var/www/example.com/public
```

## Handy one-liners

```bash
wp plugin update --all --dry-run                 # what would be updated
wp user list --role=administrator                # who can do everything
wp search-replace 'http://old' 'https://new' --dry-run --all-tables
wp transient delete --expired
wp rewrite flush
```

## Related articles

- [WP-CLI Essentials for Server Admins: Inspect, Check and Fix WordPress From the Shell](https://arootinshahbazi.com/en/wp-cli-essentials-server-admins-inspect-check-fix/)
- [Audit WordPress User Roles With WP-CLI](https://arootinshahbazi.com/en/wordpress-user-roles-audit-wp-cli/)
- [WordPress Database Repair: wp db check, mysqlcheck and WP_ALLOW_REPAIR](https://arootinshahbazi.com/en/wordpress-database-repair/)
- [WordPress ERR_TOO_MANY_REDIRECTS: Find the Loop With curl and WP-CLI](https://arootinshahbazi.com/en/wordpress-too-many-redirects/)
- [Monthly WordPress Maintenance Checklist](https://arootinshahbazi.com/en/monthly-wordpress-maintenance-checklist/)
- [WordPress wp-config.php Hardening](https://arootinshahbazi.com/en/wordpress-wp-config-hardening-salts-permissions/)

## License

MIT. Need a WordPress site checked or cleaned? [arootinshahbazi.com/en/services](https://arootinshahbazi.com/en/services/)

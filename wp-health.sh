#!/usr/bin/env bash
# Read-only WordPress health and security check with WP-CLI.
# Usage: ./wp-health.sh /var/www/example.com/public
# Run as the site's own user (not root), e.g.: sudo -u example ./wp-health.sh /var/www/example.com/public
set -u

WP_PATH="${1:-.}"
command -v wp >/dev/null || { echo "WP-CLI not found: https://wp-cli.org/"; exit 1; }
W() { wp --path="$WP_PATH" --skip-plugins --skip-themes "$@" 2>/dev/null; }
hdr() { printf '\n\e[1m%s\e[0m\n' "$*"; }

W core is-installed || { echo "No WordPress install at $WP_PATH"; exit 1; }

hdr "Site"
echo "  URL:       $(W option get siteurl)"
echo "  WordPress: $(W core version)   PHP: $(W eval 'echo PHP_VERSION;')"
echo "  Debug:     WP_DEBUG=$(W config get WP_DEBUG 2>/dev/null || echo 'not set')"

hdr "Core files (checksums against wordpress.org)"
W core verify-checksums && echo "  [OK] Core files match" || echo "  [WARN] Modified or extra core files (see above)"

hdr "Updates available"
echo "  Core:    $(W core check-update --format=count 2>/dev/null || echo 0)"
echo "  Plugins: $(W plugin list --update=available --format=count)"
echo "  Themes:  $(W theme list --update=available --format=count)"
W plugin list --update=available --fields=name,version,update_version --format=table

hdr "Inactive plugins and themes (remove what you don't use)"
W plugin list --status=inactive --fields=name,version --format=table
W theme list --status=inactive --fields=name,version --format=table

hdr "Administrators (check every one is known)"
W user list --role=administrator --fields=ID,user_login,user_email,user_registered --format=table

hdr "Database"
W db check >/dev/null && echo "  [OK] Tables check out" || echo "  [WARN] wp db check reported problems"
echo "  Size: $(W db size --human-readable --format=csv 2>/dev/null | tail -n1)"
echo "  Autoloaded options: $(W db query "SELECT ROUND(SUM(LENGTH(option_value))/1024) FROM $(W db prefix)options WHERE autoload IN ('yes','on','auto-on','auto')" --skip-column-names) KB"

hdr "Cron"
overdue=$(W cron event list --fields=hook,next_run_relative --format=csv | grep -c 'now\|ago' || true)
echo "  Overdue cron events: $overdue (many overdue events usually mean WP-Cron is not running)"

hdr "File permissions"
ww=$(find "$WP_PATH" -xdev \( -type f -o -type d \) -perm -0002 2>/dev/null | head -n 5)
[ -z "$ww" ] && echo "  [OK] No world-writable files" || { echo "  [WARN] World-writable (first 5):"; echo "$ww" | sed 's/^/    /'; }
php_up=$(find "$WP_PATH/wp-content/uploads" -name '*.php' 2>/dev/null | head -n 5)
[ -z "$php_up" ] && echo "  [OK] No PHP files in uploads" || { echo "  [WARN] PHP files in uploads (check them):"; echo "$php_up" | sed 's/^/    /'; }

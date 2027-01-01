# Package browser (packages.idekaspl.org)

A static page and one PHP file, served by the apache2 you already run. No new server process. It reads the
registry's files directly, so it needs nothing from the registry process.

| File | What |
|---|---|
| `site/packages/index.html` | the page: list, search, package view, download buttons with the countdown |
| `site/packages/style.css` | the downloads page theme plus the browser classes |
| `site/packages/api.php` | `list`, `meta`, `status`, `dl` |

## Rules

- Browsing is free and unlimited.
- A download is free. Per client: one download at a time, and 30 seconds from the start of one download to the start
  of the next. A client that asks too early gets `429` with `Retry-After`; the page shows the countdown.
- The server keeps the state, in small files. No accounts, no cookies, nothing the visitor can edit.
- A client is the address in `REMOTE_ADDR`; for IPv6 it is the /64, so one network is one client.

## Setup (Ubuntu, apache2, Cloudflare in front)

Real visitor address. Behind Cloudflare `REMOTE_ADDR` is Cloudflare's address unless apache is told otherwise, so every
visitor would share one limit. `mod_remoteip` fixes it and only believes the header from Cloudflare's own addresses:

```
sudo a2enmod remoteip
```

`/etc/apache2/conf-available/cloudflare-remoteip.conf` (the ranges are on https://www.cloudflare.com/ips-v4 and
https://www.cloudflare.com/ips-v6, one `RemoteIPTrustedProxy` line per range; refresh them now and then):

```
RemoteIPHeader CF-Connecting-IP
RemoteIPTrustedProxy 173.245.48.0/20
RemoteIPTrustedProxy 103.21.244.0/22
# ... every range from the two lists
```

```
sudo a2enconf cloudflare-remoteip
```

Files and permissions:

```
sudo install -d /var/www/packages
sudo install -m 644 index.html style.css api.php /var/www/packages/
sudo install -d -o www-data -g www-data -m 750 /var/lib/ipm-browser
sudo usermod -aG ipm www-data
```

`www-data` joins group `ipm` to read `/var/lib/ipm` (the registry root is `750 ipm:ipm`). Restart apache2 and php-fpm
(if you use it) so the group applies. The page only reads the registry; it never writes there.

The virtual host:

```
<VirtualHost *:443>
    ServerName packages.idekaspl.org
    DocumentRoot /var/www/packages
    DirectoryIndex index.html
    SSLEngine on
    SSLCertificateFile    /etc/ssl/cloudflare/origin.pem
    SSLCertificateKeyFile /etc/ssl/cloudflare/origin.key
    <Directory /var/www/packages>
        Require all granted
    </Directory>
    <Files "config.php">
        Require all denied
    </Files>
</VirtualHost>
```

```
sudo apache2ctl configtest && sudo systemctl reload apache2
```

Settings that differ from the defaults go in `/var/www/packages/config.php`:

```php
<?php return [
    'root'         => '/var/lib/ipm',
    'state'        => '/var/lib/ipm-browser',
    'cooldown'     => 30,
    'registry_url' => 'https://packages.idekaspl.org:8443',
    'registry_key' => '<the 64 hex digit registry public key>',
];
```

## Notes

- Cloudflare: `api.php` answers `Cache-Control: no-store`, so downloads and the status are never cached. Do not add a
  cache rule for `api.php`.
- The registry on 8443 still serves `/p/<name>/<version>.ipk` to everyone, because `ipm` installs through it. The
  limit applies to this page. To limit the registry too, put a limit on that port; `ipm` would then be limited as well.
- The one-download-at-a-time lock is held while the file is being written to the client. A small file can be
  written into the socket buffers in an instant, so for small packages the 30 second cooldown is what protects, and the
  lock matters for downloads that take longer than that.
- The page does not check signatures. `ipm` checks the index and every package when it installs.
- State files older than a day are deleted by chance during requests. Package details (`meta`) are cached in the same
  directory, a published version never changes.

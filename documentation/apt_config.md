# apt_config

Configures base APT update behavior, the local preseeding cache, and common `apt.conf` settings.

## Actions

| Action    | Description                                                          |
|-----------|----------------------------------------------------------------------|
| `:create` | Creates the base APT configuration and helper directories (default). |
| `:delete` | Removes the files and packages created by the resource.              |

## Properties

| Property                    | Type    | Default | Description                                                              |
|-----------------------------|---------|---------|--------------------------------------------------------------------------|
| `periodic_update_min_delay` | Integer | `86400` | Delay between periodic update runs.                                      |
| `compile_time_update`       | Boolean | `false` | Runs an immediate `apt_update` in addition to the periodic `apt_update`. |
| `force_confask`             | Boolean | `false` | Adds `--force-confask` to dpkg options.                                  |
| `force_confdef`             | Boolean | `false` | Adds `--force-confdef` to dpkg options.                                  |
| `force_confmiss`            | Boolean | `false` | Adds `--force-confmiss` to dpkg options.                                 |
| `force_confnew`             | Boolean | `false` | Adds `--force-confnew` to dpkg options.                                  |
| `force_confold`             | Boolean | `false` | Adds `--force-confold` to dpkg options.                                  |
| `install_recommends`        | Boolean | `true`  | Controls `APT::Install-Recommends`.                                      |
| `install_suggests`          | Boolean | `false` | Controls `APT::Install-Suggests`.                                        |
| `acquire_retries`           | Integer | unset   | Retries per failed download. Zero disables retries.                      |
| `acquire_timeout`           | Integer | unset   | HTTP and HTTPS connection and data timeout in seconds. Must be positive. |
| `acquire_ip_family`         | Symbol  | unset   | Limit downloads to `:ipv4` or `:ipv6`.                                   |
| `acquire_queue_mode`        | Symbol  | unset   | Open a connection per host (`:host`) or per access method (`:access`).   |
| `acquire_pdiffs`            | Boolean | unset   | Download index differences when available. Set to false for full indexes.|

The resource writes download options before updating package indexes. It removes
`/etc/apt/apt.conf.d/80chef-acquire` when all five options are omitted.

## Examples

```ruby
apt_config 'default'
```

```ruby
apt_config 'compile-time' do
  acquire_retries 3
  acquire_timeout 60
  periodic_update_min_delay 0
  compile_time_update true
  compile_time true
end
```

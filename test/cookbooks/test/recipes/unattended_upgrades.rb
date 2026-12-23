# frozen_string_literal: true

apt_config 'default'

# Simulate an image with the package and an unchanged preseed file.
package 'unattended-upgrades'
file '/var/cache/local/preseeding/unattended-upgrades.seed' do
  content "unattended-upgrades unattended-upgrades/enable_auto_updates boolean true\n"
  mode '0600'
  action :create_if_missing
end

apt_unattended_upgrades 'default' do
  enable true
  mail_report 'only-on-error'
  skip_metered_connections true
  allowed_origins []
  dpkg_options ['--force-confold']
end

# frozen_string_literal: true

apt_config 'default'

apt_deb822_source 'vendor' do
  uri 'https://packages.example.org/'
  signed_by '/etc/apt/keyrings/vendor.gpg'
  suites ['stable']
  enabled false
end

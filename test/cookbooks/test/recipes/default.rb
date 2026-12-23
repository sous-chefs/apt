# frozen_string_literal: true

apt_config 'default' do
  acquire_retries 3
  acquire_timeout 60
  acquire_queue_mode :host
  acquire_pdiffs false
end

apt_deb822_source 'vendor' do
  uri 'https://packages.example.org/'
  signed_by '/etc/apt/keyrings/vendor.gpg'
  suites ['stable']
  enabled false
end

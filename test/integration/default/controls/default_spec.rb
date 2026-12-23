# frozen_string_literal: true

control 'apt-default-01' do
  impact 1.0
  title 'APT base configuration exists'

  describe file('/var/cache/local/preseeding') do
    it { should be_directory }
  end

  describe file('/etc/apt/apt.conf.d/10dpkg-options') do
    it { should exist }
  end

  describe file('/etc/apt/apt.conf.d/10recommends') do
    it { should exist }
  end
end

describe file('/etc/apt/sources.list.d/vendor.sources') do
  its('content') { should include 'Signed-By: /etc/apt/keyrings/vendor.gpg' }
  its('content') { should include 'Enabled: no' }
end

describe command('apt-cache policy') do
  its('exit_status') { should eq 0 }
  its('stdout') { should_not include 'packages.example.org' }
end

describe command('apt-config dump') do
  its('exit_status') { should eq 0 }
  its('stdout') { should include 'Acquire::Retries "3";' }
  its('stdout') { should include 'Acquire::http::Timeout "60";' }
  its('stdout') { should include 'Acquire::https::Timeout "60";' }
  its('stdout') { should include 'Acquire::Queue-Mode "host";' }
  its('stdout') { should include 'Acquire::PDiffs "false";' }
end

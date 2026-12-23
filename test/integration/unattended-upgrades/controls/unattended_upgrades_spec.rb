# frozen_string_literal: true

control 'apt-unattended-upgrades-01' do
  impact 1.0
  title 'Unattended upgrades configuration exists'

  describe package('unattended-upgrades') do
    it { should be_installed }
  end

  describe file('/var/cache/local/preseeding/unattended-upgrades.seed') do
    it { should exist }
    its('mode') { should cmp '0600' }
  end

  describe file('/etc/apt/apt.conf.d/50unattended-upgrades') do
    it { should exist }
    its('content') { should match(/"--force-confold";/) }
  end
end

describe command("echo 'GET unattended-upgrades/enable_auto_updates' | debconf-communicate unattended-upgrades") do
  its('stdout') { should match(/^0 true$/) }
end

describe command('apt-config dump') do
  its('stdout') { should include 'Unattended-Upgrade::MailReport "only-on-error"' }
  its('stdout') { should include 'Unattended-Upgrade::Skip-Updates-On-Metered-Connections "true"' }
end

# frozen_string_literal: true

require 'spec_helper'

describe 'apt_unattended_upgrades' do
  step_into :apt_unattended_upgrades
  platform 'ubuntu', '22.04'

  before do
    stub_command("echo 'GET unattended-upgrades/enable_auto_updates' | debconf-communicate unattended-upgrades | grep -qx '0 true'").and_return(false)
  end

  recipe do
    apt_unattended_upgrades 'default' do
      enable true
      mail_report 'on-change'
      remove_unused_kernel_packages true
      remove_new_unused_dependencies false
      automatic_reboot true
      automatic_reboot_with_users false
      skip_metered_connections true
      dpkg_options ['--force-confold']
      mail 'ops@example.com'
    end
  end

  it { is_expected.to create_directory('/var/cache/local/preseeding') }
  it { is_expected.to create_template('/var/cache/local/preseeding/unattended-upgrades.seed').with(mode: '0600') }
  it { is_expected.to install_package('unattended-upgrades') }
  it { is_expected.to install_package('bsd-mailx') }
  it { is_expected.to render_file('/etc/apt/apt.conf.d/20auto-upgrades').with_content('APT::Periodic::Unattended-Upgrade "1";') }
  it { is_expected.to render_file('/etc/apt/apt.conf.d/50unattended-upgrades').with_content(/"--force-confold";/) }

  let(:config) { '/etc/apt/apt.conf.d/50unattended-upgrades' }
  it { is_expected.to run_execute('preseed unattended-upgrades') }
  it { is_expected.to create_directory('/var/cache/local/preseeding').with(recursive: true) }
  it { is_expected.to render_file(config).with_content('MailReport "on-change";') }
  it { is_expected.not_to render_file(config).with_content(/^Unattended-Upgrade::MailOnlyOnError/) }
  it { is_expected.to render_file(config).with_content('Remove-Unused-Kernel-Packages "true";') }
  it { is_expected.to render_file(config).with_content('Remove-New-Unused-Dependencies "false";') }
  it { is_expected.to render_file(config).with_content('Automatic-Reboot-WithUsers "false";') }
  it { is_expected.to render_file(config).with_content('Skip-Updates-On-Metered-Connections "true";') }

  it 'skips preseeding when debconf already agrees' do
    stub_command("echo 'GET unattended-upgrades/enable_auto_updates' | debconf-communicate unattended-upgrades | grep -qx '0 true'").and_return(true)
    is_expected.not_to run_execute('preseed unattended-upgrades')
  end
end

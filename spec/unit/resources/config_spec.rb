# frozen_string_literal: true

require 'spec_helper'

describe 'apt_config' do
  step_into :apt_config
  platform 'ubuntu', '22.04'

  before do
    allow(::File).to receive(:executable?).and_return(true)
  end

  recipe do
    apt_config 'default'
  end

  it { is_expected.to periodic_apt_update('periodic').with(frequency: 86_400) }
  it { is_expected.to create_file('/var/lib/apt/periodic/update-success-stamp') }
  it { is_expected.to create_directory('/var/cache/local') }
  it { is_expected.to create_directory('/var/cache/local/preseeding') }
  it { is_expected.to install_package(%w(apt-transport-https gnupg dirmngr)) }
  it { is_expected.to render_file('/etc/apt/apt.conf.d/10recommends').with_content('APT::Install-Recommends "1";') }
  it { is_expected.to delete_file('/etc/apt/apt.conf.d/80chef-acquire') }

  context 'with download controls' do
    recipe do
      apt_config 'downloads' do
        acquire_retries 0
        acquire_timeout 25
        acquire_ip_family :ipv4
        acquire_queue_mode :host
        acquire_pdiffs false
      end
    end

    it 'applies download controls before refreshing the package list' do
      expect(chef_run).to create_file('/etc/apt/apt.conf.d/80chef-acquire').with(content: <<~CONF)
        Acquire::Retries "0";
        Acquire::http::Timeout "25";
        Acquire::https::Timeout "25";
        Acquire::ForceIPv4 "true";
        Acquire::Queue-Mode "host";
        Acquire::PDiffs "false";
      CONF
      names = chef_run.resource_collection.all_resources.map(&:name)
      expect(names.index('/etc/apt/apt.conf.d/80chef-acquire')).to be < names.index('periodic')
    end
  end

  context 'with only IPv6 enabled' do
    recipe do
      apt_config 'downloads' do
        acquire_ip_family :ipv6
      end
    end

    it { is_expected.to create_file('/etc/apt/apt.conf.d/80chef-acquire').with(content: "Acquire::ForceIPv6 \"true\";\n") }
  end

  context 'when removing configuration' do
    recipe do
      apt_config 'downloads' do
        action :delete
      end
    end

    it { is_expected.to delete_file('/etc/apt/apt.conf.d/80chef-acquire') }
  end
end

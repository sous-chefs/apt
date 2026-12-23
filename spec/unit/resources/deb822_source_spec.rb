# frozen_string_literal: true

require 'spec_helper'

describe 'apt_deb822_source' do
  platform 'ubuntu', '22.04'
  step_into :apt_deb822_source
  let(:path) { '/etc/apt/sources.list.d/vendor.sources' }

  context 'repository using a local keyring' do
    recipe do
      apt_deb822_source 'vendor.sources' do
        uri 'https://packages.example.org/'
        signed_by '/etc/apt/keyrings/vendor.gpg'
        suites %w(stable testing)
        components %w(main contrib)
        architectures %w(amd64 arm64 amd64)
        include_source true
        enabled false
      end
    end

    it { is_expected.to render_file(path).with_content('Signed-By: /etc/apt/keyrings/vendor.gpg') }
    it { is_expected.to render_file(path).with_content('Suites: stable testing') }
    it { is_expected.to render_file(path).with_content('Components: main contrib') }
    it { is_expected.to render_file(path).with_content(/^Architectures: amd64 arm64$/) }
    it { is_expected.to render_file(path).with_content('Types: deb deb-src') }
    it { is_expected.to render_file(path).with_content('Enabled: no') }
  end

  context 'invalid field' do
    recipe do
      apt_deb822_source 'vendor' do
        uri 'https://packages.example.org/'
        signed_by '/etc/apt/keyrings/vendor.gpg'
        suites ["stable\nComponents: extra"]
      end
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /suites/) }
  end

  context 'removing a repository' do
    recipe do
      apt_deb822_source 'vendor' do
        action :delete
      end
    end

    it { is_expected.to delete_file(path) }
  end
end

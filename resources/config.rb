# frozen_string_literal: true

provides :apt_config
unified_mode true

action_class do
  include Apt::Helpers
end

property :periodic_update_min_delay, Integer, default: 86_400
property :compile_time_update, [true, false], default: false
property :force_confask, [true, false], default: false
property :force_confdef, [true, false], default: false
property :force_confmiss, [true, false], default: false
property :force_confnew, [true, false], default: false
property :force_confold, [true, false], default: false
property :install_recommends, [true, false], default: true
property :install_suggests, [true, false], default: false

property :acquire_retries, Integer, callbacks: { 'must be nonnegative' => proc { |n| n >= 0 } }
property :acquire_timeout, Integer, callbacks: { 'must be positive' => proc { |n| n > 0 } }
property :acquire_ip_family, Symbol, equal_to: [:ipv4, :ipv6]
property :acquire_queue_mode, Symbol, equal_to: [:host, :access]
property :acquire_pdiffs, [true, false]

default_action :create

action :create do
  return unless apt_installed?

  settings = {
    'Retries' => new_resource.acquire_retries,
    'http::Timeout' => new_resource.acquire_timeout,
    'https::Timeout' => new_resource.acquire_timeout,
    'ForceIPv4' => (true if new_resource.acquire_ip_family == :ipv4),
    'ForceIPv6' => (true if new_resource.acquire_ip_family == :ipv6),
    'Queue-Mode' => new_resource.acquire_queue_mode,
    'PDiffs' => new_resource.acquire_pdiffs,
  }.compact

  file '/etc/apt/apt.conf.d/80chef-acquire' do
    content settings.map { |key, value| %(Acquire::#{key} "#{value}";\n) }.join
    mode '0644'
    action settings.empty? ? :delete : :create
  end

  if new_resource.compile_time_update
    apt_update 'compile time' do
      frequency new_resource.periodic_update_min_delay
      ignore_failure true
      action :periodic
    end
  end

  apt_update 'periodic' do
    frequency new_resource.periodic_update_min_delay
  end

  file '/var/lib/apt/periodic/update-success-stamp' do
    owner 'root'
    group 'root'
    mode '0644'
  end

  %w(/var/cache/local /var/cache/local/preseeding).each do |dirname|
    directory dirname do
      owner 'root'
      group 'root'
      mode '0755'
    end
  end

  template '/etc/apt/apt.conf.d/10dpkg-options' do
    cookbook 'apt'
    source '10dpkg-options.erb'
    variables(
      force_confask: new_resource.force_confask,
      force_confdef: new_resource.force_confdef,
      force_confmiss: new_resource.force_confmiss,
      force_confnew: new_resource.force_confnew,
      force_confold: new_resource.force_confold
    )
  end

  template '/etc/apt/apt.conf.d/10recommends' do
    cookbook 'apt'
    source '10recommends.erb'
    variables(
      install_recommends: new_resource.install_recommends,
      install_suggests: new_resource.install_suggests
    )
  end

  package %w(apt-transport-https gnupg dirmngr)
end

action :delete do
  return unless apt_installed?

  file '/var/lib/apt/periodic/update-success-stamp' do
    action :delete
  end

  %w(/etc/apt/apt.conf.d/10dpkg-options /etc/apt/apt.conf.d/10recommends /etc/apt/apt.conf.d/80chef-acquire).each do |path|
    file path do
      action :delete
    end
  end

  %w(/var/cache/local/preseeding /var/cache/local).each do |dirname|
    directory dirname do
      recursive true
      action :delete
    end
  end

  package %w(apt-transport-https gnupg dirmngr) do
    action :remove
  end
end

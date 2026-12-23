# frozen_string_literal: true

provides :apt_deb822_source
unified_mode true

property :source_name, String, name_property: true, regex: /\A[A-Za-z0-9][A-Za-z0-9_.-]*\z/
property :uri, String, required: [:create], regex: %r{\Ahttps?://[^\s\x00-\x1f#]+\z}
property :signed_by, String, required: [:create], regex: %r{\A/[A-Za-z0-9_./+-]+\.(?:asc|gpg)\z}
property :suites, Array, required: [:create]
property :components, Array, default: ['main']
property :architectures, Array, default: []
property :include_source, [true, false], default: false
property :enabled, [true, false], default: true

action :create do
  validate_tokens!(:suites, new_resource.suites)
  validate_tokens!(:components, new_resource.components)
  validate_tokens!(:architectures, new_resource.architectures) unless new_resource.architectures.empty?

  template source_path do
    cookbook 'apt'
    source 'source.sources.erb'
    owner 'root'
    group 'root'
    mode '0644'
    variables(repo: new_resource)
  end
end

action :delete do
  file source_path do
    action :delete
  end
end

action_class do
  def source_path
    "/etc/apt/sources.list.d/#{new_resource.source_name.delete_suffix('.sources')}.sources"
  end

  def validate_tokens!(field, values)
    return if !values.empty? && values.all? { |value| value.is_a?(String) && value.match?(%r{\A[A-Za-z0-9][A-Za-z0-9_.+/-]*\z}) }

    raise ArgumentError, "#{field} requires one or more nonempty APT names"
  end
end

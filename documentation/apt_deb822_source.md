# apt_deb822_source

Create a [Deb822 source](https://manpages.debian.org/trixie/apt/sources.list.5.en.html)
with a repository-specific Signed-By keyring. Provision a trusted .gpg or
.asc file readable by the _apt account before enabling the repository.
This resource does not fetch keys or modify global trust.

```ruby
apt_deb822_source 'vendor' do
  uri 'https://packages.example.org/debian'
  signed_by '/etc/apt/keyrings/vendor.gpg'
  suites %w(stable testing)
  components %w(main contrib)
  architectures %w(amd64 arm64)
  include_source true
end

apt_update 'refresh' do
  action :update
end
```

The default is an enabled binary repository with the main component and
all configured architectures. Supply a URI, nonempty suites and an absolute
keyring path. Set `enabled false` to retain an inactive source. Use
`:delete` with just the repository name to remove the .sources file and
retain its keyring. No cache update runs implicitly.

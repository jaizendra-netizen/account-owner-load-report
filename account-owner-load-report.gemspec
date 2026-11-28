# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = 'account-owner-load-report'
  s.version = '1.0.0'
  s.summary = 'Show how many accounts each owner carries, tier 1 counts and who is over a limit'
  s.description = 'Ruby CLI and library: from a CSV of accounts with owner and tier (1, 2, 3), show accounts per owner, tier 1 accounts, share of all accounts and an OVER LIMIT flag, then the average, the spread and who carries the most and fewest accounts. Offline.'
  s.authors = ['OneGTMLab']
  s.homepage = 'https://www.onegtmlab.dev/glossary/account-based-marketing'
  s.license = 'MIT'
  s.required_ruby_version = '>= 2.7'
  s.files = Dir['lib/**/*.rb', 'bin/*', 'README.md', 'LICENSE']
  s.bindir = 'bin'
  s.executables = ['account-owner-load-report']
  s.add_dependency 'csv'
  s.metadata = {
    'homepage_uri' => 'https://www.onegtmlab.dev/glossary/account-based-marketing',
    'source_code_uri' => 'https://github.com/jaizendra-netizen/account-owner-load-report',
    'documentation_uri' => 'https://www.onegtmlab.dev/glossary/account-based-marketing'
  }
end

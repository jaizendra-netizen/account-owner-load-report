# frozen_string_literal: true

require 'open3'
require_relative '../lib/account_owner_load_report'

$failures = 0
$count = 0

def check(name, expected, actual)
  $count += 1
  return if expected == actual

  $failures += 1
  warn "FAIL #{name}: expected #{expected.inspect}, got #{actual.inspect}"
end

def raises(name, pattern)
  $count += 1
  yield
  $failures += 1
  warn "FAIL #{name}: no error raised"
rescue ArgumentError => e
  return if e.message.match?(pattern)

  $failures += 1
  warn "FAIL #{name}: message #{e.message.inspect} does not match #{pattern.inspect}"
end

A = AccountOwnerLoadReport
ROOT = File.expand_path('..', __dir__)
SAMPLE = File.read(File.join(ROOT, 'sample.csv'))

# Sample by hand: 11 accounts, 4 owners.
# Priya 5 (tier 1: Northwind, Globex = 2), Marcus 3 (1), Dana 2 (1), Lena 1 (1).
# Shares: 5/11 = 45.5%, 3/11 = 27.3%, 2/11 = 18.2%, 1/11 = 9.1%.
# Average 11/4 = 2.75, spread 5 - 1 = 4.
r = A.from_csv(SAMPLE)
check('total', 11, r.total)
check('owner order', %w[Priya Marcus Dana Lena], r.owners.map(&:owner))
check('accounts', [5, 3, 2, 1], r.owners.map(&:accounts))
check('tier 1', [2, 1, 1, 1], r.owners.map(&:tier1))
check('shares', [45.5, 27.3, 18.2, 9.1], r.owners.map { |o| o.share.round(1) })
check('average', 2.75, r.average)
check('spread', 4, r.spread)
check('most', ['Priya'], r.most)
check('fewest', ['Lena'], r.fewest)
check('no flag without limit', [false] * 4, r.owners.map(&:over_limit))

# Limit 4: only Priya (5) is over. Limit 5: nobody (5 is not above 5). Limit 2: Priya and Marcus.
check('limit 4', [true, false, false, false], A.from_csv(SAMPLE, limit: 4).owners.map(&:over_limit))
check('limit 5', [false] * 4, A.from_csv(SAMPLE, limit: 5).owners.map(&:over_limit))
check('limit 2', [true, true, false, false], A.from_csv(SAMPLE, limit: 2).owners.map(&:over_limit))

out = A.render(A.from_csv(SAMPLE, limit: 4), limit: 4)
check('render flag on Priya', true, out.match?(/^Priya .*OVER LIMIT$/))
check('render no flag on Marcus', false, out.match?(/^Marcus .*OVER LIMIT/))
check('render average', true, out.include?('average per owner: 2.75'))
check('render spread', true, out.include?('spread (max minus min): 4'))

# Ties are all named: A and B carry 2 each, C carries 1; spread 1.
tie = A.from_csv("account,owner,tier\na1,B,1\na2,B,2\na3,A,1\na4,A,3\na5,C,2\n")
check('tie most', %w[A B], tie.most)
check('tie fewest', ['C'], tie.fewest)
check('tie spread', 1, tie.spread)

# A repeated identical row counts once; the same account with two owners is an error.
dup = A.from_csv("account,owner,tier\nx,A,1\nx,A,1\ny,B,2\n")
check('exact duplicate collapsed', 2, dup.total)
raises('duplicate with different owners', /x appears with two owners, A and B/) { A.from_csv("account,owner,tier\nx,A,1\nx,B,1\n") }
raises('duplicate with different tiers', /two tiers/) { A.from_csv("account,owner,tier\nx,A,1\nx,A,2\n") }

# Other errors.
raises('bad tier', /line 2.*bad tier "4"/) { A.from_csv("account,owner,tier\nx,A,4\n") }
raises('empty owner', /empty owner/) { A.from_csv("account,owner,tier\nx,,1\n") }
raises('missing column', /missing column/) { A.from_csv("account,owner\nx,A\n") }
raises('no rows', /no rows/) { A.from_csv("account,owner,tier\n") }
raises('limit zero', /limit must be/) { A.from_csv(SAMPLE, limit: 0) }

# Command line.
_o, e, st = Open3.capture3(File.join(ROOT, 'bin/account-owner-load-report'), File.join(ROOT, 'sample.csv'), '--limit', 'abc')
check('cli bad limit exit', false, st.success?)
check('cli bad limit message', true, e.start_with?('error:'))
o, _e, st = Open3.capture3(File.join(ROOT, 'bin/account-owner-load-report'), File.join(ROOT, 'sample.csv'), '--limit', '4')
check('cli ok exit', true, st.success?)
check('cli output matches render', out, o)

puts "#{$count - $failures} of #{$count} checks passed"
exit($failures.zero? ? 0 : 1)

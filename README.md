# account-owner-load-report

Ruby command line tool and library. Give it a CSV of accounts with their owner and tier (1, 2 or 3) and it shows, per owner, the number of accounts, the tier 1 accounts and the share of all accounts, with an OVER LIMIT flag when you set a per-owner cap. It then prints the average accounts per owner, the spread between the busiest and lightest owner, and who carries the most and fewest accounts.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [account-based marketing](https://www.onegtmlab.dev/glossary/account-based-marketing).

## Install

```
gem install account-owner-load-report
```

## Use

CSV columns: account, owner, tier. Pass --limit N to flag any owner with more than N accounts. A row repeated exactly is counted once. The same account listed with two different owners (or two different tiers) stops the run with an error and a non-zero exit code, as does a tier other than 1, 2 or 3. When owners tie for most or fewest, all are named.

```
$ ruby bin/account-owner-load-report sample.csv --limit 4
owner        accounts  tier 1   share  flag
Priya               5       2   45.5%  OVER LIMIT
Marcus              3       1   27.3%
Dana                2       1   18.2%
Lena                1       1    9.1%

11 accounts across 4 owners
average per owner: 2.75
spread (max minus min): 4
most accounts: Priya
fewest accounts: Lena
```

## Test

```
ruby test/run.rb
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.

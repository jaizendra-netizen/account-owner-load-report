# frozen_string_literal: true

require 'csv'

# Show how many accounts each owner carries, how many are tier 1, and who is over a limit.
module AccountOwnerLoadReport
  Owner = Struct.new(:owner, :accounts, :tier1, :share, :over_limit, keyword_init: true)
  Result = Struct.new(:owners, :total, :average, :spread, :most, :fewest, keyword_init: true)

  # Returns [[account, owner, tier], ...] with exact repeats of a row collapsed to one.
  def self.parse(text)
    table = CSV.parse(text, headers: true)
    missing = %w[account owner tier] - table.headers.compact.map(&:strip)
    raise ArgumentError, "missing column(s): #{missing.join(', ')}" unless missing.empty?
    raise ArgumentError, 'no rows in the CSV' if table.empty?

    seen = {}
    table.each_with_index do |r, i|
      line = i + 2
      account = r['account'].to_s.strip
      owner = r['owner'].to_s.strip
      tier = r['tier'].to_s.strip
      raise ArgumentError, "line #{line}: empty account" if account.empty?
      raise ArgumentError, "line #{line}: empty owner for #{account}" if owner.empty?
      raise ArgumentError, "line #{line}: bad tier #{tier.inspect} for #{account}, expected 1, 2 or 3" unless %w[1 2 3].include?(tier)

      if (prev = seen[account])
        if prev[:owner] != owner
          raise ArgumentError, "line #{line}: #{account} appears with two owners, #{prev[:owner]} and #{owner}"
        elsif prev[:tier] != tier.to_i
          raise ArgumentError, "line #{line}: #{account} appears with two tiers, #{prev[:tier]} and #{tier}"
        end
      else
        seen[account] = { owner: owner, tier: tier.to_i }
      end
    end
    seen.map { |account, v| [account, v[:owner], v[:tier]] }
  end

  def self.analyze(rows, limit: nil)
    raise ArgumentError, "limit must be a whole number of 1 or more, got #{limit.inspect}" if limit && (!limit.is_a?(Integer) || limit < 1)

    total = rows.size
    owners = rows.group_by { |_, o, _| o }.map do |name, list|
      Owner.new(owner: name, accounts: list.size, tier1: list.count { |_, _, t| t == 1 },
                share: list.size.to_f / total * 100, over_limit: !limit.nil? && list.size > limit)
    end
    owners.sort_by! { |o| [-o.accounts, o.owner] }
    counts = owners.map(&:accounts)
    Result.new(owners: owners, total: total, average: total.to_f / owners.size, spread: counts.max - counts.min,
               most: owners.select { |o| o.accounts == counts.max }.map(&:owner),
               fewest: owners.select { |o| o.accounts == counts.min }.map(&:owner))
  end

  def self.from_csv(text, limit: nil)
    analyze(parse(text), limit: limit)
  end

  def self.render(result, limit: nil)
    out = +format("%-12s %8s %7s %7s  %s", 'owner', 'accounts', 'tier 1', 'share', limit ? 'flag' : '').rstrip << "\n"
    result.owners.each do |o|
      out << format("%-12s %8d %7d %6.1f%%  %s\n", o.owner, o.accounts, o.tier1, o.share, o.over_limit ? 'OVER LIMIT' : '').rstrip << "\n"
    end
    out << format("\n%d accounts across %d owners\n", result.total, result.owners.size)
    out << format("average per owner: %.2f\n", result.average)
    out << format("spread (max minus min): %d\n", result.spread)
    out << "most accounts: #{result.most.join(', ')}\n"
    out << "fewest accounts: #{result.fewest.join(', ')}\n"
    out
  end
end

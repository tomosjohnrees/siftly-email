# frozen_string_literal: true

require_relative "test_helper"

class SiftlyEmailTest < Minitest::Test
  def test_disposable_email_domain_filter_flags_known_domains
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :disposable_email_domain
    end

    result = Siftly.check(value: "pitch@mailinator.com")

    assert result.spam?
    assert_equal [:disposable_email_domain], result.matches.map(&:filter)
    assert_equal "mailinator.com", result.matches.first.metadata[:domain]
  end

  def test_suspicious_email_localpart_filter_scores_multiple_signals
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :suspicious_email_localpart
      config.filter :suspicious_email_localpart do |filter|
        filter.weight = 0.25
      end
    end

    result = Siftly.check(value: "seo-growth-9999-team@example.com")

    assert result.spam?
    assert_in_delta 1.0, result.score, 0.001
    assert_includes result.matches.first.metadata[:signals], :many_digits
    assert_includes result.matches.first.metadata[:signals], :spam_token
  end

  def test_role_account_email_filter_detects_generic_inboxes
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :role_account_email
    end

    result = Siftly.check(value: "sales@example.com")

    assert result.spam?
    assert_equal [:role_account_email], result.matches.map(&:filter)
  end
end

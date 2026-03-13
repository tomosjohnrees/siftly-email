# frozen_string_literal: true

module Siftly
  module Email
    class DisposableEmailDomainFilter < Siftly::Filter
      register_as :disposable_email_domain

      DEFAULT_BLOCKED_DOMAINS = %w[
        guerrillamail.com
        mailinator.com
        sharklasers.com
        temp-mail.org
        yopmail.com
      ].freeze

      def call(value:, attribute: nil, record: nil, context: {})
        _localpart, domain = Helpers.split_email(value)
        blocked_domains = Array(config.fetch(:blocked_domains, DEFAULT_BLOCKED_DOMAINS)).map(&:downcase)
        matched = domain && blocked_domains.include?(domain)

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.9).to_f : 0.0,
          reason: matched ? "Email domain is a known disposable provider" : nil,
          metadata: { domain: domain, attribute: attribute, context_keys: context.keys }
        )
      end
    end
  end
end

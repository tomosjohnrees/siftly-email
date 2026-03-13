# frozen_string_literal: true

module Siftly
  module Email
    class RoleAccountEmailFilter < Siftly::Filter
      register_as :role_account_email

      DEFAULT_ROLE_ACCOUNTS = %w[
        admin
        contact
        hello
        info
        marketing
        sales
        support
        team
      ].freeze

      def call(value:, attribute: nil, record: nil, context: {})
        localpart, domain = Helpers.split_email(value)
        role_accounts = Array(config.fetch(:role_accounts, DEFAULT_ROLE_ACCOUNTS)).map(&:downcase)
        matched = localpart && role_accounts.include?(localpart)

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.4).to_f : 0.0,
          reason: matched ? "Email localpart is a generic role account" : nil,
          metadata: { localpart: localpart, domain: domain, attribute: attribute, context_keys: context.keys }
        )
      end
    end
  end
end

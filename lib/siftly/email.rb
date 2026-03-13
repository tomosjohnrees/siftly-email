# frozen_string_literal: true

require "siftly"

require_relative "email/version"
require_relative "email/helpers"
require_relative "email/disposable_email_domain_filter"
require_relative "email/suspicious_email_localpart_filter"
require_relative "email/role_account_email_filter"

module Siftly
  module Email
    FILTERS = [
      DisposableEmailDomainFilter,
      SuspiciousEmailLocalpartFilter,
      RoleAccountEmailFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :email })
      end
    end
  end
end

Siftly::Email.register!

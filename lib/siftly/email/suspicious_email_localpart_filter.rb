# frozen_string_literal: true

module Siftly
  module Email
    class SuspiciousEmailLocalpartFilter < Siftly::Filter
      register_as :suspicious_email_localpart

      DEFAULT_SPAM_TOKENS = %w[seo growth hack crypto casino loan payday backlinks guestpost].freeze

      def call(value:, attribute: nil, record: nil, context: {})
        localpart, domain = Helpers.split_email(value)
        signals = suspicious_signals(localpart)
        matched = signals.any?

        result(
          matched: matched,
          score: matched ? signals.length * config.fetch(:weight, 0.35).to_f : 0.0,
          reason: matched ? "Email localpart looks auto-generated or campaign-oriented" : nil,
          metadata: { localpart: localpart, domain: domain, signals: signals, attribute: attribute, context_keys: context.keys }
        )
      end

      private

      def suspicious_signals(localpart)
        return [] if localpart.to_s.empty?

        signals = []
        signals << :many_digits if localpart.count("0-9") >= config.fetch(:min_digits, 4).to_i
        signals << :long_localpart if localpart.length >= config.fetch(:min_length, 18).to_i
        signals << :separator_burst if localpart.scan(/[._-]/).length >= config.fetch(:max_separators, 3).to_i

        spam_tokens = Array(config.fetch(:spam_tokens, DEFAULT_SPAM_TOKENS))
        signals << :spam_token if spam_tokens.any? { |token| localpart.include?(token) }

        Array(config.fetch(:patterns, [])).each do |pattern|
          regex = pattern.is_a?(Regexp) ? pattern : Regexp.new(pattern.to_s, Regexp::IGNORECASE)
          signals << :custom_pattern if localpart.match?(regex)
        end

        signals.uniq
      end
    end
  end
end

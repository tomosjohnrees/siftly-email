# frozen_string_literal: true

module Siftly
  module Email
    module Helpers
      module_function

      def split_email(value)
        email = value.to_s.strip.downcase
        return [nil, nil] unless email.include?("@")

        localpart, domain = email.split("@", 2)
        return [nil, nil] if localpart.to_s.empty? || domain.to_s.empty?

        [localpart, domain]
      end
    end
  end
end

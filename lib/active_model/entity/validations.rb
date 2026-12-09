# frozen_string_literal: true

module ActiveModel
  module Entity
    # Module containing validations-related mixins, functions and classes.
    module Validations
      private

      # Cast structured attributes before validators try to use them. Active Model
      # memoizes successful casts and turns a false result into ValidationError.
      def run_validations!
        castable = true
        self.class.attribute_types.each do |name, type|
          next unless type.is_a?(Type::Array) || type.is_a?(Type::Entity)

          @attributes.fetch_value(name)
        rescue Type::CastError => e
          errors.add(name, e.message)
          castable = false
        end

        castable && super
      end
    end
  end
end

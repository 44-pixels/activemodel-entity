# frozen_string_literal: true

module ActiveModel
  module Entity
    # Module containing validations-related mixins, functions and classes.
    module Validations
      private

      def run_validations!
        # Evaluate every cast before all? so errors include every malformed field.
        casts = self.class.attribute_types.map { |name, type| castable_attribute?(name, type) }
        casts.all? && super
      end

      def castable_attribute?(name, type)
        return true unless type.is_a?(Type::Array) || type.is_a?(Type::Entity)

        @attributes.fetch_value(name)
        true
      rescue Type::CastError => e
        errors.add(name, e.message)
        false
      end
    end
  end
end

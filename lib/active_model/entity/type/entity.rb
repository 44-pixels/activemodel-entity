# frozen_string_literal: true

module ActiveModel
  module Entity
    module Type
      # Attribute type for associated model's representation. It is registered under the
      # +:entity+ key.
      #
      #   class Role
      #     include ActiveModel::Attributes
      #   end
      #
      #   class Person
      #     include ActiveModel::Attributes
      #
      #     attribute :role, :model, class_name: 'Role'
      #   end
      #
      #   person = Person.new
      #   person.role = Role.new
      #
      #   person.role.class # => Role
      #
      class Entity < ::ActiveModel::Type::Value
        attr_reader :class_name

        def initialize(class_name: nil)
          super()
          @class_name = class_name
        end

        def type
          :entity
        end

        def type_cast_for_schema(value)
          raise NotImplementedError
        end

        # Fallback for direct calls
        def serialize(value)
          serialize_with_options(value)
        end

        # Serialize entity with options
        def serialize_with_options(value, options = {})
          return nil if value.nil?

          entity_type.represent(value, options)
        end

        def entity_type
          @entity_type ||= class_name.constantize
        end

        def cast_json(value)
          cast_entity(value) { |attributes| entity_type.from_json(attributes) }
        end

        private

        def cast_value(value)
          cast_entity(value) { |attributes| entity_type.new(attributes) }
        end

        def cast_entity(value)
          return nil if value.nil?
          return value if value.is_a?(entity_type)
          return yield(value) if value.is_a?(Hash) || value.is_a?(ActionController::Parameters)

          raise CastError, "must be an object or an instance of #{class_name}"
        end
      end
    end
  end
end

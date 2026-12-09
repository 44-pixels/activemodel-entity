# frozen_string_literal: true

require "active_model/type"

require_relative "type/entity"
require_relative "type/array"

module ActiveModel
  module Entity
    # Type container module responsible for registration of new attribute types.
    module Type
      # A supplied value has the wrong shape for a structured attribute.
      class CastError < ArgumentError; end

      ::ActiveModel::Type.register(:entity, Type::Entity)
      ::ActiveModel::Type.register(:array, Type::Array)
    end
  end
end

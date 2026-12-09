# frozen_string_literal: true

RSpec.describe ActiveModel::Entity do
  it "has a version number" do
    expect(ActiveModel::Entity::VERSION).not_to be nil
  end

  describe "validating structured attributes" do
    before do
      stub_const("LineItem", Class.new do
        include ActiveModel::Entity
        attribute :quantity, :integer
      end)
      stub_const("Invoice", Class.new do
        include ActiveModel::Entity
        attribute :item, :entity, class_name: "LineItem"
        attribute :items, :array, of: "LineItem"
        validates_nested
      end)
    end

    %i[new from_json].each do |constructor|
      it "reports a malformed array and entity on their attributes via #{constructor}" do
        invoice = Invoice.public_send(constructor, { "item" => 1, "items" => "wrong" })

        expect { invoice.validate! }.to raise_error(ActiveModel::ValidationError) do |error|
          expect(error.model).to equal(invoice)
          expect(error.model.errors[:item]).to include("must be an object or an instance of LineItem")
          expect(error.model.errors[:items]).to include("must be an array")
        end
        expect(invoice).not_to be_valid

        invoice.item = nil
        invoice.items = [{ quantity: "12" }]
        expect(invoice.validate!).to be(true)
        expect(invoice.items.first.quantity).to eq(12)
      end

      it "identifies the malformed element in an array of entities via #{constructor}" do
        invoice = Invoice.public_send(constructor, { "items" => [{}, "wrong"] })

        expect(invoice).not_to be_valid
        expect(invoice.errors[:items]).to include("element 1 must be an object or an instance of LineItem")
      end
    end

    it "rejects a malformed optional array even when no other validator reads it" do
      stub_const("Batch", Class.new do
        include ActiveModel::Entity
        attribute :quantities, :array, of: :integer
      end)

      expect { Batch.from_json("quantities" => {}).validate! }.to raise_error(ActiveModel::ValidationError)
      expect(Batch.new.validate!).to be(true)
    end
  end
end

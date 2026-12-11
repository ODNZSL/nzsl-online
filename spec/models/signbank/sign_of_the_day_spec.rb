require "rails_helper"

RSpec.describe Signbank::SignOfTheDay, type: :model do
  describe ".find" do
    it "returns a safe-for-work sign" do
      sign = described_class.find

      expect(Signbank::Sign.safe_for_work.pluck(:id)).to include(sign.id)
    end

    it "returns the same sign for the same date" do
      date = Date.new(2026, 12, 11)

      expect(described_class.find(date)).to eq described_class.find(date)
    end

    it "returns different signs across different dates" do
      signs = (0...7).map { |n| described_class.find(Date.new(2026, 12, 1) + n) }

      expect(signs.uniq.size).to be > 1
    end
  end
end

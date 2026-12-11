module Signbank
  class SignOfTheDay
    ##
    # Picks a sign deterministically from the date, so every process agrees on
    # the same sign without needing a shared cache. The date is hashed so that
    # consecutive days don't walk through signs in id order.
    def self.find(date = Date.current)
      ids = Sign.safe_for_work.order(:id).pluck(:id)
      return if ids.empty?

      offset = Digest::SHA256.hexdigest(date.iso8601).to_i(16) % ids.size
      Sign.find(ids[offset])
    end
  end
end

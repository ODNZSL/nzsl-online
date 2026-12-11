module Signbank
  class SignOfTheDay
    CACHE_KEY = "signbank-sign-of-the-day".freeze

    ##
    # Picks a sign deterministically from the date, so every process agrees on
    # the same sign without needing a shared cache. The date is hashed so that
    # consecutive days don't walk through signs in id order.
    #
    # The chosen id is cached per process (memory store) to avoid scanning all
    # signs on every request; this is safe because every process computes the
    # same id for a given date.
    def self.find(date = Date.current)
      id = Rails.cache.fetch([CACHE_KEY, date.iso8601], expires_in: 1.day, skip_nil: true) { pick_id(date) }

      Sign.find_by(id:) if id
    end

    def self.pick_id(date)
      ids = Sign.safe_for_work.order(:id).pluck(:id)
      return if ids.empty?

      ids[Digest::SHA256.hexdigest(date.iso8601).to_i(16) % ids.size]
    end
    private_class_method :pick_id
  end
end

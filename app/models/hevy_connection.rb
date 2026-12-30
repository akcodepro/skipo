class HevyConnection < ApplicationRecord
  belongs_to :user

  # Tokens are encrypted at rest (Hevy Developer Terms, clause 10).
  encrypts :access_token
  encrypts :refresh_token
end

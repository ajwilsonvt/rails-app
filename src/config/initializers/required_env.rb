# Development and test use a local key Rails generates in tmp/, which is ignored
# by git. Production must be given its own and fails at boot without it.
if Rails.env.production? && ENV['SECRET_KEY_BASE'].to_s.length < 64
  raise 'SECRET_KEY_BASE must be set to at least 64 characters (generate one with `bin/rails secret`).'
end

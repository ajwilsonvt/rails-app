# Fails fast at boot with a named error instead of a confusing cookie error later.
unless Rails.env.test?
  key = Rails.application.secrets.secret_key_base.to_s
  if key.length < 64
    raise "SECRET_KEY_BASE must be set to at least 64 characters " \
          "(generate one with `bin/rails secret`; bin/dev does this for you)."
  end
end

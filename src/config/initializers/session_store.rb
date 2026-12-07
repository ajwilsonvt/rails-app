# Host-scoped on purpose: no domain attribute.
Rails.application.config.session_store :cookie_store, key: '_string_workshop_session', same_site: :lax

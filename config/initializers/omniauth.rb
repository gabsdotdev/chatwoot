# OmniAuth configuration
# Sets the full host URL for callbacks and proper redirect handling
OmniAuth.config.full_host = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2, ENV.fetch('GOOGLE_OAUTH_CLIENT_ID', nil), ENV.fetch('GOOGLE_OAUTH_CLIENT_SECRET', nil), {
    access_type: 'online',
    overridable_authorize_options: []
  }

  # Generic OpenID Connect login (Keycloak, Authentik, Entra ID...). The login button only shows when OIDC_ISSUER is set.
  provider :openid_connect, {
    issuer: ENV.fetch('OIDC_ISSUER', nil),
    discovery: true,
    scope: [:openid, :email, :profile],
    pkce: true,
    client_options: {
      identifier: ENV.fetch('OIDC_CLIENT_ID', nil),
      secret: ENV.fetch('OIDC_CLIENT_SECRET', nil),
      redirect_uri: "#{ENV.fetch('FRONTEND_URL', 'http://localhost:3000')}/omniauth/openid_connect/callback"
    }
  }
end

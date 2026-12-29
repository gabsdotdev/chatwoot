# Ends the session at the OpenID Connect provider after the dashboard signs the user out.
# Enable it by setting the LOGOUT_REDIRECT_LINK installation config to /oidc/logout.
class OidcLogoutController < ApplicationController
  ID_TOKEN_COOKIE = :oidc_id_token

  def show
    end_session_endpoint = discover_end_session_endpoint
    return redirect_to login_page_url if end_session_endpoint.blank?

    redirect_to "#{end_session_endpoint}?#{end_session_params.to_query}", allow_other_host: true
  end

  private

  def discover_end_session_endpoint
    issuer = ENV.fetch('OIDC_ISSUER', nil)
    return if issuer.blank?

    OpenIDConnect::Discovery::Provider::Config.discover!(issuer).end_session_endpoint
  end

  # Providers such as Keycloak skip their logout confirmation screen only when they receive the ID token.
  # Without it, for example after a password login, the client id lets them still redirect back.
  def end_session_params
    id_token = cookies[ID_TOKEN_COOKIE]
    cookies.delete(ID_TOKEN_COOKIE)
    identification = id_token.present? ? { id_token_hint: id_token } : { client_id: ENV.fetch('OIDC_CLIENT_ID') }
    identification.merge(post_logout_redirect_uri: login_page_url)
  end

  def login_page_url
    "#{ENV.fetch('FRONTEND_URL')}/app/login"
  end
end

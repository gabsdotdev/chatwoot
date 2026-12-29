require 'rails_helper'

RSpec.describe 'OidcLogoutController', type: :request do
  let(:end_session_endpoint) { 'https://idp.example.com/realms/acme/protocol/openid-connect/logout' }
  let(:provider_config) { instance_double(OpenIDConnect::Discovery::Provider::Config::Response, end_session_endpoint: end_session_endpoint) }
  let(:oidc_env) { { OIDC_ISSUER: 'https://idp.example.com/realms/acme', OIDC_CLIENT_ID: 'chatwoot', FRONTEND_URL: 'http://www.example.com' } }
  let(:post_logout_redirect) { CGI.escape('http://www.example.com/app/login') }

  before do
    allow(OpenIDConnect::Discovery::Provider::Config).to receive(:discover!).with('https://idp.example.com/realms/acme').and_return(provider_config)
  end

  describe 'GET /oidc/logout' do
    it 'sends the ID token to the provider and forgets it' do
      with_modified_env(**oidc_env) do
        cookies[:oidc_id_token] = 'id-token-value'

        get '/oidc/logout'

        expect(response).to redirect_to("#{end_session_endpoint}?id_token_hint=id-token-value&post_logout_redirect_uri=#{post_logout_redirect}")
        expect(response.cookies).to include('oidc_id_token' => nil)
      end
    end

    it 'identifies the client when there is no ID token' do
      with_modified_env(**oidc_env) do
        get '/oidc/logout'

        expect(response).to redirect_to("#{end_session_endpoint}?client_id=chatwoot&post_logout_redirect_uri=#{post_logout_redirect}")
      end
    end

    it 'returns to the login page when the provider has no end session endpoint' do
      allow(provider_config).to receive(:end_session_endpoint).and_return(nil)

      with_modified_env(**oidc_env) do
        get '/oidc/logout'

        expect(response).to redirect_to('http://www.example.com/app/login')
      end
    end

    it 'returns to the login page when OpenID Connect is not configured' do
      with_modified_env OIDC_ISSUER: nil, FRONTEND_URL: 'http://www.example.com' do
        get '/oidc/logout'

        expect(response).to redirect_to('http://www.example.com/app/login')
        expect(OpenIDConnect::Discovery::Provider::Config).not_to have_received(:discover!)
      end
    end
  end
end

# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::Fasp::Registration::Completion', feature: :fasp do
  describe 'GET /api/fasp/registration/completion' do
    context 'when no `return_id` is given' do
      it 'returns 404' do
        get api_fasp_registration_completion_path

        expect(response).to have_http_status 404
      end
    end

    context 'when not matching provider can be found for `return_id`' do
      it 'returns 404' do
        get api_fasp_registration_completion_path(return_id: 23)

        expect(response).to have_http_status 404
      end
    end

    context 'when `return_id` matches a known provider' do
      it 'redirects to admin page to enable provider' do
        provider = Fabricate(:fasp_provider)

        get api_fasp_registration_completion_path(return_id: provider.signed_id(purpose: :reg))

        expect(response).to redirect_to(new_admin_fasp_provider_registration_path(provider))
      end
    end
  end
end

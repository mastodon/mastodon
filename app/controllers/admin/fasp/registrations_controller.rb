# frozen_string_literal: true

class Admin::Fasp::RegistrationsController < Admin::BaseController
  before_action :set_provider

  def new
    authorize [:admin, :fasp, :provider], :create?
  end

  def create
    authorize [:admin, :fasp, :provider], :create?

    options = {}
    if Fasp::EnableProviderService.new.perform(@provider)
      if @provider.in_use?
        options[:notice] = t('admin.fasp.providers.enabled')
      elsif @provider.registration_url
        options[:alert] = t('admin.fasp.providers.manual_registration_required')
      end
    else
      options[:alert] = t('admin.fasp.providers.enabling_failed')
    end

    redirect_to admin_fasp_providers_path, **options
  end

  private

  def set_provider
    @provider = Fasp::Provider.find(params[:provider_id])
  end
end

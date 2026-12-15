# frozen_string_literal: true

class Admin::Fasp::ProvidersController < Admin::BaseController
  before_action :set_provider, only: [:show, :edit, :update, :destroy]

  def index
    authorize [:admin, :fasp, :provider], :index?

    providers = Fasp::Provider.order(confirmed: :asc, created_at: :desc)
    @used_providers, @unused_providers = providers.partition(&:in_use?)
  end

  def show
    authorize [:admin, @provider], :show?
  end

  def new
    authorize [:admin, :fasp, :provider], :create?
  end

  def edit
    authorize [:admin, @provider], :update?
  end

  def create
    authorize [:admin, :fasp, :provider], :create?

    options = {}
    if Fasp::AddProviderService.new.perform(params[:hostname])
      options[:notice] = t('admin.fasp.providers.added')
    else
      options[:alert] = t('admin.fasp.providers.adding_failed')
    end

    redirect_to admin_fasp_providers_path, **options
  rescue ActiveRecord::RecordNotUnique
    redirect_to admin_fasp_providers_path, alert: t('admin.fasp.providers.already_exists')
  end

  def update
    authorize [:admin, @provider], :update?

    if @provider.update(provider_params)
      redirect_to admin_fasp_providers_path
    else
      render :edit
    end
  end

  def destroy
    authorize [:admin, @provider], :destroy?

    @provider.destroy

    redirect_to admin_fasp_providers_path
  end

  private

  def provider_params
    params.expect(fasp_provider: [fasp_capabilities_attributes: {}])
  end

  def set_provider
    @provider = Fasp::Provider.find(params[:id])
  end
end

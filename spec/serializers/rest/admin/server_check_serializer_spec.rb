# frozen_string_literal: true

require 'rails_helper'

RSpec.describe REST::Admin::ServerCheckSerializer do
  subject do
    serialized_record_json(
      record,
      described_class,
      options: { scope: current_user, scope_name: :current_user }
    )
  end

  let(:role) { Fabricate(:user_role, permissions_as_keys: [:administrator]) }
  let(:current_user) { Fabricate(:user, role:) }

  let(:record) { Fabricate('Admin::ServerCheck', key: 'rules', status: 'pending') }

  it 'includes server check attributes' do
    expect(subject).to include(
      'key' => record.key,
      'status' => record.status,
      'ignored' => record.ignored,
      'severity' => record.severity,
      'category' => record.category,
      'checked_at' => match_api_datetime_format,
      'title' => be_a(String),
      'explanation' => be_a(String),
      'setup_url' => be_a(String)
    )
  end
end

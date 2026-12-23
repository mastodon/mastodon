# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::Accounts::ModerationActionsController do
  render_views

  let(:user) { Fabricate(:admin_user) }

  before do
    sign_in user
  end

  describe 'POST #preview' do
    let(:report) { Fabricate(:report) }
    let(:account_id) { report.account.id }
    let(:action) { '' }

    before do
      post :preview, params: { admin_account_action: { report_id: report.id, type: action }, account_id: account_id }
    end

    context 'when the action is "suspend"' do
      let(:action) { 'suspend' }

      it 'returns http success' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the action is "silence"' do
      let(:action) { 'silence' }

      it 'returns http success' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the action is "delete"' do
      let(:action) { 'delete' }

      it 'returns http success' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the action is "mark_as_sensitive"' do
      let(:action) { 'mark_as_sensitive' }

      it 'returns http success' do
        expect(response).to have_http_status(200)
      end
    end
  end

  describe 'POST #create' do
    let(:target_account) { Fabricate(:account) }
    let(:statuses)       { [Fabricate(:status, account: target_account), Fabricate(:status, account: target_account)] }
    let(:report)         { Fabricate(:report, target_account: target_account, status_ids: statuses.map(&:id)) }
    let(:account_id)     { target_account.id }
    let(:text)           { 'hello' }
    let(:action)         { 'none' }
    let(:common_params)  { { admin_account_action: { report_id: report.id, text: text, type: action, include_statuses: true }, account_id: account_id } }

    before do
      _media = Fabricate(:media_attachment, account: target_account, status: statuses[0])
      post :create, params: common_params
    end

    shared_examples 'common behavior' do
      it 'closes the report and redirects' do
        expect { subject }.to create_target_account_strike
        mark_report_action_taken

        expect(report.target_account.strikes.last.text).to eq text
        expect(response).to redirect_to(admin_reports_path)
      end

      context 'when text is unset' do
        let(:common_params) { { admin_account_action: { report_id: report.id, type: action, include_statuses: true }, account_id: account_id } }

        it 'closes the report and redirects' do
          expect { subject }.to create_target_account_strike
          mark_report_action_taken

          expect(report.target_account.strikes.last.text).to eq ''
          expect(response).to redirect_to(admin_reports_path)
        end
      end

      def mark_report_action_taken
        expect(report.action_taken?).to be false
        expect(report.reload.action_taken?).to be true
      end

      def create_target_account_strike
        change { report.target_account.strikes.count }.by(1)
      end
    end

    shared_examples 'all action types' do
      context 'when the action is "suspend"' do
        let(:action) { 'suspend' }

        it_behaves_like 'common behavior'

        it 'suspends the target account' do
          expect(report.target_account.suspended?).to be false
          subject
          expect(report.target_account.reload.suspended?).to be true
        end
      end

      context 'when the action is "silence"' do
        let(:action) { 'silence' }

        it_behaves_like 'common behavior'

        it 'silences the target account' do
          expect(report.target_account.silenced?).to be false
          subject
          expect(report.target_account.reload.silenced?).to be true
        end
      end

      context 'when the action is "delete"' do
        let(:action) { 'delete' }

        it_behaves_like 'common behavior'
      end

      context 'when the action is "mark_as_sensitive"' do
        let(:action) { 'mark_as_sensitive' }
        let(:statuses) { [media_attached_status, media_attached_deleted_status] }

        let(:media_attached_status) { Fabricate(:status, account: target_account) }
        let(:media_attached_deleted_status) { Fabricate(:status, account: target_account, deleted_at: 1.day.ago) }
        let(:last_media_attached_status) { Fabricate(:status, account: target_account) }

        before do
          _last_media_attachment = Fabricate(:media_attachment, account: target_account, status: last_media_attached_status)
          _last_status = Fabricate(:status, account: target_account)
          _media_attachment = Fabricate(:media_attachment, account: target_account, status: media_attached_status)
          _media_attachment2 = Fabricate(:media_attachment, account: target_account, status: media_attached_deleted_status)
          _status = Fabricate(:status, account: target_account)
        end

        it_behaves_like 'common behavior'

        it 'marks the non-deleted as sensitive' do
          subject
          expect(media_attached_status.reload.sensitive).to be true
        end
      end

      context 'when the action is "invalid_action"' do
        let(:action) { 'invalid_action' }

        it do
          expect(response).to_not have_http_status(302)
        end
      end
    end

    context 'with action as submit button' do
      subject { post :create, params: common_params.merge({ action => '' }) }

      it_behaves_like 'all action types'
    end

    context 'with multiple reports' do
      subject { post :create, params: common_params.merge({ action => action }) }

      let(:common_params) { { admin_account_action: { report_id: report.id, type: action, include_statuses: true, send_email_notification: true, send_email_notification_to_reporter: true, text: '', notification_text: 'this goes out to all mods' }, account_id: target_account_id } }
      let(:action) { 'disable' }
      let(:statuses) { [Fabricate(:status, account: target_account), Fabricate(:status, account: target_account)] }
      let(:target_account_id) { target_account.id }
      let!(:report) { Fabricate(:report, action_taken_at: nil, target_account: target_account, status_ids: statuses.map(&:id)) }
      let!(:second_report) { Fabricate(:report, target_account: target_account, comment: 'very serious') }
      let!(:third_report) { Fabricate(:report, target_account: target_account, comment: 'but why?') }

      it 'notifies all 3 reporters about the action taken', :inline_jobs do
        report
        second_report
        third_report
        emails = capture_emails { subject }

        expect(emails.size)
          .to eq(3)
      end
    end
  end
end

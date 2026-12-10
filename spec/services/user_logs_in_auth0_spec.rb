require 'rails_helper'

RSpec.describe UserLogsInAuth0 do
  describe '#call' do
    let(:user) { create(:user) }
    let(:auth0_log_entry) do
      {
        log_id: '90020260101000000000000000000000000000000000000000000001',
        date: '2026-01-01T12:00:00.000Z',
        type: 's',
        description: 'Successful login',
        details: {
          prompt: 'login'
        },
        location_info: {
          country_code: 'GB'
        }
      }
    end

    subject { described_class.new(user: user).call }

    before(:each) do
      stub_auth0_token_request
    end

    it 'fetches logs from Auth0 and returns string-keyed hashes' do
      # rubocop:disable Layout/LineLength
      auth0_logs_call = stub_request(:get, %r{api/v2/logs})
                        .to_return(
                          status: 200,
                          body: {
                            start: 0,
                            limit: 5,
                            length: 5,
                            total: 5,
                            logs: Array.new(5, auth0_log_entry)
                          }.to_json,
                          headers: { 'Content-Type' => 'application/json' }
                        )
      # rubocop:enable Layout/LineLength

      result = subject

      expect(auth0_logs_call).to have_been_requested
      expect(result).to be_an(Array)
      expect(result.length).to eq(5)
      expect(result.first).to be_a(Hash)
      expect(result.first['type']).to eq('s')
      expect(result.first['details']).to eq({ 'prompt' => 'login' })
      expect(result.first['location_info']).to eq({ 'country_code' => 'GB' })
    end
  end
end

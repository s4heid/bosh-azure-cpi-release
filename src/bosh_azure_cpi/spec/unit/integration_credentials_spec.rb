# frozen_string_literal: true

require_relative '../integration/credentials'

describe IntegrationCredentials do
  let(:static_env) do
    {
      'BOSH_AZURE_TENANT_ID' => 'tenant',
      'BOSH_AZURE_CLIENT_ID' => 'client',
      'BOSH_AZURE_CLIENT_SECRET' => 'secret'
    }
  end
  let(:static_credentials) { { 'tenant_id' => 'tenant', 'client_id' => 'client', 'client_secret' => 'secret' } }
  let(:managed_env) { { 'BOSH_AZURE_CREDENTIALS_SOURCE' => 'managed_identity' } }

  it 'uses static credentials by default and for explicit static mode, ignoring an identity selector' do
    expect(described_class.from_env(static_env)).to eq(static_credentials)
    expect(described_class.from_env(static_env.merge(
      'BOSH_AZURE_CREDENTIALS_SOURCE' => 'static',
      'BOSH_AZURE_MANAGED_IDENTITY_RESOURCE_ID' => 'unrelated'
    ))).to eq(static_credentials)
  end

  %w[BOSH_AZURE_TENANT_ID BOSH_AZURE_CLIENT_ID BOSH_AZURE_CLIENT_SECRET].each do |key|
    it "requires #{key} in static mode" do
      expect { described_class.from_env(static_env.reject { |name, _| name == key }) }
        .to raise_error(KeyError, /#{key}/)
    end
  end

  it 'uses managed identity without static credentials or a selector' do
    expect(described_class.from_env(managed_env)).to eq('credentials_source' => 'managed_identity')
    expect(described_class.from_env(managed_env.merge('BOSH_AZURE_MANAGED_IDENTITY_RESOURCE_ID' => '')))
      .to eq('credentials_source' => 'managed_identity')
  end

  it 'passes a user-assigned identity resource ID through unchanged' do
    resource_id = '/subscriptions/sub/resourceGroups/rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id'
    expect(described_class.from_env(managed_env.merge('BOSH_AZURE_MANAGED_IDENTITY_RESOURCE_ID' => resource_id)))
      .to eq('credentials_source' => 'managed_identity', 'managed_identity_resource_id' => resource_id)
  end

  ['', 'unknown'].each do |source|
    it "rejects credential source #{source.inspect}" do
      expect { described_class.from_env('BOSH_AZURE_CREDENTIALS_SOURCE' => source) }
        .to raise_error(ArgumentError, /Invalid BOSH_AZURE_CREDENTIALS_SOURCE/)
    end
  end
end

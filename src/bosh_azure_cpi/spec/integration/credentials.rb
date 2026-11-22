# frozen_string_literal: true

module Bosh
  module AzureCloud; end
end

require_relative '../../lib/cloud/azure/utils/helpers'

module IntegrationCredentials
  def self.from_env(env = ENV)
    source = env.fetch('BOSH_AZURE_CREDENTIALS_SOURCE', Bosh::AzureCloud::Helpers::CREDENTIALS_SOURCE_STATIC)

    case source
    when Bosh::AzureCloud::Helpers::CREDENTIALS_SOURCE_STATIC
      {
        'tenant_id' => env.fetch('BOSH_AZURE_TENANT_ID'),
        'client_id' => env.fetch('BOSH_AZURE_CLIENT_ID'),
        'client_secret' => env.fetch('BOSH_AZURE_CLIENT_SECRET')
      }
    when Bosh::AzureCloud::Helpers::CREDENTIALS_SOURCE_MANAGED_IDENTITY
      credentials = { 'credentials_source' => source }
      resource_id = env['BOSH_AZURE_MANAGED_IDENTITY_RESOURCE_ID']
      credentials['managed_identity_resource_id'] = resource_id unless resource_id.nil? || resource_id.empty?
      credentials
    else
      raise ArgumentError, "Invalid BOSH_AZURE_CREDENTIALS_SOURCE #{source.inspect}; expected static or managed_identity"
    end
  end
end

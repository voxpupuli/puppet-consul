require 'spec_helper'

describe Puppet::Type.type(:consul_key_value) do
  it 'fails if no name is provided' do
    expect do
      Puppet::Type.type(:consul_key_value).new(type: 'client')
    end.to raise_error(Puppet::Error, %r{Title or name must be provided})
  end

  context 'with query parameters provided' do
    before do
      @key_value = Puppet::Type.type(:consul_key_value).new(
        name: 'sample/key',
        value: 'sampleValue',
        flags: 1,
      )
    end

    it 'defaults to localhost' do
      expect(@key_value[:hostname]).to eq('localhost')
    end

    it 'defaults to http' do
      expect(@key_value[:protocol]).to eq(:http)
    end
  end

  it 'does not warn when acl_api_token is Sensitive' do
    resource = Puppet::Type.type(:consul_key_value).new(name: 'sample/key', acl_api_token: 'secret')
    allow(resource).to receive(:warning)
    resource.set_sensitive_parameters([:acl_api_token])
    expect(resource).not_to have_received(:warning)
  end
end

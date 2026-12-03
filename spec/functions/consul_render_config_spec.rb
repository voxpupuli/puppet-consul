# frozen_string_literal: true

require 'spec_helper'

describe 'consul::render_config' do
  let(:data) { { 'service' => { 'name' => 'web', 'port' => 80, 'meta' => { 'env' => 'prod' } } } }

  it 'renders sorted JSON' do
    is_expected.to run.with_params(data, 'json').and_return('{"service":{"meta":{"env":"prod"},"name":"web","port":80}}')
  end

  it 'renders pretty JSON' do
    is_expected.to run.with_params({ 'a' => 1 }, 'json', true, 2).and_return("{\n  \"a\": 1\n}\n")
  end

  it 'renders HCL with meta as a map' do
    is_expected.to run.with_params(data, 'hcl').and_return(<<~HCL)
      service {
        name = "web"
        port = 80
        meta = {
          env = "prod"
        }
      }
    HCL
  end

  it 'rejects unknown formats' do
    is_expected.to run.with_params(data, 'yaml').and_raise_error(ArgumentError)
  end
end

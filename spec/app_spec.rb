require_relative '../app'
require 'rack/test'
require 'rspec'

RSpec.describe 'My Todo App' do
  include Rack::Test::Methods

  def app
    Sinatra::Application
  end

  it "loads the home page" do
    get '/'
    expect(last_response).to be_ok
    expect(last_response.body).to include("My Todo List")
  end
end

require 'test_helper'

class PagesControllerTest < ActionDispatch::IntegrationTest
  test 'about lists every registered operation' do
    get about_url
    assert_response :success
    StringCraft::Registry.default.each { |operation| assert_includes response.body, operation.label }
  end

  test 'contact page renders' do
    get contact_url
    assert_response :success
  end
end

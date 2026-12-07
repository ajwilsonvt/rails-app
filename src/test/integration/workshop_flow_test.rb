require 'test_helper'

class WorkshopFlowTest < ActionDispatch::IntegrationTest
  def pipeline_field
    css_select('input[name="pipeline"]').first['value']
  end

  test 'build, preview, undo, save, browse and delete a craft' do
    get root_url
    assert_response :success
    assert_select 'p', /No steps yet/

    post workshop_url, params: { input: ' hi ', pipeline: pipeline_field, command: 'add', operation: 'trim' }
    post workshop_url, params: { input: ' hi ', pipeline: pipeline_field, command: 'add', operation: 'append', argument: '!' }
    assert_response :success
    assert_select '.output-line .craft-text', 'hi!'

    post workshop_url, params: { input: ' hi ', pipeline: pipeline_field, command: 'undo' }
    assert_select '.output-line .craft-text', 'hi'
    post workshop_url, params: { input: ' hi ', pipeline: pipeline_field, command: 'redo' }

    assert_difference 'Craft.count', 1 do
      post crafts_url, params: { title: 'Excited', input: ' hi ', pipeline: pipeline_field }
    end
    craft = Craft.order(:id).last
    assert_redirected_to craft_url(craft)
    assert_equal 'hi!', craft.output

    get crafts_url
    assert_select 'td a', 'Excited'

    get root_url(from: craft.id)
    assert_select 'textarea[name="input"]', ' hi '

    assert_difference 'Craft.count', -1 do
      delete craft_url(craft)
    end
  end

  test 'saving without a title re-renders the workshop with errors' do
    post crafts_url, params: { title: '', input: 'x', pipeline: '{"version":1,"steps":[]}' }
    assert_response :unprocessable_content
    assert_select '.error', /Title can't be blank/
  end

  test 'invalid step input shows an error and keeps the work' do
    post workshop_url, params: { input: 'keep me', pipeline: '{"version":1,"steps":[]}',
                                 command: 'add', operation: 'truncate', argument: 'lots' }
    assert_response :unprocessable_content
    assert_select '.error', /whole number/
    assert_select 'textarea[name="input"]', 'keep me'
  end

  test 'user text is HTML-escaped everywhere it appears' do
    script = '<script>alert(1)</script>'
    post workshop_url, params: { input: script, pipeline: '{"version":1,"steps":[]}', command: 'add', operation: 'trim' }
    refute_includes response.body, script
    assert_includes response.body, '&lt;script&gt;alert(1)&lt;/script&gt;'
  end

  test 'compare shows measures for two saved crafts' do
    get compare_url(left: crafts(:shout).id, right: crafts(:whisper).id)
    assert_response :success
    assert_select '.summary', /added/
    assert_select '.diff ins'
    assert_select '.diff del'
    assert_select 'td', 'UTF-8 bytes'
  end

  test 'compare explains the empty state' do
    Craft.delete_all
    get compare_url
    assert_select '.empty', /at least two/
  end

  test 'forgery protection rejects posts without a token' do
    ActionController::Base.allow_forgery_protection = true
    post workshop_url, params: { input: 'x', pipeline: '{"version":1,"steps":[]}', command: 'reset' }
    assert_response :unprocessable_content
  ensure
    ActionController::Base.allow_forgery_protection = false
  end

  test 'saving a title again adds a version that can be compared' do
    %w[colour color].each do |text|
      post crafts_url, params: { title: 'Spelling', input: text, pipeline: '{"version":1,"steps":[]}' }
    end
    first, second = Craft.versions_of('Spelling').to_a
    assert_equal [1, 2], [first.version, second.version]

    get history_url(title: 'Spelling')
    assert_select 'a', 'Changes since v1'
    get compare_url(left: first.id, right: second.id)
    assert_select '.diff del', /u/
    assert_select '.summary', '1 character removed.'
  end

  test 'an unknown history is not found' do
    get history_url(title: 'nothing')
    assert_response :not_found
  end
end

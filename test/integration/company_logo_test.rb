#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require File.expand_path('../test_helper', __dir__)

class CompanyLogoTest < Redmine::IntegrationTest
  include CompanyLogoTestHelper
  fixtures :users, :email_addresses, :user_preferences, :projects, :members, :member_roles, :roles,
           :enabled_modules, :trackers, :projects_trackers

  def setup
    setup_logo_storage
  end

  def teardown
    teardown_logo_storage
  end

  def test_wrenchinu_logo_until_one_is_uploaded
    get '/login'
    assert_response :success
    assert_select '#header h1 a.company-logo[href=?] img[alt=WrenchInu][src*=?]', '/', 'redmine_company_logo/wrenchinu'
    assert_select '#header h1 .company-logo-title', text: Setting.app_title
    assert_select 'link[href*=?]', 'redmine_company_logo/company_logo'
  end

  def test_admin_uploads_a_logo_and_everyone_sees_it
    log_user('admin', 'admin')
    post '/company_logo', params: { logo: picture(2000, 500) }, headers: { 'Accept' => 'application/json' }
    assert_response :success
    body = response.parsed_body
    assert body['custom']
    assert_equal RedmineCompanyLogo::Logo.version, body['version']
    assert_match %r{/company_logo\.png\?v=\h{12}}, body['url']

    # Shrunk to fit 960x160 and kept as a PNG
    out = `#{Redmine::Thumbnail::CONVERT_BIN} #{RedmineCompanyLogo::Logo.file} -format '%m %w %h' info:`
    assert_equal 'PNG 640 160', out.strip

    get '/projects/ecookbook'
    assert_select '#header h1 a.company-logo img[src=?]', body['url']
    assert_select '#header h1 .company-logo-title .current-project', text: 'eCookbook'

    reset!
    with_settings login_required: '1' do
      get '/login'
      assert_select '#header h1 a.company-logo img[src=?]', body['url']
      get body['url']
      assert_response :success
      assert_equal 'image/png', response.media_type
      assert_match(/max-age=315/, response.headers['Cache-Control'])
    end
  end

  def test_removing_goes_back_to_wrenchinu
    log_user('admin', 'admin')
    post '/company_logo', params: { logo: picture(300, 100) }
    assert RedmineCompanyLogo::Logo.custom?
    delete '/company_logo'
    assert_response :success
    assert_not response.parsed_body['custom']
    assert_not File.exist?(RedmineCompanyLogo::Logo.file)
    get '/company_logo.png'
    assert_response :not_found
    get '/'
    assert_select '#header h1 img[alt=WrenchInu]'
  end

  def test_files_that_are_not_pictures_are_refused
    log_user('admin', 'admin')
    post '/company_logo', params: { logo: text_file }
    assert_response :unprocessable_content
    assert_match(/isn't a picture/, response.parsed_body['errors'].join)
    assert_not RedmineCompanyLogo::Logo.custom?
    assert_empty Dir.glob(File.join(RedmineCompanyLogo::Logo.dir, '*.tmp'))
  end

  def test_only_admins_change_the_logo
    log_user('jsmith', 'jsmith')
    post '/company_logo', params: { logo: picture(300, 100) }
    assert_response :forbidden
    delete '/company_logo'
    assert_response :forbidden
  end

  def test_name_can_be_hidden
    RedmineCompanyLogo.update_settings('show_title' => '0')
    get '/projects/ecookbook'
    assert_select '#header h1 a.company-logo'
    assert_select '#header h1 .company-logo-title', 0
  end

  def test_settings_page
    log_user('admin', 'admin')
    get '/settings/plugin/redmine_company_logo'
    assert_response :success
    assert_select '.company-logo-setting[data-upload-url=?]', '/company_logo'
    assert_select '.company-logo-setting .company-logo-preview img[src*=?]', 'wrenchinu'
    assert_select 'input#settings_show_title[checked=checked]'
  end
end

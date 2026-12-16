#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# Load the Redmine helper
require File.expand_path('../../../test/test_helper', __dir__)

module CompanyLogoTestHelper
  # A picture made with ImageMagick, as an upload
  def picture(width, height, format = 'png')
    path = File.join(Dir.tmpdir, "company_logo_test_#{SecureRandom.hex(4)}.#{format}")
    system(Redmine::Thumbnail::CONVERT_BIN, '-size', "#{width}x#{height}", 'xc:#c8402a', path, exception: true)
    Rack::Test::UploadedFile.new(path, "image/#{format}")
  end

  def text_file
    path = File.join(Dir.tmpdir, "company_logo_test_#{SecureRandom.hex(4)}.png")
    File.write(path, "<svg onload='alert(1)'>not a picture</svg>")
    Rack::Test::UploadedFile.new(path, 'image/png')
  end

  # Each test gets its own files folder and the plugin's default settings
  def setup_logo_storage
    @storage = Dir.mktmpdir
    @old_storage = Attachment.storage_path
    Attachment.storage_path = @storage
    Setting.plugin_redmine_company_logo = RedmineCompanyLogo::DEFAULTS.dup
  end

  def teardown_logo_storage
    Attachment.storage_path = @old_storage
    FileUtils.rm_rf(@storage)
  end
end

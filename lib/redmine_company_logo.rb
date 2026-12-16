#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

module RedmineCompanyLogo
  DEFAULTS = {
    # The uploaded logo's version (blank: the WrenchInu logo)
    'logo_version' => '',
    # Show the site name (or the project) next to the logo; turn off when the logo already has the name in it
    'show_title' => '1'
  }.freeze

  def self.setup
    ApplicationHelper.prepend RedmineCompanyLogo::HeaderPatch
    RedmineCompanyLogo::Hooks
  end

  def self.settings
    DEFAULTS.merge((Setting.plugin_redmine_company_logo || {}).to_h.compact_blank)
  end

  # Changes some settings, keeping the rest
  def self.update_settings(values)
    Setting.plugin_redmine_company_logo = (Setting.plugin_redmine_company_logo || {}).to_h.merge(values)
  end

  def self.show_title?
    settings['show_title'].to_s != '0'
  end
end

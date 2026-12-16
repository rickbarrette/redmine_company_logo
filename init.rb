#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Redmine::Plugin.register :redmine_company_logo do
  name 'Redmine Company Logo plugin'
  author 'Rick Barrette'
  description 'Shows the company logo in the header, uploaded in the plugin\'s settings; ' \
              'until one is uploaded, the WrenchInu logo'
  version '2026.12.0'
  url 'https://github.com/rickbarrette/redmine_company_logo'
  author_url 'https://barrettefabrication.com'
  requires_redmine version_or_higher: '6.0.0'

  settings default: RedmineCompanyLogo::DEFAULTS.dup, partial: 'settings/redmine_company_logo'
end

RedmineCompanyLogo.setup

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
  # The header's title (the site name, or the project and its parents) with the logo in front of it, linked to the
  # home page. Phones hide the whole title, logo included, as Redmine does.
  module HeaderPatch
    def page_header_title
      title = super
      logo = link_to(home_path, class: 'company-logo', title: Setting.app_title) do
        image_tag(RedmineCompanyLogo::Logo.url(self), alt: RedmineCompanyLogo::Logo.alt)
      end
      return logo unless RedmineCompanyLogo.show_title?

      logo + content_tag(:span, title, class: 'company-logo-title')
    rescue StandardError => e
      Rails.logger.warn("[redmine_company_logo] header: #{e.class}: #{e.message}")
      title || super
    end
  end
end

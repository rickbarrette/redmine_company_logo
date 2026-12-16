#The MIT License (MIT)
#
#Copyright (c) 2026 rick barrette
#
#Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
#The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
#THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

require 'open3'

module RedmineCompanyLogo
  # The logo: the WrenchInu one that comes with the plugin, or one uploaded in the plugin's settings. An uploaded
  # logo is turned into a PNG no bigger than MAX_WIDTH x MAX_HEIGHT (twice the size it's shown at, for sharp
  # screens) and kept in Redmine's files folder, which survives upgrades.
  module Logo
    MAX_WIDTH = 960
    MAX_HEIGHT = 160
    MAX_BYTES = 10.megabytes
    DEFAULT_IMAGE = 'wrenchinu.svg'.freeze
    DEFAULT_ALT = 'WrenchInu'.freeze

    class Invalid < StandardError; end

    def self.dir
      File.join(Attachment.storage_path, 'redmine_company_logo')
    end

    def self.file
      File.join(dir, 'logo.png')
    end

    def self.version
      RedmineCompanyLogo.settings['logo_version'].to_s
    end

    def self.custom?
      version.present? && File.file?(file)
    end

    # Where a page finds the logo. The uploaded one's URL carries its version, so browsers can keep it.
    def self.url(view)
      if custom?
        view.company_logo_path(v: version)
      else
        view.image_path("plugin_assets/redmine_company_logo/#{DEFAULT_IMAGE}")
      end
    end

    def self.alt
      custom? ? Setting.app_title.to_s : DEFAULT_ALT
    end

    # Keeps an uploaded picture as the logo. Returns its version (saved in the plugin's settings).
    def self.save(upload)
      raise Invalid, I18n.t(:error_company_logo_no_convert) unless Redmine::Thumbnail.convert_available?
      raise Invalid, I18n.t(:error_company_logo_too_big) if upload.size > MAX_BYTES

      FileUtils.mkdir_p(dir)
      tmp = File.join(dir, "upload_#{SecureRandom.hex(6)}.tmp")
      begin
        # Only the first frame, turned the right way up, shrunk (never enlarged) and made a PNG: anything that
        # isn't a picture fails here, and nothing but a PNG is ever served
        convert!("#{upload.path}[0]", '-auto-orient', '-strip', '-resize', "#{MAX_WIDTH}x#{MAX_HEIGHT}>",
                 "png:#{tmp}")
      rescue Invalid
        raise Invalid, I18n.t(:error_company_logo_not_image)
      end

      version = Digest::SHA256.file(tmp).hexdigest[0, 12]
      File.rename(tmp, file)
      version
    ensure
      FileUtils.rm_f(tmp) if tmp
    end

    # Back to the WrenchInu logo
    def self.remove
      FileUtils.rm_f(file)
    end

    def self.convert!(*args)
      out, status = Open3.capture2e(Redmine::Thumbnail::CONVERT_BIN, *args)
      raise Invalid, out unless status.success?

      out
    end
  end
end

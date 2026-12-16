# Redmine Company Logo

Shows the company's logo at the top of every Redmine page, in front of the site name (or the project), sign-in page
included. Until a logo is uploaded, the WrenchInu logo is shown.

## Setting it up

Administration › Plugins › Redmine Company Logo plugin › Configure:

- **Logo**: pick a picture (PNG, JPEG, WebP or GIF, up to 10 MB). It's saved straight away and shown on the
  header's colour. **Use the WrenchInu logo** removes it.
- **Show the name next to the logo**: turn it off when the logo already has the company name in it.

The logo is shown about 40 pixels tall. Uploads are shrunk to at most 960×160 pixels and saved as a PNG in Redmine's
files folder (`files/redmine_company_logo/logo.png`), so they survive upgrades. Making the PNG needs ImageMagick
(Redmine's thumbnail `convert`).

Phones hide the header's title, so they hide the logo too, as Redmine does.

## Tests

    bundle exec rake redmine:plugins:test NAME=redmine_company_logo

## License

MIT

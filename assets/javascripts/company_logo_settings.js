// The plugin's settings page: uploads a new logo (saved straight away, outside the settings form) or goes back to
// the WrenchInu one, and shows it on the header's colour.
(function () {
  'use strict';

  function csrfToken() {
    var meta = document.querySelector('meta[name="csrf-token"]');
    return meta ? meta.content : '';
  }

  document.addEventListener('DOMContentLoaded', function () {
    var root = document.querySelector('.company-logo-setting');
    if (!root) return;
    var labels = JSON.parse(root.getAttribute('data-labels') || '{}');
    var url = root.getAttribute('data-upload-url');
    var file = root.querySelector('.company-logo-file');
    var remove = root.querySelector('.company-logo-remove');
    var status = root.querySelector('.company-logo-status');
    var version = root.querySelector('.company-logo-version');
    var preview = root.querySelector('.company-logo-preview img');

    function show(body) {
      version.value = body.version || '';
      root.classList.toggle('company-logo-custom', !!body.custom);
      preview.src = body.url;
      // The header on this page still has the old one
      document.querySelectorAll('#header .company-logo img').forEach(function (img) { img.src = body.url; });
      status.textContent = '';
      status.className = 'company-logo-status';
    }

    function fail(errors) {
      status.textContent = errors.join(' ');
      status.className = 'company-logo-status flash error';
    }

    function send(method, form) {
      status.textContent = labels.uploading;
      status.className = 'company-logo-status';
      return fetch(url, {
        method: method,
        body: form,
        credentials: 'same-origin',
        headers: { 'X-CSRF-Token': csrfToken(), 'X-Requested-With': 'XMLHttpRequest', Accept: 'application/json' }
      }).then(function (r) {
        return r.json().catch(function () { return { errors: [labels.failed.replace('%{reason}', 'HTTP ' + r.status)] }; })
          .then(function (body) { if (r.ok) show(body); else fail(body.errors || ['HTTP ' + r.status]); });
      }).catch(function () { fail([labels.failed.replace('%{reason}', 'network')]); });
    }

    file.addEventListener('change', function () {
      if (!file.files.length) return;
      var form = new FormData();
      form.append('logo', file.files[0]);
      send('POST', form).then(function () { file.value = ''; });
    });
    remove.addEventListener('click', function () {
      if (window.confirm(labels.confirmRemove)) send('DELETE', null);
    });
  });
})();

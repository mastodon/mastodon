# frozen_string_literal: true

def render_static_page(action, dest:, **opts)
  html = ApplicationController.render(action, opts)
  File.write(dest, html)
end

namespace :assets do
  desc 'Generate static pages'
  task generate_static_pages: :environment do
    render_static_page 'errors/500', layout: 'error', dest: Rails.public_path.join('assets', '500.html')
    I18n.with_locale(I18n.default_locale) do
      render_static_page 'errors/offline', layout: false, dest: Rails.public_path.join('offline.html')
    end
  end
end

if Rake::Task.task_defined?('assets:precompile')
  Rake::Task['assets:precompile'].enhance do
    # Vite integration
    Vite.tasks.precompile

    Rake::Task['assets:generate_static_pages'].invoke
  end
end

if Rake::Task.task_defined?('assets:clobber')
  Rake::Task['assets:clobber'].enhance do
    # Vite integration
    Vite.tasks.clobber
  end
end

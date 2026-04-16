# frozen_string_literal: true

require 'sidekiq/testing'

# Run all Sidekiq jobs inline during Cucumber tests so that
# background processing completes synchronously within each step.
Sidekiq::Testing.inline!

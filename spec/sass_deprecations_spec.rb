# frozen_string_literal: true

require 'spec_helper'

# @see https://github.com/sass/sass-spec/blob/main/js-api-spec/deprecations.test.ts
RSpec.describe Sass do
  describe 'a warning' do
    it 'is not emitted when deprecation silenced without a list' do
      stdio = capture_stdio do
        described_class.compile_string(
          'a { $b: if(true, c, d); }',
          silence_deprecations: 'if-function'
        )
      end
      expect(stdio.err).to be_empty
    end

    it 'is not emitted when deprecation id silenced' do
      stdio = capture_stdio do
        described_class.compile_string(
          'a { $b: if(true, c, d); }',
          silence_deprecations: ['if-function']
        )
      end
      expect(stdio.err).to be_empty
    end

    it 'is emitted for an excluded fatal deprecation' do
      fn = double
      allow(fn).to receive(:call) { |_message, options|
        expect(options.deprecation_type).to eq('if-function')
      }

      described_class.compile_string(
        'a { $b: if(true, c, d); }',
        fatal_deprecations: {
          include: '1.105.0',
          exclude: 'if-function'
        },
        logger: {
          warn: fn
        }
      )

      expect(fn).to have_received(:call)
    end
  end

  describe 'an error' do
    it 'is thrown when deprecation id made fatal' do
      expect do
        described_class.compile_string(
          '@import "other"',
          fatal_deprecations: ['import']
        )
      end.to raise_sass_compile_error
    end

    it 'is thrown when version made fatal' do
      expect do
        described_class.compile_string(
          '@import "other"',
          fatal_deprecations: ['1.80.0']
        )
      end.to raise_sass_compile_error
    end
  end
end

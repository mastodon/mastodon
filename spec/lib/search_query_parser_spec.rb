# frozen_string_literal: true

require 'rails_helper'
require 'parslet/rig/rspec'

RSpec.describe SearchQueryParser do
  let(:parser) { described_class.new }

  context 'with term' do
    it 'consumes "hello"' do
      expect(parser.term).to parse('hello')
    end
  end

  context 'with prefix' do
    it 'consumes "foo:"' do
      expect(parser.prefix).to parse('foo:')
    end
  end

  context 'with operator' do
    it 'consumes positive and negative operators' do
      expect(parser.operator).to parse('+')
      expect(parser.operator).to parse('-')
    end
  end

  context 'with shortcode' do
    it 'consumes ":foo:"' do
      expect(parser.shortcode).to parse(':foo:')
    end
  end

  context 'with phrase' do
    it 'consumes "hello world"' do
      expect(parser.phrase).to parse('"hello world"')
    end
  end

  context 'with clause' do
    it 'consumes terms, prefixed terms and phrases, and incomplete input' do
      expect(parser.clause).to parse('foo')
      expect(parser.clause).to parse('-foo')
      expect(parser.clause).to parse('foo:bar')
      expect(parser.clause).to parse('-foo:bar')
      expect(parser.clause).to parse('foo:"hello world"')
      expect(parser.clause).to parse('-foo:"hello world"')
      expect(parser.clause).to parse('foo:')
      expect(parser.clause).to parse('"')
    end
  end

  context 'with query' do
    it 'consumes multiple clauses and incomplete quotes' do
      expect(parser.query).to parse('hello -world')
      expect(parser.query).to parse('foo "hello world"')
      expect(parser.query).to parse('foo:bar hello')
      expect(parser.query).to parse('"hello" world "')
      expect(parser.query).to parse('foo:bar bar: hello')
    end
  end
end

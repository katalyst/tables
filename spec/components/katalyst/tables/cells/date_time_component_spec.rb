# frozen_string_literal: true

require "rails_helper"

RSpec.describe Katalyst::Tables::Cells::DateTimeComponent do
  let(:table) { Katalyst::TableComponent.new(collection:) }
  let(:collection) { create_list(:resource, 1, count: 1) }
  let(:rendered) { render_inline(table) { |row| row.datetime(:created_at) } }
  let(:label) { rendered.at_css("thead th") }
  let(:data) { rendered.at_css("tbody td") }

  it "renders column header" do
    expect(label).to match_html(<<~HTML)
      <th data-cell-type="datetime">Created at</th>
    HTML
  end

  it "renders column data" do
    expect(data).to match_html(<<~HTML)
      <td data-cell-type="datetime" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}">Less than a minute ago</td>
    HTML
  end

  context "with html_options" do
    let(:rendered) { render_inline(table) { |row| row.datetime(:created_at, **Test::HTML_ATTRIBUTES) } }

    it "renders header with html_options" do
      expect(label).to match_html(<<~HTML)
        <th id="ID" data-cell-type="datetime" class="CLASS" style="style" data-foo="bar" aria-label="LABEL">Created at</th>
      HTML
    end

    it "renders data with html_options" do
      expect(data).to match_html(<<~HTML)
        <td id="ID" data-cell-type="datetime" class="CLASS" style="style" data-foo="bar" aria-label="LABEL" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}">Less than a minute ago</td>
      HTML
    end
  end

  context "when given a label" do
    let(:rendered) { render_inline(table) { |row| row.datetime(:created_at, label: "LABEL") } }

    it "renders header with label" do
      expect(label).to match_html(<<~HTML)
        <th data-cell-type="datetime">LABEL</th>
      HTML
    end

    it "renders data without label" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}">Less than a minute ago</td>
      HTML
    end
  end

  context "when given an empty label" do
    let(:rendered) { render_inline(table) { |row| row.datetime(:created_at, label: "") } }

    it "renders header with an empty label" do
      expect(label).to match_html(<<~HTML)
        <th data-cell-type="datetime"></th>
      HTML
    end
  end

  context "with nil data value" do
    let(:collection) { build_list(:resource, 1, created_at: nil) }

    it "renders data as empty" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime"></td>
      HTML
    end
  end

  context "when given a block" do
    let(:rendered) { render_inline(table) { |row| row.datetime(:created_at) { |cell| cell.tag.span(cell) } } }

    it "renders the default header" do
      expect(label).to match_html(<<~HTML)
        <th data-cell-type="datetime">Created at</th>
      HTML
    end

    it "renders the custom data" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}"><span>Less than a minute ago</span></td>
      HTML
    end
  end

  context "when given a block that uses value" do
    let(:rendered) do
      render_inline(table) do |row|
        row.datetime(:created_at) do |cell|
          cell.tag.span(I18n.l(cell.value, format: :short))
        end
      end
    end

    it "allows block to access value" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}"><span>#{I18n.l(collection.first.created_at.to_time, format: :short)}</span></td>
      HTML
    end
  end

  context "when not relative" do
    let(:rendered) { render_inline(table) { |row| row.datetime(:created_at, relative: false) } }

    it "renders column data" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime">#{I18n.l(collection.first.created_at.to_time, format: :default)}</td>
      HTML
    end
  end

  context "when future datetime" do
    let(:collection) { create_list(:resource, 1, created_at: 1.hour.from_now) }

    it "renders column data" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime" title="#{I18n.l(collection.first.created_at.to_time, format: :default)}">About 1 hour from now</td>
      HTML
    end
  end

  context "with a time zone" do
    let(:collection) do
      create_list(:resource, 1, count: 1, created_at: Time.new(2026, 12, 4, 10, 30, 0, "+11:00"))
    end

    let(:rendered) do
      render_inline(table) { |row| row.datetime(:created_at, relative: false, format: "%d/%m/%Y %H:%M %Z") }
    end

    around do |example|
      Time.use_zone("Adelaide") { example.run }
    end

    it "preserves the time zone code" do
      expect(data).to match_html(<<~HTML)
        <td data-cell-type="datetime">04/12/2026 10:00 ACDT</td>
      HTML
    end
  end
end

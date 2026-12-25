require "test_helper"

class GradeSpecificationHeadersTest < ActionView::TestCase
  test "a grade property labels its method, unit and value" do
    show_specification(table(%w[Property Method Unit Value], [ "Softening point", "Test A", "°C", "90–100" ]))

    assert_select "#specification thead th[scope=col]", count: 4
    assert_select "tbody th[scope=row]", text: "Softening point", count: 1
    assert_equal [ "Test A", "°C", "90–100" ], css_select("tbody td").map(&:text)
    assert_select "td.gs-value", text: "90–100"
    assert_select ".gs-spec-note", text: "Reference only"
  end

  test "oil type and property both identify an RPO result" do
    show_specification(table([ "RPO Type", "Property", "Unit", "Value" ], [ "Sample", "Flash point", "°C", "≥200" ]))

    assert_equal [ "Sample", "Flash point" ], css_select("tbody th[scope=row]").map(&:text)
    assert_equal [ "°C", "≥200" ], css_select("tbody td").map(&:text)
  end

  test "a wax grade code identifies the row without promoting its measurements" do
    show_specification(table([ "Code", "Oil content", "Melting point" ], [ "W1", "1", "60–62" ]))

    assert_select "tbody th[scope=row]", text: "W1", count: 1
    assert_select "tbody td", count: 2
  end

  test "different or incomplete table layouts keep their cells" do
    show_specification(table(%w[Property Unit Value], [ "Incomplete", "s" ]) +
      "<table><tr><td>Other</td><td>Text</td></tr></table>")

    assert_select "tbody th", count: 0
    assert_select "tbody td", count: 4
  end

  test "custom layouts and merged cells are not assigned inferred headers" do
    merged = table(%w[Grade Unit Value], [ "Example", "s", "10" ]).sub("<td>", '<td rowspan="2">')
    show_specification(merged + table(%w[Before After], %w[10 20]))

    assert_select "[scope]", count: 0
    assert_select "tbody td", count: 5
  end

  test "multiple tables keep separate units and original column order" do
    show_specification(table([ "MC Designation", "Viscosity" ], [ "Sample A", "12" ]) +
      table(%w[Grade Unit Value], [ "Sample B", "s", "40" ]))

    assert_equal [ "Sample A", "Sample B" ], css_select("th[scope=row]").map(&:text)
    assert_equal [ "12", "s", "40" ], css_select("tbody td").map(&:text)
    assert_select "thead th[scope=col]", count: 5
  end

  test "text, links and comparisons survive normal content filtering" do
    show_specification('<p scope="row" onclick="bad()">A &amp; B <a href="/contact">Ask</a></p>' +
      table(%w[Characteristic Unit Value], [ "Sieve", "%", "&lt;1" ]))

    assert_select "p[onclick], p[scope]", count: 0
    assert_select 'p a[href="/contact"]', text: "Ask"
    assert_select "tbody th[scope=row]", text: "Sieve"
    assert_select "td.gs-value", text: "<1"
  end

  test "the grade renderer preserves the same content as the shared filter" do
    source = '<h3>Grade &amp; test</h3><p><strong>Example</strong> <a href="/contact">Ask</a></p>' +
      table(%w[Property Unit Value], [ "Temperature", "°C", "60–62" ])
    output = Nokogiri::HTML5.fragment(view.grade_specification_html(source))
    output.css("th").remove_attr("scope")
    output.css("tbody th").each { |cell| cell.name = "td" }

    assert_equal Nokogiri::HTML5.fragment(view.send(:safe_content_html, source)).to_html, output.to_html
  end

  private

  def show_specification(content)
    grade = Grade.new
    grade.define_singleton_method(:specifications) { [ Specification.new(content: content) ] }
    render partial: "shared/grade_specifications", locals: { grade: grade }
  end

  def table(headings, values)
    <<~HTML
      <div class="gs-spec">
        <div class="gs-spec-table-wrap">
          <table>
            <thead><tr><th>#{headings.join("</th><th>")}</th></tr></thead>
            <tbody><tr><td>#{values[0...-1].join("</td><td>")}</td><td class="gs-value">#{values.last}</td></tr></tbody>
          </table>
        </div>
        <p class="gs-spec-note">Reference only</p>
      </div>
    HTML
  end
end

require "test_helper"

class HomeReportsTest < ActionView::TestCase
  test "both card layouts distinguish archived reports without promising a weekly update" do
    @reports = [ report("wax-archive"), report("oil-archive"), report("current-report") ]
    render partial: "home/report"

    assert_select ".reports-header", count: 1
    assert_no_match(/latest market insights|weekly report|bitumen market/i, rendered)
    assert_select ".featured-report .report-category", text: "Archived report"
    assert_select ".report-item-top span", text: "Archived report", count: 1
    assert_select ".report-item-top span", text: "Market report", count: 1
    assert_select 'time[datetime="2023-08"]', text: "Aug 2023", count: 2
    assert_select 'time[datetime="2023-08-14"]', text: "Aug 14, 2023"
    @reports.each do |post|
      assert_select "a.report-read-link[href='/posts/#{post.slug}']", count: 1 do |links|
        assert_includes links.first["aria-label"], post.title
      end
    end
  end

  test "a regular report can be featured without an archive label" do
    @reports = [ report("archive-review") ]
    render partial: "home/report"

    assert_select ".featured-report .report-category", text: "Market report"
    assert_select '.featured-report time[datetime="2023-08-14"]'
    assert_select ".report-item", count: 0
  end

  private

  def report(slug)
    post = Post.new(title: "Oil & wax — #{slug}", slug: slug, post_type: "Reports")
    post.define_singleton_method(:publication_date) { Date.new(2023, 8, 14) }
    post
  end
end

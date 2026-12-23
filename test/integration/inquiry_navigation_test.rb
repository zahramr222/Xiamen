require "test_helper"

class InquiryNavigationTest < ActionDispatch::IntegrationTest
  [ "/products", "/products/bitumen" ].each do |path|
    test "#{path} distinguishes a product inquiry from a general question" do
      get path
      assert_response :success
      assert_select "main section.grade-inquiry", count: 1 do |sections|
        assert_select "a.grade-inquiry-button[href='/inquiry']", text: "Send a product inquiry", count: 1
        assert_select "p a[href='/contact']", text: "contact us", count: 1
        assert_select "form", count: 0
        assert_no_match(/form below|within 12 hours/i, sections.first.text)
      end
    end
  end
end

require "test_helper"

class StageTest < ActionDispatch::IntegrationTest
  test "a logged-out visitor sees the app in a phone frame with a QR code" do
    get stage_path

    assert_response :success
    assert_select "iframe.device-frame__app"
    assert_select ".stage__qr svg"
  end
end

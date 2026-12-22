require "test_helper"

class DirectUploadsTest < ActionDispatch::IntegrationTest
  test "anonymous visitors can't request a direct upload" do
    assert_no_difference("ActiveStorage::Blob.count") do
      post "/rails/active_storage/direct_uploads",
          params: { blob: { filename: "x.jpg", byte_size: 10, checksum: "abc", content_type: "image/jpeg" } }
    end

    assert_response :not_found
  end
end

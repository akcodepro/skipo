require "test_helper"

class NavigationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(
      display_name: "Alex",
      email: "alex@example.com",
      password: "password123"
    )
  end

  test "visitors see the landing page without the tab bar" do
    get root_path
    assert_response :success
    assert_select "nav.liquid-navbar", count: 0
  end

  test "logged-in users land on Train with the tab bar" do
    sign_in @user
    get root_path
    assert_response :success
    assert_select ".liquid-navbar__link--active", text: "Train"
  end

  test "visitors see the install hint on the landing page" do
    get root_path

    assert_select "[data-controller='install sheet'] button", text: /Best as an app/
  end

  test "logged-in users see the Install button in the header" do
    sign_in @user
    get new_workout_path

    assert_select ".app-header__install", text: "Install"
  end
end

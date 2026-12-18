require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user, email: "admin@example.com", password: "correct-password")
  end

  test "redirects to sign in without a session" do
    get admin_root_path

    assert_redirected_to new_user_session_path
  end

  test "rejects a wrong password" do
    post user_session_path, params: { user: { email: @user.email, password: "wrong-password" } }

    assert_select "form[action=?]", user_session_path

    get admin_root_path
    assert_redirected_to new_user_session_path
  end

  test "signs in and out" do
    post user_session_path, params: { user: { email: @user.email, password: "correct-password" } }
    get admin_root_path
    assert_response :success

    delete destroy_user_session_path
    get admin_root_path
    assert_redirected_to new_user_session_path
  end

  # Pages, menu items, media, people, roles and signups are absent: their admin scopes come from the
  # site and musical rows that exist when the admin loads, so they depend on the test order.
  test "renders the index pages" do
    sign_in @user

    [admin_users_path, admin_sites_path, admin_galleries_path, admin_burm_musicals_path, admin_burm_songs_path].each do |path|
      get path

      assert_response :success, path
    end
  end

  test "filters musicals by title" do
    sign_in @user
    create(:burm_musical, title: "Cabaret")
    create(:burm_musical, title: "Hamilton")

    get admin_burm_musicals_path, params: { q: { title_cont: "Caba" } }

    assert_response :success
    assert_select "tbody td", text: "Cabaret"
    assert_select "tbody td", text: "Hamilton", count: 0
  end
end

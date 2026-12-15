require "rails_helper"

RSpec.describe "認証", type: :request do
  let(:user) { create(:user, email: "taro@example.com", password: "password") }

  it "トップページは未ログインでも表示できる" do
    get root_path
    expect(response).to have_http_status(:ok)
  end

  it "未ログインでイベント作成画面を開くとログイン画面へ移動する" do
    get new_event_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "ログインするとイベント一覧へ移動する" do
    post user_session_path, params: { user: { email: user.email, password: "password" } }
    expect(response).to redirect_to(events_path)
  end

  it "パスワードが違うとログインできない" do
    post user_session_path, params: { user: { email: user.email, password: "wrong" } }
    get new_event_path
    expect(response).to redirect_to(new_user_session_path)
  end
end

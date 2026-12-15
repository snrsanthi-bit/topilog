require "rails_helper"

RSpec.describe "共有URL", type: :request do
  let(:event) { create(:event, title: "Rails勉強会") }

  it "未ログインでも共有URLからイベントを閲覧できる" do
    create(:message, event: event, speaker_name: "山田", content: "ルーティングの話をしました")

    get shared_event_path(event.share_token)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Rails勉強会")
    expect(response.body).to include("ルーティングの話をしました")
  end

  it "存在しない共有トークンでは閲覧できない" do
    expect_not_found { get shared_event_path("not-exist-token") }
  end

  # 共有URLから話題を閲覧できるようにするテストは #76 で追加する
end

require "rails_helper"

RSpec.describe "イベント", type: :request do
  let(:user) { create(:user) }

  describe "一覧" do
    it "未ログインでも表示できる" do
      create(:event, title: "Rails勉強会")
      get events_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Rails勉強会")
    end
  end

  describe "作成" do
    before { sign_in user }

    it "タイトルを入力すると作成され、編集画面へ移動する" do
      expect {
        post events_path, params: { event: { title: "アウトプット会" } }
      }.to change(user.events, :count).by(1)

      expect(response).to redirect_to(edit_event_path(user.events.last))
    end

    it "タイトルが空だと作成されない" do
      expect {
        post events_path, params: { event: { title: "" } }
      }.not_to change(Event, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "編集・削除の権限" do
    let(:other_event) { create(:event) }

    before { sign_in user }

    it "他人のイベントの編集画面は開けない" do
      expect_not_found { get edit_event_path(other_event) }
    end

    it "他人のイベントは削除できない" do
      other_event
      expect_not_found { delete event_path(other_event) }
      expect(Event.exists?(other_event.id)).to be true
    end
  end
end

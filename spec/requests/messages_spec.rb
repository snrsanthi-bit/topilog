require "rails_helper"

RSpec.describe "ログ取り込み", type: :request do
  let(:user) { create(:user) }
  let(:event) { create(:event, user: user) }

  let(:valid_log) do
    <<~LOG
      山田 — 2026/06/23 20:00
      Railsのルーティングで詰まりました
      resourcesのネストが分からない
      佐藤 — 昨日 21:15
      ネストは2階層までがおすすめです
      鈴木 — 20:30
      今日の学び：テストは大事
    LOG
  end

  def import(log_text, to: event)
    post event_messages_path(to), params: { log_text: log_text }
  end

  context "ログインしているとき" do
    before { sign_in user }

    # 「昨日」「時刻のみ」は取り込んだ時刻を基準に解釈されるため、時刻を固定する
    around do |example|
      travel_to(Time.zone.local(2026, 6, 24, 21, 0)) { example.run }
    end

    it "Discordログを発言ごとに保存する" do
      expect { import(valid_log) }.to change(event.messages, :count).by(3)
      expect(response).to redirect_to(event_path(event))

      messages = event.messages.order(:posted_at)
      expect(messages.map(&:speaker_name)).to eq %w[山田 佐藤 鈴木]
      expect(messages.first.content).to eq "Railsのルーティングで詰まりました\nresourcesのネストが分からない"
    end

    it "日付つき・昨日・時刻のみの日時を解釈する" do
      import(valid_log)

      posted_at = event.messages.pluck(:speaker_name, :posted_at).to_h
      expect(posted_at["山田"]).to eq Time.zone.local(2026, 6, 23, 20, 0)
      expect(posted_at["佐藤"]).to eq Time.zone.local(2026, 6, 23, 21, 15)
      expect(posted_at["鈴木"]).to eq Time.zone.local(2026, 6, 24, 20, 30)
    end

    it "登録済みの話題に関連する発言を紐付ける（大文字・小文字を区別しない）" do
      topic = create(:topic, event: event, name: "rails")

      import(valid_log)

      expect(topic.messages.pluck(:speaker_name)).to eq ["山田"]
    end

    it "Discordログ形式でなければ保存せず、メッセージを表示する" do
      expect { import("ただのテキストです") }.not_to change(Message, :count)

      expect(response).to redirect_to(event_path(event))
      expect(flash[:alert]).to eq "Discordログ形式で入力してください"
    end

    it "他人のイベントには取り込めない" do
      other_event = create(:event)

      expect_not_found { import(valid_log, to: other_event) }
      expect(other_event.messages.count).to eq 0
    end

    # ---- 現状のバグ。直したら pending を外す ----

    it "途中に不正な日時があるとき、それより前の発言も保存しない" do
      pending "#75 取り込みをトランザクション化する"

      log = <<~LOG
        山田 — 2026/06/23 20:00
        こんばんは
        田中 — 2026/06/23 夜
        よろしくお願いします
      LOG

      import(log)
      expect(event.messages.count).to eq 0
    end

    it "本文が空の発言があってもエラー画面にならない" do
      pending "#75 空本文の扱いを決める"

      log = <<~LOG
        山田 — 20:00
        佐藤 — 20:01
        こんばんは
      LOG

      expect { import(log) }.not_to raise_error
      expect(response).to redirect_to(event_path(event))
    end

    it "同じログを2回取り込んでも重複しない" do
      pending "#75 重複取り込みを防ぐ"

      import(valid_log)
      import(valid_log)
      expect(event.messages.count).to eq 3
    end
  end

  context "日本時間の早朝に取り込んだとき" do
    before { sign_in user }

    it "時刻のみの発言を日本時間の当日として扱う" do
      pending "#74 タイムゾーンを日本時間にする（現状はUTCのため前日になる）"

      travel_to(Time.new(2026, 6, 24, 8, 0, 0, "+09:00")) do
        import("山田 — 07:30\nおはようございます")
      end

      expect(event.messages.last.posted_at).to eq Time.new(2026, 6, 24, 7, 30, 0, "+09:00")
    end
  end

  context "ログインしていないとき" do
    it "ログイン画面へ移動し、保存しない" do
      expect { import(valid_log) }.not_to change(Message, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end
end

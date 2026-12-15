# 見つからないレコードへのアクセスを確認するヘルパー。
#
# config.action_dispatch.show_exceptions の設定によって、
# 「例外がそのまま上がる」か「404が返る」かが変わる。
# Railsのバージョンアップで設定が変わってもテストが壊れないよう、どちらも許容する。
module NotFoundHelper
  def expect_not_found
    yield
    expect(response).to have_http_status(:not_found)
  rescue ActiveRecord::RecordNotFound
    # 例外として上がった場合も「見つからない」扱いで合格
  end
end

RSpec.configure do |config|
  config.include NotFoundHelper, type: :request
end

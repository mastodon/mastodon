# frozen_string_literal: true

# [채팅] 채팅방 이름
# 마스토돈 "대화(conversations)" 테이블에 방 이름 칸을 추가한다.
# 대화는 참가자 모두가 공유하는 단위이므로, 여기에 저장하면 모든 참가자에게 같은 이름이 보인다.
class AddNameToConversations < ActiveRecord::Migration[8.1]
  def change
    add_column :conversations, :name, :string, null: true
  end
end

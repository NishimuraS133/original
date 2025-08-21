class Tweet < ApplicationRecord
    belongs_to :user

    has_many :likes, dependent: :destroy
    has_many :liked_users, through: :likes, source: :user
    has_many :comments, dependent: :destroy
    has_one_attached :image

    #tweetsテーブルから中間テーブルに対する関連付け
    has_many :tweet_tag_relations, dependent: :destroy
    #tweetsテーブルから中間テーブルを介してTagsテーブルへの関連付け
    has_many :tags, through: :tweet_tag_relations

    geocoded_by :name   # ← 店名で検索する
    after_validation :geocode, if: -> {
    name.present? && (will_save_change_to_name? || lat.blank? || lng.blank?)
    }
    geocoded_by :address, latitude: :lat, longitude: :lng
end
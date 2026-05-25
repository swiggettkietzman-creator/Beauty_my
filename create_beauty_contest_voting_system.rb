# frozen_string_literal: true

class CreateBeautyContestVotingSystem < ActiveRecord::Migration[7.1]
  def change
    create_table :contests, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.string :name, null: false, comment: "比赛名称"
      t.integer :year, null: false, comment: "比赛年份"
      t.string :status, null: false, default: "draft", comment: "比赛状态"
      t.integer :candidates_per_page, null: false, default: 20, comment: "每页候选人数"
      t.integer :total_candidates, null: false, default: 100, comment: "候选人总数"

      t.timestamps
    end

    add_index :contests, :year, unique: true
    add_index :contests, :status

    create_table :voters, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.string :username, null: false, limit: 20, comment: "用户名"
      t.string :phone_number, null: false, limit: 16, comment: "香港手机号"
      t.string :gender, null: false, limit: 10, comment: "性别"
      t.integer :year_of_birth, null: false, comment: "出生年份"
      t.string :password_digest, null: false, comment: "密码摘要"

      t.timestamps
    end

    add_index :voters, :username, unique: true
    add_index :voters, :phone_number, unique: true

    create_table :phone_verifications, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.string :phone_number, null: false, limit: 16, comment: "接收验证码的手机号"
      t.string :purpose, null: false, default: "signup", limit: 20, comment: "验证码用途"
      t.string :code_digest, null: false, comment: "验证码摘要"
      t.datetime :last_sent_at, null: false, comment: "最近发送时间"
      t.datetime :expires_at, null: false, comment: "过期时间"
      t.datetime :verified_at, comment: "验证成功时间"
      t.datetime :consumed_at, comment: "消费时间"
      t.integer :attempts_count, null: false, default: 0, comment: "尝试次数"

      t.timestamps
    end

    add_index :phone_verifications,
              [:phone_number, :purpose, :created_at],
              name: "idx_phone_verifications_lookup"

    add_index :phone_verifications,
              [:phone_number, :purpose, :consumed_at],
              name: "idx_phone_verifications_unconsumed"

    create_table :candidates, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.references :contest, null: false, foreign_key: true
      t.integer :display_order, null: false, comment: "展示顺序"
      t.string :name, null: false, limit: 200, comment: "候选人姓名"
      t.integer :age, null: false, comment: "年龄"
      t.text :video_url, null: false, comment: "视频链接"
      t.text :introduction_html, null: false, comment: "富文本介绍"
      t.integer :votes_count, null: false, default: 0, comment: "票数缓存"

      t.timestamps
    end

    add_index :candidates,
              [:contest_id, :display_order],
              unique: true,
              name: "idx_candidates_on_contest_id_and_display_order"

    add_index :candidates, [:contest_id, :id]
    add_index :candidates, :votes_count

    create_table :candidate_pictures, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.references :candidate, null: false, foreign_key: true
      t.integer :position, null: false, comment: "图片位置"
      t.text :image_url, null: false, comment: "原图地址"
      t.text :thumbnail_url, comment: "缩略图地址"

      t.timestamps
    end

    add_index :candidate_pictures,
              [:candidate_id, :position],
              unique: true,
              name: "idx_candidate_pictures_on_candidate_id_and_position"

    create_table :votes, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci" do |t|
      t.references :contest, null: false, foreign_key: true
      t.references :voter, null: false, foreign_key: true
      t.references :candidate, null: false, foreign_key: true

      t.timestamps
    end

    add_index :votes,
              [:contest_id, :voter_id],
              unique: true,
              name: "idx_votes_one_vote_per_voter_per_contest"

    add_index :votes, [:candidate_id, :created_at]

    add_index :votes,
              [:voter_id, :contest_id, :candidate_id],
              name: "idx_votes_voter_contest_candidate"
  end
end

# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_15_140000) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "attempts", force: :cascade do |t|
    t.integer "study_session_id", null: false
    t.integer "question_id", null: false
    t.string "chosen", null: false
    t.boolean "correct", null: false
    t.boolean "unsure", default: false, null: false
    t.integer "seconds"
    t.string "content_version", null: false
    t.datetime "answered_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "confidence"
    t.index ["question_id", "answered_at"], name: "index_attempts_on_question_id_and_answered_at"
    t.index ["question_id", "study_session_id"], name: "index_attempts_on_question_id_and_study_session_id", unique: true
    t.index ["question_id"], name: "index_attempts_on_question_id"
    t.index ["study_session_id"], name: "index_attempts_on_study_session_id"
  end

  create_table "card_review_cancellations", force: :cascade do |t|
    t.integer "card_review_id", null: false
    t.datetime "cancelled_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_review_id"], name: "index_card_review_cancellations_on_card_review_id", unique: true
  end

  create_table "card_reviews", force: :cascade do |t|
    t.integer "study_session_id", null: false
    t.integer "card_id", null: false
    t.string "result", null: false
    t.datetime "reviewed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id", "reviewed_at"], name: "index_card_reviews_on_card_id_and_reviewed_at"
    t.index ["card_id"], name: "index_card_reviews_on_card_id"
    t.index ["study_session_id"], name: "index_card_reviews_on_study_session_id"
  end

  create_table "cards", force: :cascade do |t|
    t.string "key", null: false
    t.integer "chapter_number"
    t.integer "slot_number"
    t.integer "position", null: false
    t.text "front", null: false
    t.text "back", null: false
    t.json "question_keys", default: [], null: false
    t.boolean "active", default: true, null: false
    t.string "content_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_cards_on_key", unique: true
  end

  create_table "chapters", force: :cascade do |t|
    t.integer "number", null: false
    t.string "name", null: false
    t.json "slot_numbers", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "field", default: "teaching", null: false
    t.index ["number"], name: "index_chapters_on_number", unique: true
  end

  create_table "content_packs", force: :cascade do |t|
    t.string "version", null: false
    t.string "sha256", null: false
    t.json "counts", default: {}, null: false
    t.datetime "imported_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "essay_drafts", force: :cascade do |t|
    t.integer "study_session_id", null: false
    t.integer "number", null: false
    t.string "theme", default: "", null: false
    t.text "body", default: "", null: false
    t.datetime "saved_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["study_session_id"], name: "index_essay_drafts_on_study_session_id"
  end

  create_table "exam_answers", force: :cascade do |t|
    t.integer "study_session_id", null: false
    t.integer "question_id", null: false
    t.string "chosen", null: false
    t.datetime "answered_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "confidence"
    t.index ["question_id"], name: "index_exam_answers_on_question_id"
    t.index ["study_session_id"], name: "index_exam_answers_on_study_session_id"
  end

  create_table "feedbacks", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "category", null: false
    t.json "answers", default: {}, null: false
    t.json "timeline", default: [], null: false
    t.integer "question_id"
    t.string "reproducibility"
    t.string "version"
    t.datetime "created_at", null: false
    t.index ["question_id"], name: "index_feedbacks_on_question_id"
    t.index ["user_id"], name: "index_feedbacks_on_user_id"
  end

  create_table "notes", force: :cascade do |t|
    t.string "key", null: false
    t.string "title", null: false
    t.integer "chapter_number"
    t.text "body", null: false
    t.boolean "active", default: true, null: false
    t.string "content_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_notes_on_key", unique: true
  end

  create_table "page_visits", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "path", null: false
    t.string "frame"
    t.datetime "visited_at", null: false
    t.index ["user_id", "visited_at"], name: "index_page_visits_on_user_id_and_visited_at"
    t.index ["user_id"], name: "index_page_visits_on_user_id"
    t.index ["visited_at"], name: "index_page_visits_on_visited_at"
  end

  create_table "pass_estimates", force: :cascade do |t|
    t.datetime "computed_at", null: false
    t.float "probability", null: false
    t.float "expected_score", null: false
    t.json "by_slot", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_pass_estimates_on_user_id"
  end

  create_table "passkeys", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "external_id", null: false
    t.text "public_key", null: false
    t.integer "sign_count", default: 0, null: false
    t.string "name", default: "", null: false
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_passkeys_on_external_id", unique: true
    t.index ["user_id"], name: "index_passkeys_on_user_id"
  end

  create_table "questions", force: :cascade do |t|
    t.string "key", null: false
    t.string "source", null: false
    t.integer "chapter_number"
    t.json "slot_numbers", default: [], null: false
    t.integer "position", null: false
    t.text "stem", null: false
    t.json "choices", default: {}, null: false
    t.string "answer", null: false
    t.text "explanation"
    t.json "tags", default: [], null: false
    t.boolean "active", default: true, null: false
    t.string "content_version", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_questions_on_key", unique: true
    t.index ["source", "position"], name: "index_questions_on_source_and_position"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "verified_at"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "slots", force: :cascade do |t|
    t.integer "number", null: false
    t.string "name", null: false
    t.json "chapter_numbers", default: [], null: false
    t.float "prior", default: 0.5, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["number"], name: "index_slots_on_number", unique: true
  end

  create_table "study_session_ends", force: :cascade do |t|
    t.integer "study_session_id", null: false
    t.datetime "ended_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["study_session_id"], name: "index_study_session_ends_on_study_session_id", unique: true
  end

  create_table "study_sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "kind", null: false
    t.json "question_keys", default: [], null: false
    t.integer "time_limit_minutes"
    t.datetime "started_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "card_keys", default: [], null: false
    t.index ["user_id"], name: "index_study_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "webauthn_id"
    t.string "course", default: "balanced", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["webauthn_id"], name: "index_users_on_webauthn_id", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "attempts", "questions"
  add_foreign_key "attempts", "study_sessions"
  add_foreign_key "card_review_cancellations", "card_reviews"
  add_foreign_key "card_reviews", "cards"
  add_foreign_key "card_reviews", "study_sessions"
  add_foreign_key "essay_drafts", "study_sessions"
  add_foreign_key "exam_answers", "questions"
  add_foreign_key "exam_answers", "study_sessions"
  add_foreign_key "feedbacks", "questions"
  add_foreign_key "feedbacks", "users"
  add_foreign_key "page_visits", "users"
  add_foreign_key "pass_estimates", "users"
  add_foreign_key "passkeys", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "study_session_ends", "study_sessions"
  add_foreign_key "study_sessions", "users"
end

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

ActiveRecord::Schema[8.1].define(version: 2026_10_24_100000) do
  create_table "alternatives", force: :cascade do |t|
    t.integer "question_id", null: false
    t.text "body"
    t.integer "number", null: false
    t.boolean "correct", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image"
    t.index ["question_id", "number"], name: "index_alternatives_on_question_id_and_number", unique: true
    t.index ["question_id"], name: "index_alternatives_on_question_id"
  end

  create_table "questions", force: :cascade do |t|
    t.text "body", null: false
    t.string "state"
    t.integer "number", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image"
    t.index ["number", "state"], name: "index_questions_on_number_and_state", unique: true
  end

  add_foreign_key "alternatives", "questions"
end

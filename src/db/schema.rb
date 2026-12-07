# This file is the authoritative schema; change it through migrations.

ActiveRecord::Schema[8.1].define(version: 2026_12_07_000000) do
  create_table "crafts", force: :cascade do |t|
    t.string "title", limit: 80, null: false
    t.text "input", null: false
    t.text "pipeline", null: false
    t.text "output", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "version", default: 1, null: false
    t.index ["created_at"], name: "index_crafts_on_created_at"
    t.index ["title", "version"], name: "index_crafts_on_title_and_version", unique: true
  end
end

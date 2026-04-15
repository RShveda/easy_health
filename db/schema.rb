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

ActiveRecord::Schema[8.1].define(version: 2026_04_15_204129) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_trgm"

  create_table "conditions", force: :cascade do |t|
    t.boolean "active", default: false, null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "diagnosis", null: false
    t.bigint "member_id", null: false
    t.datetime "updated_at", null: false
    t.index ["member_id"], name: "index_conditions_on_member_id"
  end

  create_table "import_errors", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "error_message", null: false
    t.string "field_name", null: false
    t.integer "row_number", null: false
    t.datetime "updated_at", null: false
    t.bigint "uploaded_file_id", null: false
    t.index ["uploaded_file_id"], name: "index_import_errors_on_uploaded_file_id"
  end

  create_table "medications", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "dosage"
    t.string "frequency"
    t.string "medication", null: false
    t.bigint "member_id", null: false
    t.string "route"
    t.datetime "updated_at", null: false
    t.index ["member_id"], name: "index_medications_on_member_id"
  end

  create_table "members", force: :cascade do |t|
    t.string "address_1", null: false
    t.string "address_2"
    t.string "city", null: false
    t.datetime "created_at", null: false
    t.date "date_of_birth", null: false
    t.string "email"
    t.string "first_name", null: false
    t.string "gender", null: false
    t.string "language"
    t.string "last_name", null: false
    t.string "member_id", null: false
    t.string "phone", null: false
    t.string "state", null: false
    t.datetime "updated_at", null: false
    t.string "zip", null: false
    t.index ["first_name", "last_name", "date_of_birth", "gender"], name: "index_members_on_natural_key"
    t.index ["first_name"], name: "index_members_on_first_name", opclass: :gin_trgm_ops, using: :gin
    t.index ["last_name"], name: "index_members_on_last_name", opclass: :gin_trgm_ops, using: :gin
    t.index ["member_id"], name: "index_members_on_member_id", unique: true
  end

  create_table "uploaded_files", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "error_message"
    t.string "file_name", null: false
    t.integer "file_type", null: false
    t.integer "last_processed_row"
    t.integer "status", default: 0, null: false
    t.integer "total_rows"
    t.datetime "updated_at", null: false
    t.datetime "uploaded_at", null: false
  end

  add_foreign_key "conditions", "members"
  add_foreign_key "import_errors", "uploaded_files"
  add_foreign_key "medications", "members"
end

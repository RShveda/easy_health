class CreateImportErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :import_errors do |t|
      t.references :uploaded_file, null: false, foreign_key: true
      t.integer :row_number, null: false
      t.string :field_name, null: false
      t.string :error_message, null: false

      t.timestamps
    end
  end
end

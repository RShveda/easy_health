class CreateCoreTables < ActiveRecord::Migration[8.0]
  def change
    enable_extension 'pg_trgm'

    create_table :members do |t|
      t.string :member_id, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.date :date_of_birth, null: false
      t.string :gender, null: false
      t.string :language
      t.string :phone, null: false
      t.string :address_1, null: false
      t.string :address_2
      t.string :city, null: false
      t.string :state, null: false
      t.string :zip, null: false
      t.string :email

      t.timestamps
    end

    add_index :members, :member_id, unique: true
    add_index :members, :first_name, using: :gin, opclass: :gin_trgm_ops
    add_index :members, :last_name, using: :gin, opclass: :gin_trgm_ops
    add_index :members, %i[first_name last_name date_of_birth gender], name: 'index_members_on_natural_key'

    create_table :conditions do |t|
      t.references :member, null: false, foreign_key: true
      t.string :diagnosis, null: false
      t.string :code, null: false
      t.boolean :active, default: false, null: false

      t.timestamps
    end

    create_table :medications do |t|
      t.references :member, null: false, foreign_key: true
      t.string :medication, null: false
      t.string :code, null: false
      t.string :dosage
      t.string :route
      t.string :frequency

      t.timestamps
    end

    create_table :uploaded_files do |t|
      t.string :file_name, null: false
      t.integer :file_type, null: false
      t.integer :status, null: false, default: 0
      t.integer :total_rows
      t.integer :last_processed_row
      t.text :error_message
      t.datetime :uploaded_at, null: false

      t.timestamps
    end
  end
end

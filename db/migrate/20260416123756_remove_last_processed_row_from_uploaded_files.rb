class RemoveLastProcessedRowFromUploadedFiles < ActiveRecord::Migration[8.1]
  def change
    remove_column :uploaded_files, :last_processed_row, :integer
  end
end

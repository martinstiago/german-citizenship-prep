class AddImagesAndConstraintsToCatalog < ActiveRecord::Migration[8.1]
  def change
    add_column :questions, :image, :string
    add_column :alternatives, :image, :string
    change_column_null :alternatives, :number, false
    add_index :alternatives, [:question_id, :number], unique: true
  end
end

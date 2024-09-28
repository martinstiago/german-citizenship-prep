class CreateAlternatives < ActiveRecord::Migration[8.0]
  def change
    create_table :alternatives do |t|
      t.references :question, null: false, foreign_key: true
      t.text :body
      t.integer :number, null: false
      t.boolean :correct, null: false

      t.timestamps
    end
  end
end

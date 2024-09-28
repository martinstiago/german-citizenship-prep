class CreateQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :questions do |t|
      t.text :body, null: false
      t.string :state
      t.integer :number, null: false

      t.timestamps
    end

    add_index :questions, [:number, :state], unique: true
  end
end

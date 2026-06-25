class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :wallet, null: false, foreign_key: true
      t.integer :amount_cents, null: false
      t.string :transaction_type, null: false
      t.date :occurred_on, null: false
      t.text :note

      t.timestamps
    end
  end
end

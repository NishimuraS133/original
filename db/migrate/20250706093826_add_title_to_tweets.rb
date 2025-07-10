class AddTitleToTweets < ActiveRecord::Migration[7.1]
  def change
    add_column :tweets, :name, :string
    
    add_column :tweets, :capasity, :integer

    add_column :tweets, :address, :string
   
    add_column :tweets, :money, :string
  end
end

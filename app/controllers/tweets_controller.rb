class TweetsController < ApplicationController
  before_action :authenticate_user!,except: [:index, :show]
  def index
    @tweets = Tweet.all
    search = params[:search]
    @selected_tags = [] 
    #ワード検索
    if params[:search] .present?
      @tweets = Tweet.where("name LIKE ? ",'%' + params[:search] + '%')
      @tweets = @tweets.page(params[:page]).per(3)
    end
    #タグ検索
    if params[:tag_ids].present?
      tag_ids = params[:tag_ids].select { |id| id.present? }
      @selected_tags = Tag.where(id:params[:tag_ids])       # 選択されたタグの配列
      @tweets = @tweets.joins(:tags).where(tags: {id: params[:tag_ids]}).distinct
    end

    #ランキング
     @tweets = Tweet.includes(:liked_users).sort {|a,b| b.liked_users.size <=> a.liked_users.size}  

    #AND検索
    if params[:tag_ids]
      @tweets = []
      params[:tag_ids].each do |key, value|
        if value == "1"
          tag_tweets = Tag.find_by(name: key).tweets
          @tweets = @tweets.empty? ? tag_tweets : @tweets & tag_tweets
        end
      end
    end

    if params[:tag]
      Tag.create(name: params[:tag])
    end

    @tweets = Kaminari.paginate_array(@tweets).page(params[:page]).per(3)
    
    
  end


  

  def new
    @tweet = Tweet.new
  end

  def show
    @tweet = Tweet.find(params[:id])
    @comments = @tweet.comments
    @comment = Comment.new
    end

   def create
    tweet = Tweet.new(tweet_params)

    tweet.user_id = current_user.id

    if tweet.save
      redirect_to :action => "index"
    else
      redirect_to :action => "new"
    end
  end

  def edit
    @tweet = Tweet.find(params[:id])
  end

  def update
    tweet = Tweet.find(params[:id])
    if tweet.update(tweet_params)
      redirect_to :action => "show", :id => tweet.id
    else
      redirect_to :action => "new"
    end
  end

  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to action: :index
  end

  def random
      random_fn = ActiveRecord::Base.connection.adapter_name =~ /mysql/i ? 'RAND()' : 'RANDOM()'
      scope = Tweet.all
      if params[:tags].present?
        scope = scope.tagged_with(params[:tags], all: true)
      end

    tweet = scope.order(Arel.sql(random_fn)).first

      if tweet
        redirect_to tweet_path(tweet)
      else
        redirect_to tweets_path, alert: '投稿がありません'
      end
  end

  private
  def filtered_scope
  scope = Tweet.all
  if params[:tag_ids].present?
    scope = scope.joins(:tweet_tag_relations)
                 .where(tweet_tag_relations: { tag_id: params[:tag_ids] })
                 .group('tweets.id')
                 .having('COUNT(DISTINCT tweet_tag_relations.tag_id) = ?', params[:tag_ids].size)
  end
  end
end
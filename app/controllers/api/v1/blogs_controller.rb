class Api::V1::BlogsController < ApiController
	before_action :authorize_request
	before_action :set_blog, only: [:show, :update, :destroy]

	def index
		@blogs = Blog.all
		render json: @blog, serializer: BlogSerializer
	end

	def show
		render json: @blog
	end

	def create
		@blog = Blog.new(blog_params.merge(user_id: @current_user.id))
		if @blog.save
			render json: @blog, serializer: BlogSerializer
		else
			render json: { errors: @blog.errors.full_messages }, status: :unprocessable_entity
		end
	end

	def update
		if @blog.update(blog_params)
			render json: @blog, serializer: BlogSerializer
		else
			render json: { errors: @blog.errors.full_messages }, status: :unprocessable_entity
		end
	end

	def destroy
		@blog.destroy
		head :no_content
	end

	private

	def set_blog
		@blog = Blog.find(params[:id])
	end

	def blog_params
		params.require(:blog).permit( :title, :body, images: [], videos: [] )
	end
end

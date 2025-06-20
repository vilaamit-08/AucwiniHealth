class BlogSerializer < ActiveModel::Serializer
  attributes :id, :title, :body, :user_id, :images_urls, :videos_urls

  def images_urls
    object.images.map do |image|
     "http://localhost:3000" + Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true)
    end
  end

  def videos_urls
    object.videos.map do |video|
     "http://localhost:3000" + Rails.application.routes.url_helpers.rails_blob_url(video, only_path: true)
    end
  end
end
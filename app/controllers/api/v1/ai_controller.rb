class Api::V1::AiController < ApplicationController
  def tablet_info
    prompt = params[:prompt].presence || "Tell me about paracetamol tablet"
    language = params["language"]
    full_prompt = "Answer in #{language.capitalize}: #{prompt}"
    result = GeminiApiService.new.generate_content(full_prompt)
    render json: { response: result }
  end
end

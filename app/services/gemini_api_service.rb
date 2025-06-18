class GeminiApiService
  include HTTParty

  base_uri 'https://generativelanguage.googleapis.com/v1beta/models'

  def initialize
    @api_key = ENV['GEMINI_API_KEY']
    @headers = {
      'Content-Type' => 'application/json'
    }
  end

  def generate_content(prompt)
    body = {
      contents: [
        {
          parts: [
            { text: prompt }
          ]
        }
      ]
    }

    response = self.class.post(
      "/gemini-1.5-flash:generateContent?key=#{@api_key}",
      headers: @headers,
      body: body.to_json
    )

    if response.success?
      response.parsed_response.dig("candidates", 0, "content", "parts", 0, "text")
    else
      "Error: #{response.parsed_response}"
    end
  end
end

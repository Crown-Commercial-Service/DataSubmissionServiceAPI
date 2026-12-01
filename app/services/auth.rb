class Auth
  ALGORITHM = 'HS256'.freeze

  def self.decode(token)
    token = token.strip if token.respond_to?(:strip)
    JWT.decode(token,
               auth_secret,
               true,
               { algorithm: ALGORITHM }).first
  end

  def self.auth_secret
    ENV['AUTH_SECRET']
  end
end

require "openssl"
require "json"
require "base64"

def b64(data)
  Base64.urlsafe_encode64(data, padding: false)
end

key_id, issuer_id = ARGV
now = Time.now.to_i
header = { alg: "ES256", kid: key_id, typ: "JWT" }
claims = { iss: issuer_id, iat: now, exp: now + 600, aud: "appstoreconnect-v1" }
signing_input = "#{b64(header.to_json)}.#{b64(claims.to_json)}"

key = OpenSSL::PKey::EC.new(ENV.fetch("APPSTORE_API_PRIVATE_KEY"))
r, s = OpenSSL::ASN1.decode(key.sign("SHA256", signing_input)).value.map(&:value)
raw = [r, s].map { |n| n.to_s(2).rjust(32, "\0") }.join

puts "#{signing_input}.#{b64(raw)}"

#!/usr/bin/env bash
set -u

token_script="$(cd "$(dirname "$0")" && pwd)/appstore_token.rb"
dir="$(mktemp -d)"
openssl ecparam -name prime256v1 -genkey -noout -out "$dir/ec.pem" 2>/dev/null
openssl pkcs8 -topk8 -nocrypt -in "$dir/ec.pem" -out "$dir/key.p8"
openssl ec -in "$dir/key.p8" -pubout -out "$dir/pub.pem" 2>/dev/null

token="$(APPSTORE_API_KEY_ID=KID APPSTORE_API_PRIVATE_KEY="$(cat "$dir/key.p8")" ruby "$token_script" KID ISSUER)"

ruby -ropenssl -rjson -rbase64 -e '
  header, claims, signature = ARGV[0].split(".")
  decode = ->(part) { Base64.urlsafe_decode64(part) }
  head = JSON.parse(decode.(header))
  body = JSON.parse(decode.(claims))
  raw = decode.(signature)
  abort "FAIL: the signature is #{raw.bytesize} bytes, expected 64" unless raw.bytesize == 64
  der = OpenSSL::ASN1::Sequence.new(raw.unpack("a32a32").map { |n| OpenSSL::ASN1::Integer.new(OpenSSL::BN.new(n, 2)) }).to_der
  pub = OpenSSL::PKey::EC.new(File.read(ARGV[1]))
  abort "FAIL: the signature does not verify" unless pub.verify("SHA256", der, "#{header}.#{claims}")
  abort "FAIL: header #{head}" unless head == { "alg" => "ES256", "kid" => "KID", "typ" => "JWT" }
  abort "FAIL: claims #{body}" unless body["iss"] == "ISSUER" && body["aud"] == "appstoreconnect-v1" && body["exp"] > body["iat"]
' "$token" "$dir/pub.pem" || exit 1
echo "all passed"

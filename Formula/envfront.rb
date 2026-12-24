class Envfront < Formula
  desc "Signed runtime env for frontends"
  homepage "https://envfront.app"
  url "https://github.com/envfront/cli/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "1710bbfb98e2e869e4d272541368c0c904257b35713e1c24e8b7b1a40462f23d"
  license "MIT"
  head "https://github.com/envfront/cli.git", branch: "main"

  depends_on "go" => :build

  # Go modules are downloaded in `fetch` and checked against go.sum; the build and the test run offline.
  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # A static binary, like the ones on the releases page.
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/envfront/cli/internal/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/envfront"

    generate_completions_from_executable(bin/"envfront", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/envfront --version")

    # The test vector of the release format (testdata/vectors.json in github.com/envfront/bundle):
    # an Ed25519-signed envelope must verify, and must stop verifying once its payload changes.
    payload = %w[
      eyJ2IjoxLCJwcm9qZWN0IjoicHJqXzAxSFg4S1RFU1RWRUNUT1IiLCJlbnYiOiJwcm9kdWN0aW9uIiwidmVyc2lv
      biI6MSwiaXNzdWVkX2F0IjoxNzMwNzAwMDEwLCJleHBpcmVzX2F0IjpudWxsLCJwcmV2IjpudWxsLCJraWQiOiJr
      Xzg4ZDgxOWM3IiwidmFsdWVzIjp7IkFQSV9VUkwiOiJodHRwczovL2FwaS5leGFtcGxlLmNvbSIsIkZFQVRVUkVf
      WCI6InRydWUiLCJVTklDT0RFIjoieGluIGNow6BvIDxiPiY8L2I-In19
    ].join
    sig = "MxdFriBMwHVzHMqiU0_TnoKwsNGIvQBe98hqxLvMiNtdzpJie1T7tXv4Z7AAdEDOgKs2QI2zsEfTIG5Pop6_BA"
    envelope = { payload:, sig:, kid: "k_88d819c7" }
    (testpath/"envelope.json").write JSON.generate(envelope)
    (testpath/"tampered.json").write JSON.generate(envelope.merge(payload: payload.sub(/In19\z/, "I319")))

    verify = "#{bin}/envfront verify --public-key ed25519:VfL0KH0RHav_3TIEC4ihThj8-cp6QI0Tc1AzWqECB8I " \
             "--project prj_01HX8KTESTVECTOR --env production"
    assert_match "sha256:3b01082cecf51bfd2421e70546cc5f8f329f6b56215031fd3a9a8fa1f4529e42",
                 shell_output("#{verify} envelope.json")
    assert_match "bad_sig", shell_output("#{verify} tampered.json 2>&1", 2)
  end
end

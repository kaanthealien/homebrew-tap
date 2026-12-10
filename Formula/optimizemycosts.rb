class Optimizemycosts < Formula
  desc "Local CLI for evidence-backed AWS cost estimation on Terraform and Terragrunt"
  homepage "https://github.com/kaanthealien/optimizemycosts"
  url "https://files.pythonhosted.org/packages/7b/32/9dead7d4d6c8cfad12057547ae3bb85eb71137122de5c3df64927949be13/optimizemycosts-1.1.0.tar.gz"
  sha256 "bb81be73b25c124bd970f3f6a451ad7dcf06637b761a7989930f4bb971a3b27f"
  license "MIT"

  depends_on "python@3.13"

  def install
    python = Formula["python@3.13"].opt_bin/"python3.13"
    system python, "-m", "venv", libexec
    system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir", buildpath
    bin.install_symlink libexec/"bin/optimizemycosts"
  end

  test do
    assert_match "optimizemycosts #{version}", shell_output("#{bin}/optimizemycosts --version")
    (testpath/"main.tf").write <<~HCL
      provider "aws" {
        region = "eu-central-1"
      }
      resource "aws_instance" "web" {
        ami           = "ami-12345678"
        instance_type = "t3.medium"
      }
    HCL
    output = shell_output("#{bin}/optimizemycosts estimate #{testpath} --offline --json")
    assert_match "known_subtotal_monthly_usd", output
  end
end
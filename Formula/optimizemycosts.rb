class Optimizemycosts < Formula
  desc "Local CLI for evidence-backed AWS cost estimation on Terraform and Terragrunt"
  homepage "https://github.com/kaanthealien/optimizemycosts"
  url "https://files.pythonhosted.org/packages/5a/6b/240e7bd93260470fc036aaa12ae05b6dd38d1f111041a7259ce7f71495de/optimizemycosts-1.0.1.tar.gz"
  sha256 "f657e463b76ddf4ec53dec85bb53ada50d43fcf6986e66dd5091f642105eac2d"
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
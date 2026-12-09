class Optimizemycosts < Formula
  desc "Local CLI for evidence-backed AWS cost estimation on Terraform and Terragrunt"
  homepage "https://github.com/kaanthealien/optimizemycosts"
  url "https://files.pythonhosted.org/packages/c1/9e/6418e03b6aaced3335c68b1b295ba7593e26fb93ef719a93d07e6881831b/optimizemycosts-1.0.0.tar.gz"
  sha256 "077b99907256d967cde4982d0077c191b0e96f1c037fee967eb875e52e3c3052"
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
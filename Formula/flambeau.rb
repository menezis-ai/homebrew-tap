class Flambeau < Formula
  include Language::Python::Virtualenv

  desc "Document-owned graph and hybrid retrieval engine on Memgraph"
  homepage "https://flambeau.dev"
  url "https://files.pythonhosted.org/packages/98/91/fbbc11ee5cee38f1c49d71e4dbb9dd9fa0c76292da0370efa9f7de3244c8/flambeau-1.0.0.tar.gz"
  sha256 "ddda611a2f464c16f93fe5d1b67452e2c489ccb8792ad6dcca52223a935027d4"
  license "Apache-2.0"

  depends_on "python@3.12"

  def install
    python3 = Formula["python@3.12"].opt_bin/"python3.12"
    virtualenv_create(libexec, python3)

    wheelhouse = libexec/"wheelhouse"
    wheelhouse.mkpath
    system python3, "-m", "pip", "wheel", "--no-cache-dir",
           "--wheel-dir=#{wheelhouse}", buildpath

    (bin/"flambeau").write <<~SH
      #!/bin/sh
      exec "#{libexec}/bin/flambeau" "$@"
    SH
    chmod 0755, bin/"flambeau"
  end

  def post_install
    wheelhouse = libexec/"wheelhouse"
    return unless wheelhouse.exist?

    python3 = Formula["python@3.12"].opt_bin/"python3.12"
    system python3, "-m", "pip", "--python=#{libexec}/bin/python",
           "install", "--no-index", "--find-links=#{wheelhouse}",
           "--no-cache-dir", "flambeau==#{version}"
    rm_r wheelhouse
  end

  test do
    assert_match "Flambeau", shell_output("#{bin}/flambeau --help")
    assert_equal "1.0.0",
                 shell_output("#{libexec}/bin/python -c 'import flambeau; print(flambeau.__version__)'").strip
  end
end

class Flambeau < Formula
  include Language::Python::Virtualenv

  desc "Document-owned graph and hybrid retrieval engine on Memgraph"
  homepage "https://flambeau.dev"
  url "https://files.pythonhosted.org/packages/55/b8/3ce7621e81b9fc10453e9d26a8ea8ad8a84cbce54fd30470c3e310c2318f/flambeau-1.0.1.tar.gz"
  sha256 "7d72507027931d970577bd26db2ad8e71d645c4e9148a8fed8af6543fe7ef9be"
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
    assert_equal version.to_s,
                 shell_output("#{libexec}/bin/python -c 'import flambeau; print(flambeau.__version__)'").strip
  end
end

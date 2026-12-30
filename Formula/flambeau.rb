class Flambeau < Formula
  include Language::Python::Virtualenv

  desc "Document-owned graph and hybrid retrieval engine on Memgraph"
  homepage "https://flambeau.dev"
  url "https://files.pythonhosted.org/packages/99/86/4006d32ded56fd7cefe0e9ff775cd3c68d72ddbaa81fe8f6403a50120bcd/flambeau-1.1.0.tar.gz"
  sha256 "ce11a47c11b616e1e705e6a007211a3e8b7c1b98d17cbc310f19b918cae6beae"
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

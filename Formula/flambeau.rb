class Flambeau < Formula
  include Language::Python::Virtualenv

  desc "Document-owned graph and hybrid retrieval engine on Memgraph"
  homepage "https://flambeau.dev"
  url "https://files.pythonhosted.org/packages/48/3e/d6194bb6f05e2eca2185706b627fb8af7e3e299455cf7ff09b5f143bcc4a/flambeau-1.2.0.tar.gz"
  sha256 "8a6e4bea104cc4c62795da77ab5aa10a22d86770b250661ee645ccdfb0f0499a"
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
    assert_match "flambeau mcp", shell_output("#{bin}/flambeau mcp --help")
    assert_equal version.to_s,
                 shell_output("#{libexec}/bin/python -c 'import flambeau; print(flambeau.__version__)'").strip
  end
end

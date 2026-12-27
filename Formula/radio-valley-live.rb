class RadioValleyLive < Formula
  include Language::Python::Virtualenv

  desc "Self-hosted home dashboard and live weather wallboard"
  homepage "https://github.com/swise01/radio-valley-live-release"
  url "https://github.com/swise01/radio-valley-live-release/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "541a82a153fa4b5175d5f45860157051a2a0ec03eb77539e9171b4ac3524dd37"
  license "AGPL-3.0-only"
  revision 1

  depends_on :macos
  depends_on "python@3.13"

  resource "icalendar" do
    url "https://files.pythonhosted.org/packages/22/11/0a96984f795b7050a365b5999296f736226230d9633bf9bc3dc3dc500341/icalendar-7.3.3-py3-none-any.whl"
    sha256 "8bc797aab033668a20228951b8106f01cdc5f4ceb44f48df9f3a303c5ad4a278"
  end

  resource "recurring-ical-events" do
    url "https://files.pythonhosted.org/packages/81/f7/d3eb4f545baf5d6daaa5881694517626fb7ad04036d94168197a4f021384/recurring_ical_events-3.8.2-py3-none-any.whl"
    sha256 "9ad605e27b4fbeb70ee1c66205ade32550be15a57cedc579606522f1c67aef6d"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/ec/57/56b9bcc3c9c6a792fcbaf139543cee77261f3651ca9da0c93f5c1221264b/python_dateutil-2.9.0.post0-py2.py3-none-any.whl"
    sha256 "a8b2bc7bffae282281c8140a97d3aa9c14da0b136dfe83f850eea9a5f7470427"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/0a/66/9a06c2227fedfd4919f0eaaa8b94377d9730882a7e4f95823c9a331ab5e1/tzdata-2026.6-py2.py3-none-any.whl"
    sha256 "0a10eec6e13ef16b627fabed9a5f2ba61a62b1c67f327305f4e7e412a70b4aec"
  end

  resource "x-wr-timezone" do
    url "https://files.pythonhosted.org/packages/0f/b7/4bac35b4079b76c07d8faddf89467e9891b1610cfe8d03b0ebb5610e4423/x_wr_timezone-2.0.1-py3-none-any.whl"
    sha256 "e74a53b9f4f7def8138455c240e65e47c224778bce3c024fcd6da2cbe91ca038"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/b7/ce/149a00dd41f10bc29e5921b496af8b574d8413afcd5e30dfa0ed46c2cc5e/six-1.17.0-py2.py3-none-any.whl"
    sha256 "4721f391ed90541fddacab5acf947aa0d3dc7d27b2e1e8eda2be8970586c3274"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/98/78/01c019cdb5d6498122777c1a43056ebb3ebfeef2076d9d026bfe15583b2b/click-8.3.1-py3-none-any.whl"
    sha256 "981153a64e25f12d547d3426c367a4857371575ee7ad18df2a6183ab0545b2a6"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d1/d6/3965ed04c63042e047cb6a3e6ed1a63a35087b6a609aa3a15ed8ac56c221/colorama-0.4.6-py2.py3-none-any.whl"
    sha256 "4f1d9991f5acc0ca119f9d443620b77f9d6b33703e51011c16baf57afb285fc6"
  end

  resource "websocket-client" do
    url "https://files.pythonhosted.org/packages/34/db/b10e48aa8fff7407e67470363eac595018441cf32d5e1001567a7aeba5d2/websocket_client-1.9.0-py3-none-any.whl"
    sha256 "af248a825037ef591efbf6ed20cc5faa03d3b47b9e5a2230a529eeee1c1fc3ef"
  end
  def install
    libexec.install "release-source/tree/linux" => "app"
    venv = virtualenv_create(libexec/"venv", Formula["python@3.13"].opt_bin/"python3.13",
                              system_site_packages: false)
    wheels = {
      "icalendar" => "icalendar-7.3.3-py3-none-any.whl",
      "recurring-ical-events" => "recurring_ical_events-3.8.2-py3-none-any.whl",
      "python-dateutil" => "python_dateutil-2.9.0.post0-py2.py3-none-any.whl",
      "tzdata" => "tzdata-2026.6-py2.py3-none-any.whl",
      "x-wr-timezone" => "x_wr_timezone-2.0.1-py3-none-any.whl",
      "six" => "six-1.17.0-py2.py3-none-any.whl",
      "click" => "click-8.3.1-py3-none-any.whl",
      "colorama" => "colorama-0.4.6-py2.py3-none-any.whl",
      "websocket-client" => "websocket_client-1.9.0-py3-none-any.whl",
    }
    wheelhouse = buildpath/"wheelhouse"
    wheelhouse.mkpath
    wheels.each do |name, filename|
      cp resource(name).cached_download, wheelhouse/filename
    end
    # All nine resources are checksum-pinned, pure library wheels (no .data
    # scripts, native extensions or entry-point executables needed by RVL).
    # Build directly into the fresh isolated venv, never depend on host pip.
    # Homebrew Python built from source on Intel may have no accessible pip.
    installer = <<~'PYTHON'
      import base64, csv, hashlib, io, stat, sys, sysconfig, zipfile
      from pathlib import Path, PurePosixPath

      def require(condition, message):
          if not condition:
              raise RuntimeError(message)

      prefix = Path(sys.prefix).resolve()
      root = Path(sysconfig.get_path("purelib")).resolve()
      require(sys.prefix != sys.base_prefix and root.is_relative_to(prefix),
              "The private virtual environment could not be verified")
      root.mkdir(parents=True, exist_ok=True)
      used = set()
      for source in sys.argv[1:]:
          with zipfile.ZipFile(source) as wheel:
              members = {}
              total = 0
              for entry in wheel.infolist():
                  name = entry.filename
                  path = PurePosixPath(name)
                  require(not path.is_absolute() and ".." not in path.parts
                          and "\\" not in name and ":" not in name,
                          "Unsafe wheel member")
                  if entry.is_dir():
                      continue
                  total += entry.file_size
                  require(name == str(path) and name not in members
                          and total <= 32 * 1024 * 1024
                          and stat.S_IFMT(entry.external_attr >> 16) in (0, stat.S_IFREG)
                          and not any(part.endswith(".data") for part in path.parts)
                          and path.suffix.lower() not in (".pth", ".so", ".dylib", ".dll", ".exe", ".pyd"),
                          "Unsupported wheel member")
                  members[name] = wheel.read(entry)
              records = [name for name in members if name.endswith(".dist-info/RECORD")]
              metadata = [name for name in members if name.endswith(".dist-info/WHEEL")]
              require(len(records) == len(metadata) == 1, "Invalid wheel metadata")
              record, meta = records[0], members[metadata[0]].decode("utf-8")
              require("Root-Is-Purelib: true" in meta.splitlines()
                      and "Tag: py3-none-any" in meta.splitlines(), "Expected a pure Python 3 wheel")
              indexed = {}
              for row in csv.reader(io.StringIO(members[record].decode("utf-8"))):
                  require(len(row) == 3 and row[0] not in indexed, "Invalid wheel RECORD")
                  indexed[row[0]] = row[1:]
              require(set(indexed) == set(members), "Wheel RECORD inventory mismatch")
              require(indexed[record] == ["", ""], "Invalid RECORD metadata")
              for name, data in members.items():
                  if name != record:
                      digest = "sha256=" + base64.urlsafe_b64encode(hashlib.sha256(data).digest()).rstrip(b"=").decode()
                      require(indexed[name] == [digest, str(len(data))], "Wheel RECORD hash mismatch")
                  target = root / name
                  key = name.casefold()
                  require(key not in used and not target.exists() and not target.is_symlink()
                          and target.parent.resolve().is_relative_to(root), "Wheel file collision")
                  used.add(key)
              for name, data in members.items():
                  target = root / name
                  target.parent.mkdir(parents=True, exist_ok=True)
                  with target.open("xb") as out:
                      out.write(data)
      print("Installed verified pure Python libraries in the private virtual environment.")
    PYTHON
    system venv.root/"bin/python", "-IB", "-c", installer,
           *wheels.values.map { |filename| wheelhouse/filename }
    (bin/"radio-valley-live").write <<~SH
      #!/bin/sh
      if [ "$#" -eq 1 ] && [ "$1" = "--version" ]; then
        echo "Radio Valley Live #{version}"
        exit 0
      fi
      exec "#{libexec}/venv/bin/python" -IB "#{libexec}/app/scripts/launch_native.py" "$@"
    SH
    (bin/"radio-valley-live").chmod 0755
  end

  def caveats
    <<~EOS
      Start Radio Valley Live as your normal user:
        radio-valley-live --loopback
      Choose an Admin password on first launch, then open the displayed URLs.
      Admin: http://127.0.0.1:8781/
      TV: http://127.0.0.1:8780/
      To opt in to trusted-LAN TV viewing, run radio-valley-live interactively without --loopback.
      Settings remain in ~/Library/Application Support/Radio Valley Live after upgrades or uninstall.
      Stop with Ctrl+C before upgrading. Camera relay is not bundled in this Mac formula.
    EOS
  end

  test do
    assert_match "Radio Valley Live #{version}", shell_output("#{bin}/radio-valley-live --version")
    assert_match "http://127.0.0.1:8781/", shell_output("#{bin}/radio-valley-live --loopback --check")
    system libexec/"venv/bin/python", "-I", "-c",
      "import icalendar, recurring_ical_events, dateutil, tzdata, x_wr_timezone, six, click, websocket"
  end
end

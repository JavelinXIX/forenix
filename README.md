<h1 align="center"><img src="assets/logo.png" width="320" alt="Forenix"></h1>

A reproducible Windows digital forensics toolkit for Linux, powered by Nix.
A companion project to [Malnix](https://github.com/JavelinXIX/malnix), focused on
offline incident investigation rather than malware execution.

[![Nix CI](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml/badge.svg)](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml)

## Quick start (Linux, no Home Manager required)

Install [Nix](https://nixos.org/download/) with `nix-command` and `flakes`
enabled. **NixOS is optional.** The supported packaging target is
`x86_64-linux`; Ubuntu is used in CI. Other Linux distributions can use the
same Nix flake, independently of their native package manager.

| Profile | Contents |
| --- | --- |
| `default` / `full` | All established Windows digital forensics tools, desktop launchers and artwork |
| `cli` | Command-line analysis tools for servers, automation and isolated jobs; tshark and standalone trivium-cli instead of the desktop applications |

~~~sh
# Install the full toolkit into your Nix profile.
nix profile install github:JavelinXIX/forenix
# OR install only the command-line toolkit.
nix profile install github:JavelinXIX/forenix#cli

# Try it temporarily without installing into your profile.
nix shell github:JavelinXIX/forenix#cli
nix shell github:JavelinXIX/forenix#full

# Use an individual command without installing a bundle.
nix run github:JavelinXIX/forenix#hayabusa -- list-profiles
~~~

Select one profile; installing both in the same Nix profile may cause
duplicate executable collisions. Individual packages remain available as
flake outputs. The full profile provides desktop files, icons, and wallpaper
at `share/forenix/wallpaper.png` within the profile; it does not change
your wallpaper or start services. GUI apps need an existing desktop session
and working graphics drivers; some non-NixOS GPU configurations may need
additional host-specific setup (such as nixGL).

WSL2 and Nix-enabled Linux containers can use the CLI profile, but kernel,
FUSE, networking and GUI features depend on the host. Native Windows,
macOS and ARM are not supported by these profiles. Container images are
not published; use the CLI profile inside an existing Nix-enabled container.

## Optional NixOS system-wide integration

An existing NixOS flake can import the module (Home Manager is not required):

~~~nix
# Add to your flake inputs:
inputs.forenix.url = "github:JavelinXIX/forenix";

# In a NixOS module with access to inputs:
{
  imports = [ inputs.forenix.nixosModules.default ];
  programs.forenix = {
    enable = true;
    profile = "full"; # or "cli"
  };
}
~~~

The NixOS module installs only packages system-wide; it does not configure
privileged services or an analysis VM. To use per-tool toggles and automatic
wallpaper configuration, use the Home Manager module instead. Do not enable
both for the same user unless intentionally managing duplicate packages.

## Wallpaper

![Forenix desktop wallpaper — Trace. Reconstruct. Understand.](assets/wallpaper.png)

The wallpaper is installed to `$XDG_DATA_HOME/forenix/wallpaper.png` by
the Home Manager module. To apply it automatically at Xfce login, set:

~~~nix
programs.forenix = {
  enable = true;
  wallpaper.enable = true;
  wallpaper.xfce.enable = true;
};
~~~

Automatic application is opt-in so profiles that also use Malnix do not
have competing wallpaper autostart entries. Choose only one project's
automatic wallpaper setting. You can disable the installed image with
`programs.forenix.wallpaper.enable = false`.

## Tools

Initial platform: `x86_64-linux`. All listed tools are enabled in the full profile and by default in Home Manager.

| Area | Tools | Typical artefacts |
| --- | --- | --- |
| Event logs | Hayabusa, Chainsaw, EvtxECmd, EVTXtract | EVTX timelines and detection |
| Windows artefacts | Dissect, Chainsaw | Prefetch, Amcache, Shimcache, SRUM, MFT, LNK, registry hives (coverage depends on the input and plugin) |
| Registry | RegRipper, Hivex, RECmd, rla, YARP | Offline Windows registry hives |
| Eric Zimmerman tools | 17 .NET 10 CLI utilities | Windows artefact parsing and structured exports |
| DFIR / VQL | Velociraptor | Local VQL, built-in artefacts, offline investigation |
| Memory | Volatility 3, MemProcFS | Windows memory dumps |
| Disk images | Sleuth Kit, libewf, LinImageMounter, TestDisk, PhotoRec, libbde | Raw disk images, NTFS, E01; Linux filesystem mounting |
| VSS | vss_carver, patched libvshadow | Reconstructed shadow snapshot catalogs and stores |
| Strings | pstrings, bstrings | Strings in large memory and disk images |
| Timeline | Plaso | Cross-artefact super-timelines and CSV/JSON export |
| Artefact recovery | bulk_extractor, bmc-tools | Raw features and RDP bitmap cache |
| WMI / ESE | python-cim, libesedb | WMI repository and Extensible Storage Engine databases |
| Network | Wireshark, tshark | PCAP inspection |
| Detection and analysis | YARA, DuckDB, SQLite, jq, ripgrep, hashdeep | File signatures, SQL, JSON, search, evidence hashes |
| Scripting | Dissect Python, uv | Custom parsers and isolated analysis projects |
| Editors and visual triage | VS Code, ImHex, Trivium | Scripts, binary structure analysis and CSV/JSON review |

Forenix pins the same Nixpkgs revision as Malnix initially. Hayabusa is packaged
from the pinned Yamato Security release (not the unrelated Nixpkgs package).
Chainsaw includes its version-matched native rules and Sigma mappings. Sigma's
standalone rule repository is not bundled. The Dissect environment uses Python
3.13 and Nixpkgs' declared full plugin dependencies rather than global pip.

## Install with Home Manager

Add the input to an existing flake:

~~~nix
inputs.forenix.url = "github:JavelinXIX/forenix";
~~~

Then add this to your Home Manager modules, making the flake inputs available
through `extraSpecialArgs` or your existing flake configuration:

~~~nix
{
  imports = [ inputs.forenix.homeManagerModules.default ];

  programs.forenix.enable = true;
}
~~~

Individual tools can be disabled:

~~~nix
programs.forenix = {
  enable = true;
  tools = {
    hayabusa.enable = true;
    chainsaw.enable = true;
    dissect.enable = true;
    regripper.enable = true;
    hivex.enable = true;
    volatility3.enable = true;
    sleuthkit.enable = true;
    libewf.enable = true;
    yara.enable = true;
    duckdb.enable = true;
    jq.enable = true;
    uv.enable = true;
    dotnet-runtime.enable = true;
    ez-tools.enable = true;
    velociraptor.enable = true;
    pstrings.enable = true;
    vss-carver.enable = true;
    linimagemounter.enable = true;
    memprocfs.enable = true;
    plaso.enable = true;
    yarp.enable = true;
    bmc-tools.enable = true;
    bulk-extractor.enable = true;
    evtxtract.enable = true;
    libvshadow-vss-carver.enable = true;
    testdisk.enable = true;
    libbde.enable = true;
    python-cim.enable = true;
    libesedb.enable = true;
    sqlite.enable = true;
    wireshark.enable = true;
    hashdeep.enable = true;
    ripgrep.enable = true;
    vscode.enable = true;
    imhex.enable = true;
    trivium.enable = true;
  };
};
~~~

When using Malnix and Forenix in the same Home Manager profile, disable any
duplicate tools in one of them (such as Hayabusa, YARA or uv) to avoid potential
executable conflicts.

## Standalone usage

~~~sh
nix shell github:JavelinXIX/forenix#cli
nix run github:JavelinXIX/forenix#hayabusa -- list-profiles
nix run github:JavelinXIX/forenix#chainsaw -- --version
nix shell github:JavelinXIX/forenix#volatility3 -c vol --help
nix shell github:JavelinXIX/forenix#ez-tools -c MFTECmd --help
nix run github:JavelinXIX/forenix#velociraptor -- version
~~~

## Example investigation workflow

Work on a verified copy of authorised evidence, not the original device or
image. Keep hashes and analysis output separately. Commands below assume the
indicated artefacts are already available.

~~~sh
# Windows event log triage
hayabusa csv-timeline -d ./evtx -o timeline.csv
forenix-chainsaw-hunt ./evtx --json -o chainsaw.json

# Use a separately acquired, versioned Sigma rule tree if desired.
chainsaw hunt ./evtx -s ./sigma/rules \
  --mapping "$(forenix-chainsaw-rules)/mappings/sigma-event-logs-all.yml" \
  --json -o sigma-results.json

# Disk inspection without mounting the image
mmls evidence.dd
# For an NTFS volume image (use the correct partition offset for a full disk):
fsstat volume.dd
fls -r volume.dd

# Registry and memory
regripper -r SYSTEM -p services > services.txt
vol -f memory.raw windows.pslist

# Dissect artefacts from a supported disk image
target-info evidence.dd
target-query evidence.dd -f prefetch | rdump -j > prefetch.jsonl
~~~

Dissect's available plugins depend on the supplied target. Use
`target-query --help` and `target-query -l` to inspect supported functionality.
The `forenix-python` command gives custom scripts access to Dissect and
python-registry without overriding your system Python.

Volatility 3 and Microsoft VS Code are marked non-free in Nixpkgs. Forenix
allows only those explicitly selected packages in its own pinned package set;
this does not change system-wide unfree-package policy. Review their upstream
licenses for your use case, or disable either through `programs.forenix.tools`.

For memory images, Volatility may need matching symbol tables. The Nixpkgs
wrapper stores symbols and caches under the user's XDG data/cache directories.
Prepare required symbols in advance for offline investigations.

Hayabusa and Chainsaw's bundled rules are immutable in the Nix store. To use
custom rule sets, pass a writable external rule directory; update packaged
rules by updating their corresponding package pins.

## Eric Zimmerman Tools

Forenix packages the official .NET 10 CLI release archives from
[Eric Zimmerman's download site](https://tools.ericzimmermanstools.com/).
Each ZIP is verified against its SHA-256 in `packages/ez-tools-lock.json`.
The pinned URLs are mutable upstream; if a new archive replaces one, the
checksum will fail until the version and hash are deliberately updated.

The `ez-tools` package includes AmcacheParser, AppCompatCacheParser, bstrings,
EvtxECmd, JLECmd, LECmd, MFTECmd, PECmd, RBCmd, RecentFileCacheParser, RECmd,
rla, SBECmd, SQLECmd, SrumECmd, SumECmd and WxTCmd. Windows-only GUI programs,
VSCMount, and Windows-specific live/raw disk access are not supported.

~~~sh
dotnet --list-runtimes
PECmd -d ./Prefetch --csv ./output
MFTECmd -f './$MFT' --csv ./output
RECmd -f SYSTEM --bn "$(forenix-ez-path RECmd)/BatchExamples/DFIRBatch.reb" --csv ./output
SQLECmd -d ./databases --maps "$(forenix-ez-path SQLECmd)/Maps" --csv ./output
~~~

The wrappers invoke the pinned .NET 10 runtime directly and preserve the
original working directory. Turning off `dotnet-runtime` removes the
standalone dotnet command, not the runtime needed by the EZ wrappers.
Disable that option if another .NET SDK already provides the dotnet command.

The packaged Maps, batch definitions and plugins are read-only in the Nix
store. Instead of using `--sync` on the packaged tools, keep custom maps and
batch files outside the store or deliberately update the archive pins. SQLECmd automatically uses a unique
writable temporary directory unless you pass your own `--temp` directory.

Hivex remains available for direct, low-level reading of registry hives
(e.g. `hivexsh SOFTWARE`); RECmd and RegRipper provide higher-level parsing.

## Velociraptor

Forenix packages the official 0.77.6 Linux AMD64 MUSL binary with its release
SHA-256. The package makes the CLI available without starting a server,
installing an agent, changing the firewall, or collecting any live data.

~~~sh
velociraptor version
velociraptor artifacts list 'Windows.*'
velociraptor query 'SELECT 42 AS marker FROM scope()' --format jsonl
~~~

Use the CLI for VQL development, supported file-based evidence analysis
and offline collection workflows. Client/server deployments require separate
configuration and authorization.

## Additional forensic analysis tools

- [pstrings](https://github.com/herosi/pstrings) 0.1.46: the upstream
  Linux x86-64 release, SHA-256 pinned; parallel ASCII/Unicode extraction.
- [vss_carver](https://github.com/mnrkbys/vss_carver): pinned upstream
  scripts, including `vss_catalog_sorter` and `vss_catalog_manipulator`.
  The isolated Python 3.13 environment uses official pinned pyewf and
  pyvmdk wheels. The patched libvshadow fork is packaged separately as
  `libvshadow-vss-carver`; its namespaced `vshadowmount-vss-carver`
  command accepts the reconstructed catalog and store. Ordinary libvshadow
  does not replace this extension.
- [LinImageMounter](https://github.com/mnrkbys/linimagemounter): pinned
  Python script, with xmount 1.3.1 (FUSE 3), device-mapper, LVM, util-linux
  and Btrfs utilities on its private PATH. This tool targets Linux
  filesystems; it is not a general Windows image mounter. The wrapper
  uses fusermount3 in place of fusermount.

~~~sh
pstrings -s -o strings.txt memory.raw
vss_carver --help
vss_catalog_sorter --help
vss_catalog_manipulator --help
linimagemounter --help
~~~

LinImageMounter requires root, kernel FUSE, loop and device-mapper support
for actual mounting. Use only within a dedicated analysis VM on verified
copies. The tool uses a COW overlay and defaults to read-only filesystem
mounts, but may change host mount/LVM state. Use `--noload` for applicable
filesystems to avoid journal replay. Do not give it automatic privileges.
For CLI startup, this example works without root:

~~~sh
nix run github:JavelinXIX/forenix#linimagemounter -- --help
~~~

## Expanded Windows forensic toolkit

- [MemProcFS](https://github.com/ufrisk/MemProcFS) 5.19.8: official Linux
  core libraries with a version-matched, locally rebuilt FUSE 3 frontend.
  `memprocfs-python` exposes its Python API. Optional acquisition device
  plugins, the Python updater and legacy OpenSSL 1.1 fallback libraries
  are omitted. Prepare any necessary symbol files separately; no downloader
  is automatically started.
- [Plaso](https://github.com/log2timeline/plaso) 20261027: isolated Python
  3.13 application with hash-pinned dependencies (including compatible
  versions of dtfabric, acstore, dfdatetime, dfvfs and dfwinreg).
  `log2timeline`, `psort`, `pinfo`, `psteal` and `image_export`
  are available with and without the historical .py suffix.
- [YARP](https://github.com/msuhanov/yarp) 1.0.33: registry carving and recovery
  tools `yarp-print`, `yarp-timeline`, `yarp-carver` and
  `yarp-memcarver` and isolated `yarp-python`. The optional
  `yarp-mount` (llfuse/FUSE 2) is not included.
- [EVTXtract](https://github.com/williballenthin/EVTXtract) 0.2.4:
  recover fragmented event log records from raw images.
- [python-cim](https://github.com/mandiant/flare-wmi): pinned offline WMI
  parser, `cim-python`, `cim-timeline`, and non-GUI example commands.
  The legacy PyQt UI and Windows-only WMIParser executable are not installed.
- [libvshadow-vss_carver](https://github.com/mnrkbys/libvshadow-vss_carver):
  pinned 2020 fork with bundled libyal dependencies from an official 2020
  source distribution, adapted to FUSE 3. Commands are namespaced to avoid
  collisions with stock libvshadow.
- bmc-tools, bulk_extractor, TestDisk/PhotoRec, libbde, SQLite,
  Wireshark/tshark, hashdeep and ripgrep use the pinned Nixpkgs packages;
  libesedb uses a pinned upstream source release.

~~~sh
# Examples: supply evidence copies and a separate writable output directory.
memprocfs -device memory.raw -mount /path/to/mount
log2timeline --storage-file investigation.plaso ./evidence
psort -o dynamic -w timeline.csv investigation.plaso
yarp-print --help
yarp-carver --help
bmc-tools --help
bulk_extractor -o feature-results evidence.dd
evtxtract evidence.dd
vshadowmount-vss-carver -c catalog.bin -s store.bin volume.dd /path/to/mount
cim-timeline /path/to/Repository
esedbinfo WebCacheV01.dat
bdeinfo encrypted-volume.dd
tshark -r capture.pcap
~~~

The FUSE 3 mount ports are compile/startup checked; privileged mounting,
real memory parsing and end-to-end reconstructed VSS recovery need testing in
a dedicated analysis VM. TestDisk can modify media; use verified read-only
copies, and direct recovery output to a separate filesystem. Wireshark is
installed for offline PCAP inspection, without automatically enabling
packet capture capabilities.

## Editors and visual triage

- **Visual Studio Code** (`code`): Microsoft's pinned Nixpkgs distribution,
  for editing scripts and reviewing structured text. Extensions and user
  preferences are not installed or overwritten; configure them as appropriate.
- **ImHex** (`imhex`): visual hex editing, byte inspection and pattern-based
  binary analysis. The version-matched pattern collection uses the pinned
  Nixpkgs package. Work on read-only evidence copies.
- **[Trivium](https://github.com/sumeshi/trivium)** 0.8.0 (`trivium` or
  `trivium-desktop`): desktop incident-response viewer for CSV, JSON and
  JSONL, with filters, annotations, timelines and IOC review. The official
  Debian release and matching standalone `trivium-cli` archive are verified
  by SHA-256. The GUI uses GTK 3 and WebKitGTK 4.1 without AppImage/FUSE.
  The `#trivium-cli` output is also available independently without the desktop
  package or WebKitGTK dependency. Trivium does not modify source files when
  importing, but its local projects
  and exports contain evidence data.
  The CLI supports JSONL requests over stdin and stdout. See the upstream
  [CLI reference](https://github.com/sumeshi/trivium/blob/0.8.0/CLI.md).

~~~sh
code ./analysis
imhex
trivium
# Separate workspace for script-driven triage:
printf '%s\n' '{"id":1,"method":"hello","params":{}}' | trivium-cli --workspace ./investigation
~~~

No extensions, automatic network access settings, or desktop services are
configured by Forenix. Disable duplicate editors in Forenix if your existing
Home Manager profile already provides them. For sensitive investigations,
use a network-isolated VM and review application telemetry and update settings.

## Evidence handling

Forenix is an analysis tool collection, not a forensic write blocker, data
collection agent or isolation boundary. It does not automatically mount or
modify evidence, enable services, grant capabilities or configure networking.
Use a dedicated isolated analysis VM, a suitable write blocker or read-only
copy, and never run recovered executables. Some parsers and symbol resolution
features may access the network; configure the VM accordingly.

## Development

~~~sh
nix flake check --no-build
nix build .#checks.x86_64-linux.integration
nix build .#checks.x86_64-linux.dissect
nix build .#checks.x86_64-linux.ez-tools
nix build .#checks.x86_64-linux.velociraptor
nix build .#checks.x86_64-linux.extra-forensics
nix build .#checks.x86_64-linux.forensic-expansion
nix build .#checks.x86_64-linux.plaso
nix build .#checks.x86_64-linux.editors
nix build .#checks.x86_64-linux.bundle
nix build .#checks.x86_64-linux.profiles
nix eval --impure --json --file checks/nixos.nix
nix eval --impure --json --file checks/home-manager.nix
~~~

The CI on Ubuntu verifies both optional modules, profile installation and the CLI/full bundles, builds the tools and exercises
CLI startup, rule availability, Dissect imports, YARA matching, and non-mutating
Sleuth Kit analysis of a generated NTFS image with an integrity check,
all EZ tool CLI startup checks, actual MFTECmd parsing of a generated NTFS
MFT, a real SQLECmd map query against a generated SQLite database, and a local
Velociraptor VQL query, along with ASCII/UTF-16LE pstrings extraction and
VSS/LinImageMounter CLI and xmount plugin checks. The latter do not exercise
privileged mounting or recover real VSS snapshots.

The expanded checks exercise Python parser imports, FUSE 3 frontend linkage,
CLI startup, bulk feature extraction, SQLite queries, SHA-256 verification,
and Plaso Bodyfile extraction through CSV export. They do not mount actual
evidence or verify every parser against real Windows evidence.
The editor check verifies VS Code CLI startup, packaged ImHex/Trivium GUI
entry points, and actual Trivium CLI CSV import, query and export with a source
integrity check. Interactive GUI functionality requires a desktop session.
Forenix does not yet include Autopsy or a graphical case manager.

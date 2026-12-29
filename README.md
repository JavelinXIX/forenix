<h1 align="center"><img src="assets/logo.png" width="320" alt="Forenix"></h1>

A declarative Windows digital forensics environment powered by Nix and Home Manager.
A companion project to [Malnix](https://github.com/JavelinXIX/malnix), focused on
offline incident investigation rather than malware execution.

[![Nix CI](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml/badge.svg)](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml)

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

Initial platform: `x86_64-linux`. All listed tools are enabled by default.

| Area | Tools | Typical artefacts |
| --- | --- | --- |
| Event logs | Hayabusa, Chainsaw, EvtxECmd | EVTX timelines and detection |
| Windows artefacts | Dissect, Chainsaw | Prefetch, Amcache, Shimcache, SRUM, MFT, LNK, registry hives (coverage depends on the input and plugin) |
| Registry | RegRipper, Hivex, RECmd, rla | Offline Windows registry hives |
| Eric Zimmerman tools | 17 .NET 10 CLI utilities | Windows artefact parsing and structured exports |
| DFIR / VQL | Velociraptor | Local VQL, built-in artefacts, offline investigation |
| Memory | Volatility 3 | Windows memory dumps |
| Disk images | Sleuth Kit, libewf, LinImageMounter | Raw disk images, NTFS, E01; Linux filesystem mounting |
| VSS | vss_carver | Reconstructed shadow snapshot catalogs and stores |
| Strings | pstrings, bstrings | Strings in large memory and disk images |
| Detection and analysis | YARA, DuckDB, jq | File signatures, local SQL, JSON |
| Scripting | Dissect Python, uv | Custom parsers and isolated analysis projects |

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
  };
};
~~~

When using Malnix and Forenix in the same Home Manager profile, disable any
duplicate tools in one of them (such as Hayabusa, YARA or uv) to avoid potential
executable conflicts.

## Standalone usage

~~~sh
nix shell github:JavelinXIX/forenix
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

Volatility 3 uses the Volatility Software License (non-free in Nixpkgs). Forenix
allows that specific package in its own pinned package set; this does not
change system-wide unfree-package policy. Review the upstream license for your
use case, or set `programs.forenix.tools.volatility3.enable = false`.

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
  pyvmdk wheels. The upstream patched libvshadow/vshadowmount required to
  mount the **reconstructed** catalog and store is not included yet;
  ordinary libvshadow does not replace that extension. The carving and
  catalog manipulation tools themselves do not invoke vshadowmount.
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
nix build .#checks.x86_64-linux.bundle
nix eval --impure --json --file checks/home-manager.nix
~~~

The CI evaluates the actual Home Manager module, builds the tools and exercises
CLI startup, rule availability, Dissect imports, YARA matching, and non-mutating
Sleuth Kit analysis of a generated NTFS image with an integrity check,
all EZ tool CLI startup checks, actual MFTECmd parsing of a generated NTFS
MFT, a real SQLECmd map query against a generated SQLite database, and a local
Velociraptor VQL query, along with ASCII/UTF-16LE pstrings extraction and
VSS/LinImageMounter CLI and xmount plugin checks. The latter do not exercise
privileged mounting or recover real VSS snapshots.

Forenix does not yet include MemProcFS, Autopsy, Plaso or a graphical case manager. Full artefact-level validation
against representative Windows images and memory dumps remains future work.

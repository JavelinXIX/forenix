# Forenix

A declarative Windows digital forensics environment powered by Nix and Home Manager.
A companion project to [Malnix](https://github.com/JavelinXIX/malnix), focused on
offline incident investigation rather than malware execution.

[![Nix CI](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml/badge.svg)](https://github.com/JavelinXIX/forenix/actions/workflows/nix-ci.yml)

## Tools

Initial platform: `x86_64-linux`. All listed tools are enabled by default.

| Area | Tools | Typical artefacts |
| --- | --- | --- |
| Event logs | Hayabusa, Chainsaw | EVTX timelines and detection |
| Windows artefacts | Dissect, Chainsaw | Prefetch, Amcache, Shimcache, SRUM, MFT, LNK, registry hives (coverage depends on the input and plugin) |
| Registry | RegRipper, Hivex | Offline Windows registry hives |
| Memory | Volatility 3 | Windows memory dumps |
| Disk images | Sleuth Kit, libewf | Raw disk images, NTFS and E01 images |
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
nix build .#checks.x86_64-linux.bundle
nix eval --impure --json --file checks/home-manager.nix
~~~

The CI evaluates the actual Home Manager module, builds the tools and exercises
CLI startup, rule availability, Dissect imports, YARA matching, and non-mutating
Sleuth Kit analysis of a generated NTFS image with an integrity check.

The initial release does not yet include Eric Zimmerman's tools, MemProcFS,
Autopsy, Plaso or a graphical case manager. Full artefact-level validation
against representative Windows images and memory dumps remains future work.

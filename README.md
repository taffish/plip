# PLIP

PLIP identifies noncovalent contacts in PDB structures and reports protein–ligand and protein–protein interactions.

PLIP is developed by the [PLIP project](https://github.com/pharmai/plip). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `plip` · `3.0.2-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/plip/3.0.2-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/plip) and [GHCR](https://github.com/taffish/plip/pkgs/container/plip).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

PLIP 3.0.2 includes `plip`, a Python API and headless PyMOL support. Local PDB text works offline. PDB identifier lookup contacts RCSB.

Compressed input can fail, and `--pics` can leave partial PNGs and suppress reports even on a successful exit. Generate reports separately. Avoid the optional Open Babel `obgrep` utility on arm64 because it can hang.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

**Before starting**, use plain PDB files and create an empty output directory.
Run reports separately from pictures. The upstream PNG path can prevent reports
from being written even when PLIP exits successfully. See [Known limits](#known-limits)
for three other file and platform hazards.

```sh
taf update
taf install plip 3.0.2-r1
```

## Quick Start

Use a plain PDB file named `complex.pdb` and create an empty `results/` directory in a fresh workspace.

```sh
taf-plip-v3.0.2-r1 plip -f complex.pdb -o results -x -t
```

Check `results/complex_report.xml` and `results/complex_report.txt`; a report can describe an empty site.

## Usage

### Install and check the command

With TAFFISH and a container backend installed, use the indexed version.

```sh
taf install plip 3.0.2-r1
taf-plip --help
taf-plip --version
taf-plip --compile plip --help
taf-plip -- --help
```

The first two queries address the launcher. `--compile` previews the chosen
backend and command. Native help reports PLIP's version. PLIP has no separate
`--version` switch. Use `taf-plip plip` before native options. A leading `--`
ends launcher option parsing and still allows command dispatch.

Launcher `-v` prints the package version. Native `plip -v` sets verbose
logging. A normal run may emit INFO messages without any DEBUG records.
Verbose takes precedence over quiet, which takes precedence over silent.
See the [manual](https://github.com/pharmai/plip/blob/v3.0.2/DOCUMENTATION.md),
[terminal help](docs/help.md) and [structured interface](docs/interface.cwl).

### Sessions, Python and helpers

```sh
mkdir sessions
taf-plip plip -f complex.pdb -o sessions -y --maxthreads 1
taf-plip python3 analyze.py
taf-plip obabel -V
taf-plip pymol -cq check.pml
taf-plip magick -version
taf-plip magick identify -format '%wx%h' probe.png
```

A populated site can yield a `.pse` file named with the structure and site
identifiers. Check it by reopening the session in PyMOL. Only open trusted
sessions and scripts. `--maxthreads` limits parallel visualization workers
and defaults to the CPU count. Use a small positive limit for large inputs.

Save this Python example as `analyze.py` next to `complex.pdb`. It prints a
site count. The two preparation settings are explicit choices for this example.

```python
from plip.basic import config
from plip.structure.preparation import PDBComplex

config.NOHYDRO = True
config.NOFIXFILE = True
structure = PDBComplex()
structure.load_pdb("complex.pdb")
structure.analyze()
print("sites", len(structure.interaction_sets))
```

Use these commands in `check.pml` for a headless load check.

```text
load complex.pdb
count_atoms all
quit
```

The last example inspects an existing PNG. A 2-by-3 image prints `2x3`.
Dimensions alone cannot confirm that PLIP completed rendering. Scripts can
read or change mounted files, start subprocesses or use the network. Inspect
their contents and handle their outputs explicitly.

### TAFFISH help

```sh
taf-plip-v3.0.2-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/plip/3.0.2-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Files, streams and public IDs

Run in a fresh working directory. In these examples `complex.pdb` is a local
PDB structure and `copy.pdb` is another file with a distinct name. The bundled
PLIP test files `1vsn.pdb` and `1h2t.pdb` are under
`/opt/plip/share/testdata/` inside the image. They served as `complex.pdb`
and `pair.pdb` in the examples. A local file must be visible to the container.
Use one source, either `-f FILE...` or `-i ID...`.

```sh
mkdir results batch fetched
taf-plip plip -f complex.pdb -o results -x -t
taf-plip plip -f complex.pdb copy.pdb -o batch -t -z --name sample
taf-plip plip -f - -O -t --nohydro --nofixfile < complex.pdb
taf-plip plip -i 1vsn -o fetched -t
```

* `-x` and `-t` request XML and readable TXT, respectively. With neither
  switch there is no report. For `complex.pdb`, look for `complex_report.xml`
  and `complex_report.txt` in `results`. A report may describe an empty site.
* A repeated identical input path counts once. Distinct paths with duplicate
  default report names need `--name`. It uses the part of the basename before
  the first dot and adds zero-based suffixes for a batch. The second example
  writes `batch/sample_0.txt.gz` and `batch/sample_1.txt.gz`.
* `-O` prints reports to stdout and excludes `-o`. For one parseable XML
  document request one input and `-x` alone. Multiple reports concatenate.
  `-z` compresses reports on disk only. The literal dash reads stdin. Use
  `--rawstring` only for a stream containing escaped characters. Give streamed
  reports an explicit `--name` when saving them.
* `-i` sends the four-character ID to RCSB over HTTPS. The service must
  provide legacy PDB text. The example writes `fetched/1vsn.pdb` and
  `fetched/1vsn_report.txt`. Record the file's date and checksum for reuse.
  Work offline with `-f` on a saved copy when the service is unavailable.

#### Chain and residue groups

Use a structure with chains C and Z. Choose one of these modes per invocation.
`--chains` takes receptor groups first. `--regions` takes the ligand first.
The outer quotes preserve the inner quotes needed by the launcher. Keep both
layers, including around values containing spaces or parentheses. Check
`--compile` if a path contains shell punctuation. Only pass trusted arguments.

```sh
mkdir chains regions peptide intra
taf-plip plip -f pair.pdb -o chains -t --chains "'[[C], [Z]]'"
taf-plip plip -f pair.pdb -o regions -t --regions "'({Z: 5-150}, {C: 29-790})'"
taf-plip plip -f pair.pdb -o peptide -t --peptides Z
taf-plip plip -f pair.pdb -o intra -t --intra Z
```

Each directory should contain `pair_report.txt`. Check the selected identifiers.
PLIP uses the PDB distinction between ATOM and HETATM records. Use a suitable
explicit mode for peptides encoded as standard residues. Verify model IDs,
alternate locations and composite ligands against your input. `--model` starts
at 1. Inspect diagnostics for fallback. Review settings against the native
manual before interpreting geometry or contact counts.

## Technical Details

Release: [v3.0.2-r1](https://github.com/taffish/plip/tree/v3.0.2-r1) · [Package manifest](https://github.com/taffish/plip/blob/b04b40daf89f699391b2d020a857166b77bdd165/taffish.toml) · Image: `ghcr.io/taffish/plip:3.0.2-r1`

<details>
<summary>Package overview</summary>

The `plip` tool provides [PLIP 3.0.2](https://github.com/pharmai/plip/releases/tag/v3.0.2)
through `taf-plip`. Use it to inspect non-covalent contacts in PDB structures,
write XML or text reports, and save PyMOL sessions. The Linux image is
`ghcr.io/taffish/plip:3.0.2-r1` for amd64 and arm64.

</details>

<details>
<summary>Runtime and resources</summary>

The image includes Python 3.13 with NumPy, lxml, PLIP and Open Babel bindings,
Open Babel 3.2.1 runtime plugins and data, headless PyMOL 3.1 and ImageMagick 7.
The command-line tool and Python modules run without an extra installation.
No browser service, interactive desktop, account, GPU, model, reference
database or bulk PDB archive is required. Only explicit `-i` retrieval needs
network access during normal PLIP use. Each requested structure is a project
input. There is no shared downloader or persistent application database.

Allow writable scratch space under `/tmp` for PLIP and rendering. Runtime
libraries may use the home directory for caches. Keep the working directory
writable for outputs and mount inputs at paths the process can read.
Rendering and larger batches can increase memory, CPU and storage use.
Direct smoke tests use disposable working space. A read-only image still
requires writable destinations.

</details>

<details>
<summary>Platform checks</summary>

The app declares no special backend flags. TAFFISH selects the backend and
binds the working directory. To select one explicitly, use, for example,
`TAFFISH_CONTAINER_BACKEND=podman taf-plip plip -f complex.pdb -o results -t`.
Use a fresh `results` directory. The restrictions below describe validation
settings, which the app does not add to your command.

| Backend | Native platform | Direct smoke | Launcher with host files |
| --- | --- | --- | --- |
| Docker | linux/amd64 | Passed with a normal and read-only root | Reports, streams, compression, session reopen and write controls passed |
| Podman | linux/amd64 | Passed in rootless storage with a normal and read-only root | Reports, streams, compression, session reopen and write controls passed |
| Apptainer | linux/amd64 | Passed as a regular user with a read-only SIF | Reports, streams, compression, session reopen and write controls passed |
| Docker | linux/arm64 | Passed with a normal and read-only root | Reports, streams, compression, session reopen and write controls passed |
| Podman | linux/arm64 | Passed in a rootless VM with a normal and read-only root | Reports, streams, compression, session reopen and write controls passed |

The Docker and Podman checks set `--network none` for offline runs. The
additional read-only tests used `--read-only --user 21122:21122 --cap-drop ALL`
with `/tmp` mounted as `--tmpfs /tmp:rw,exec,nosuid,nodev,mode=1777`.
For bound host files the Docker launcher used the caller's UID and GID and
the Podman launcher used `--userns keep-id`. Each checked writing, overwriting
a test file, refusal in a read-only directory and duplicate names. The direct
SIF tests used `--cleanenv --containall --no-mount bind-paths --workdir DIR
--net --network none` with a separate writable scratch directory per call.
The SIF launcher used the same network and scratch restrictions with real
working-directory binds.

The independent smoke commands check source identity, imports, dynamic
libraries, CLI help, reports, stdin/stdout, Python, four grouping modes,
a PyMOL session and a separate ImageMagick read. Smoke does not request
`-p`. The native PNG failure, compressed input failures, file side effects,
quoted arguments and parallel session reopening are checked separately.
Online PDB download was tested separately on both Docker platforms. Other online
backend combinations were not separately validated. No claim is made about
the PLIP web service, scientific accuracy or production-scale workloads.

</details>

## Troubleshooting

### Writes and known limits

PLIP writes to `./` by default. Reports, downloads, prepared structures and
sessions can replace earlier files without prompting. A failed batch may
leave earlier outputs. Isolate runs and keep the source data separately.
Even `-O` permits side files. `--nofix` disables automatic repairs.
`--nofixfile` suppresses a corrected `plipfixed.*` copy alone. PLIP separately
adds polar hydrogens and may write `*_protonated.pdb` using the first part of
the input name. Dotted filenames may collide. `--nohydro` skips this step
and can change report content.

#### Repeated runs

As noted in the [PLIP FAQ](https://github.com/pharmai/plip/blob/v3.0.2/README.md),
default hydrogen addition can give different coordinates and even different
reported contacts for the same input. Preserve the exact input, prepared PDB,
reports, package version and arguments. Compare XML residue content by its
identifiers and attributes. The order and generated row numbers can change.
If a fixed preparation is required, review one prepared copy and reuse it
with `--nohydro` where scientifically appropriate.

#### Known limits

This package runs upstream PLIP and Open Babel without the two downstream
patches carried by 3.0.1-r1. The following risks apply to native and wrapped
calls alike.

| Trigger | What can happen | How to proceed |
| --- | --- | --- |
| `-p` or `--pics`, including `-p -y -x -t` | PLIP passes a whole ImageMagick command as an executable name. A sizing step raises `FileNotFoundError`. A partial PNG and sometimes a session remain, subsequent reports are missing, and the process can exit 0. | Omit `-p`. Generate reports separately, request `-y` and export a picture in PyMOL. Inspect stderr, filenames and contents. |
| `.pdb.gz` or `.zip` input | The parser mixes bytes and text and can raise `TypeError` even with `--nofix`. ZIP selects the first member. | Extract the intended trusted PDB first and pass plain text to `-f`. Report compression with `-z` works independently. |
| Missing `-o` directory | The protonated PDB can be silently lost before PLIP creates the directory for reports. Exit 0 and a valid XML report can both occur. | Create the directory before invoking PLIP and check for a readable PDB. |
| Open Babel 3.2.1 `obgrep` on arm64 | Its option parser stores the end-of-options value in a plain `char` and can hang. | Avoid this auxiliary command. Use a separately verified implementation if needed. PLIP uses the Open Babel library directly. |
| Water bridges and hydrogen-bond direction | Upstream skips four literature checks for water bridges and one for hydrogen-bond direction pending review. | Independently verify these assignments before interpretation. Software checks do not establish scientific accuracy. |

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: GPL-2.0-only.

### Source, licenses and citation

* The TAFFISH packaging is [Apache-2.0](LICENSE). PLIP's
  [v3.0.2 source](https://github.com/pharmai/plip/tree/b0fabc39f253bb308d978b5fc6039bbe13511901)
  is GPL-2.0-only. See its [manual](https://github.com/pharmai/plip/blob/v3.0.2/DOCUMENTATION.md)
  and [changelog](https://github.com/pharmai/plip/blob/v3.0.2/CHANGES.txt).
* [Open Babel 3.2.1](https://github.com/OpenBabel/openbabel/tree/0e94434fa75c9f61095023e3c12e0d5f2ac035ff)
  includes its GPL version 2 license. The exact source archives, licenses and
  provenance are retained under `share/source`, `share/licenses` and
  `share/provenance` in `/opt/plip` and `/opt/openbabel`. The PLIP manual
  and package metadata are under `/opt/plip/share/doc/plip`. Debian components
  retain their own notices in `/usr/share/doc`.
* The small fixtures are taken from the PLIP source tree. See the deposited
  PDB records [1VSN](https://www.rcsb.org/structure/1VSN) and
  [1H2T](https://www.rcsb.org/structure/1H2T) for attribution. Cite the
  structure and publication appropriate to your own data.
* Schake P, Bolz SN, Linnemann K and Schroeder M. PLIP 2025: introducing
  protein-protein interactions to the protein-ligand interaction profiler.
  *Nucleic Acids Research* 53(W1), W463–W465 (2025).
  [DOI 10.1093/nar/gkaf361](https://doi.org/10.1093/nar/gkaf361).

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.

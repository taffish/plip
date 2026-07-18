plip 3.0.1-r1

Purpose:
  Detect non-covalent interactions in PDB structures with PLIP 3.0.1.
  Includes its Python API, Open Babel 3.2.1, headless PyMOL, and ImageMagick.

Usage:
  taf-plip -- --help
  taf-plip -- -f complex.pdb -o plip-results -x -t
  taf-plip -- -i 1vsn -o plip-results -x -t
Examples:
  Local TXT and XML reports:
    taf-plip -- -f complex.pdb -o plip-results -x -t --maxthreads 4

  Named reports without a fixed PDB copy:
    taf-plip -- -f complex.pdb -o out -x -t --name sample01 --nofixfile

  PyMOL session and rendered PNG:
    taf-plip -- -f complex.pdb -o plip-results -x -t -y -p

  Standard input and standard output:
    cat complex.pdb | taf-plip -- -f - -O -t --nohydro

  Contacts between chain groups or residue regions:
    taf-plip -- -f complex.pdb -o chains -t --chains '[[A], [B, C]]'
    taf-plip -- -f complex.pdb -o regions -t \
      --regions '({A: 1-99}, {B: 1-99})'

  Peptide or intrachain contacts:
    taf-plip -- -f complex.pdb -o peptide -t --peptides I
    taf-plip -- -f complex.pdb -o intra -t --intra A

Input modes:
  -f FILE...       Read one or more local PDB files; '-' reads stdin.
  -i PDBID...      Download four-character PDB IDs from RCSB; needs network.

Common options:
  -o DIR           Write output under DIR.
  -O               Print requested TXT/XML reports to stdout.
  -x, --xml        Write XML reports.
  -t, --txt        Write TXT reports.
  -z, --gzip       Gzip-compress TXT and XML reports.
  --name NAME      Set the report filename prefix.
  -y, --pymol      Write PyMOL .pse sessions.
  -p, --pics       Render square PNG interaction images.
  --maxthreads N   Limit parallel visualization workers.
  --nofixfile      Do not write PLIP's fixed/prepared PDB copy.

Key outputs:
  <input>_report.xml/.txt  Default structured and readable reports.
  <name>.xml/.txt          Reports named with --name.
  *.xml.gz/*.txt.gz        Compressed reports selected with -z.
  *.pse and *.png          Visualizations selected with -y and -p.
  fixed PDB copy           Prepared structure unless --nofixfile is used.
Python and command mode:
  taf-plip python3 analysis.py

  The default command is plip. Use taf-plip -- -f ... for option-leading
  arguments, or taf-plip plip -f ... explicitly. TAFFISH reserves -v/--version;
  invoke PLIP verbose mode as taf-plip -- -v -f ....
  Upstream PLIP has no version flag; taf-plip -- --help reports its version.

Network, database, and platform:
  Local files, stdin, reports, Python, PSE, and PNG paths run offline.
  No database, model, account, GPU, or service port is required. Only
  -i PDBID downloads from RCSB. Native amd64 and arm64 images are provided.

Boundaries:
  PLIP uses PDB ATOM/HETATM semantics to distinguish receptors and ordinary
  ligands; peptides encoded as ATOM records need an explicit protein mode.
  Hydrogens, fixing, models, alternate locations, assemblies, and thresholds
  can affect interpretation. This app is not the PLIP web server.

  A retained patch fixes PLIP 3.0.1's ImageMagick subprocess calls for reliable
  PNG crop/padding and errors; interaction detection and thresholds are intact.

Detailed documentation:
  https://github.com/pharmai/plip/blob/v3.0.1/DOCUMENTATION.md
  https://github.com/pharmai/plip/releases/tag/v3.0.1

Wrapper options:
  taf-plip --help       Show this TAFFISH help.
  taf-plip --version    Show TAFFISH package and command version.
  taf-plip --compile    Print generated shell code.
  taf-plip -- ARGS      Pass option-leading arguments to upstream PLIP.

Testing:
  Offline smoke covers real ligand/protein reports, gzip, stdin/stdout, Python,
  PSE/PNG, source identity, and libraries.
  It does not contact RCSB or replace scientific validation on study data.

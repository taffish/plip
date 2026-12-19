PLIP 3.0.2-r1

Inspect non-covalent contacts in PDB structures. Work in a fresh directory.
Create each output directory before use. Check all files, even on exit zero.
Use plain PDB text. Local files and stdin work offline.

Usage:
  taf-plip --help                   Package help
  taf-plip --version                Package version
  taf-plip --compile plip --help    Preview the native help command
  taf-plip -- --help                Native PLIP help and runtime version

  Use taf-plip plip before native flags. A leading -- skips wrapper options
  and still permits command dispatch. Use taf-plip plip -v for verbose logs.
  The launcher reserves -v for its version. PLIP has no --version option.

Examples:
  Save XML and text reports from a local structure
    mkdir results
    taf-plip plip -f complex.pdb -o results -x -t

  Name two reports and compress them
    taf-plip plip -f complex.pdb copy.pdb -o batch -t -z --name sample

  Read PDB text from stdin and print TXT to stdout
    taf-plip plip -f - -O -t --nohydro --nofixfile < complex.pdb

  Download a public PDB entry from RCSB over HTTPS
    taf-plip plip -i 1vsn -o fetched -t

  Select chain groups or regions in a structure with chains C and Z
    taf-plip plip -f pair.pdb -o chains -t --chains "'[[C], [Z]]'"
    taf-plip plip -f pair.pdb -o regions -t --regions "'({Z: 5-150}, {C: 29-790})'"
    taf-plip plip -f pair.pdb -o peptide -t --peptides Z
    taf-plip plip -f pair.pdb -o intra -t --intra Z

  Save headless PyMOL sessions or run a trusted Python script
    taf-plip plip -f complex.pdb -o sessions -y --maxthreads 1
    taf-plip python3 analyze.py

Options and output:
  -f FILE... or -i ID...   Choose one source. A dash reads stdin with -f.
  -o DIR or -O             Use DIR (default ./) or print requested reports.
  -x, -t, -z               Request XML, TXT or both. Gzip affects files only.
  --name PREFIX            Text before the first dot in the basename is used.
  -y, --pymol              Save .pse files for sites with interacting residues.
  --maxthreads N           Positive worker cap for rendering, default CPU count.
  --model N                Positive model number, default 1. Check for fallback.

  complex.pdb gives complex_report.xml and/or complex_report.txt. With --name
  sample the batch above writes sample_0.txt.gz and sample_1.txt.gz. Identical
  input paths collapse. Distinct files with equal stems need --name. Keep
  both layers of quotes in the group examples so each value stays one word.
  Chains take receptor first. Regions take ligand first. Pick one mode only.

  Without -x or -t there is no report. Files may be replaced without prompting.
  Even -O may write files. --nofixfile suppresses a corrected plipfixed copy,
  not the separate *_protonated.pdb. --nohydro skips adding polar hydrogens
  and that PDB copy. This can change results. Preserve originals separately.

Known limits:
  If -o does not exist, PLIP can skip *_protonated.pdb silently, even if it
  creates the directory later for reports. Create it first and check the PDB.
  Direct .gz and .zip reads may fail with a type error, even with --nofix.
  ZIP selects its first member. Extract a trusted PDB first and use -f.
  -p or --pics can leave a partial PNG, hide an ImageMagick sizing error
  despite exit zero, or prevent later reports. Check stderr and all files.
  Run reports separately. Use -y without -p and export from PyMOL instead.
  Avoid obgrep on ARM64. Its option parser may hang. Use a verified build
  separately if needed. Normal PLIP calls use the Open Babel library.
  Default hydrogen addition can change coordinates or contacts between runs.
  Keep inputs, actual prepared copies and reports. Compare XML residue
  content independently of row numbers and order.
  Five literature checks are skipped upstream. Verify water bridges and
  hydrogen-bond direction independently before interpreting these reports.

  Only -i needs RCSB network access and an entry in legacy PDB format.
  No database installation, GPU or server is required. Linux amd64 and arm64
  are targeted. For the full input contract, examples and limitations see
  https://github.com/taffish/plip/blob/v3.0.2-r1/README.md
  https://github.com/pharmai/plip/blob/v3.0.2/DOCUMENTATION.md

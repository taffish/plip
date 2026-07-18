#!/usr/bin/env bash
set -euo pipefail

readonly plip_version="3.0.1"
readonly openbabel_version="3.2.1"
readonly root="/opt/plip"
readonly openbabel_root="/opt/openbabel"
readonly ligand_fixture="${root}/share/testdata/1vsn.pdb"
readonly ppi_fixture="${root}/share/testdata/1hvi.pdb"
readonly plip_source="${root}/share/source/plip/plip-${plip_version}.tar.gz"
readonly plip_sha256="bc9423a713f32b979cb4d32b09cfb5baf38c1f5bed4a9285a9652c67a64ba671"
readonly openbabel_source="${openbabel_root}/share/source/openbabel/openbabel-${openbabel_version}.tar.gz"
readonly openbabel_sha256="e140c25480fe1678d00b9a52462368fa4e7805fba67b12ee496784437f3e239e"

tmp=""

cleanup() {
  if [[ -n "${tmp}" ]]; then
    rm -rf "${tmp}"
    tmp=""
  fi
}

trap cleanup EXIT

new_tmp() {
  cleanup
  tmp="/tmp/taf-plip-${1}-$$"
  mkdir -p "${tmp}"
}

identity() {
  test -s "${root}/share/licenses/plip/GPL-2.0.txt"
  test -s "${openbabel_root}/share/licenses/openbabel/COPYING"
  test -s "${root}/share/provenance/plip/source.txt"
  test -s "${openbabel_root}/share/provenance/openbabel/source.txt"
  echo "${plip_sha256}  ${plip_source}" | sha256sum -c - >/dev/null
  echo "${openbabel_sha256}  ${openbabel_source}" | sha256sum -c - >/dev/null
  python3 - <<'PY'
import importlib.metadata as md
import lxml
import numpy
import pymol
from openbabel import openbabel
from plip.basic import config

assert config.__version__ == "3.0.1", config.__version__
assert md.version("plip") == "3.0.1", md.version("plip")
assert openbabel.OBReleaseVersion() == "3.2.1", openbabel.OBReleaseVersion()
assert tuple(int(part) for part in numpy.__version__.split(".")[:2]) >= (1, 24)
assert lxml.__version__
assert pymol.cmd.get_version()[0].startswith("3.1"), pymol.cmd.get_version()
print("PLIP 3.0.1; Open Babel 3.2.1; PyMOL available")
PY
  magick -version 2>&1 | grep -F 'ImageMagick 7.' >/dev/null
}

interfaces() {
  local output
  output="$(plip --help 2>&1)"
  printf '%s\n' "${output}" | grep -F 'The Protein-Ligand Interaction Profiler (PLIP) Version 3.0.1' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--chains' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--regions' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--peptides' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--intra' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--pymol' >/dev/null
  printf '%s\n' "${output}" | grep -F -- '--pics' >/dev/null
  python3 -c 'from plip.structure.preparation import PDBComplex; from plip.exchange.report import StructureReport; from plip.visualization.visualize import visualize_in_pymol'
}

reports() {
  new_tmp reports
  plip \
    -f "${ligand_fixture}" \
    -o "${tmp}" \
    -x \
    -t \
    --name plip_smoke \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/plip_smoke.xml"
  test -s "${tmp}/plip_smoke.txt"
  grep -F '<report>' "${tmp}/plip_smoke.xml" >/dev/null
  grep -F 'Prediction of noncovalent interactions' "${tmp}/plip_smoke.txt" >/dev/null
  plip \
    -f "${ligand_fixture}" \
    -o "${tmp}" \
    -x \
    -t \
    -z \
    --name plip_compressed \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/plip_compressed.xml.gz"
  test -s "${tmp}/plip_compressed.txt.gz"
  python3 - "${tmp}/plip_compressed.xml.gz" "${tmp}/plip_compressed.txt.gz" <<'PY'
import gzip
import pathlib
import sys

xml = gzip.open(pathlib.Path(sys.argv[1]), "rt", encoding="utf-8").read()
text = gzip.open(pathlib.Path(sys.argv[2]), "rt", encoding="utf-8").read()
assert "<report>" in xml
assert "Prediction of noncovalent interactions" in text
PY
}

stdin_report() {
  new_tmp stdin
  plip \
    -f - \
    -O \
    -t \
    --nohydro \
    --nofixfile \
    --maxthreads 1 \
    --silent \
    < "${ligand_fixture}" \
    > "${tmp}/stdout.txt"
  test -s "${tmp}/stdout.txt"
  grep -F 'Prediction of noncovalent interactions' "${tmp}/stdout.txt" >/dev/null
  grep -F 'NFT:A:283' "${tmp}/stdout.txt" >/dev/null
}

python_api() {
  python3 - "${ligand_fixture}" <<'PY'
import sys
from plip.basic import config
from plip.structure.preparation import PDBComplex

config.NOHYDRO = True
config.NOFIX = True
mol = PDBComplex()
mol.load_pdb(sys.argv[1])
mol.analyze()
sites = [site for site in mol.interaction_sets if site.startswith("NFT:")]
assert sites, mol.interaction_sets.keys()
assert mol.interaction_sets[sites[0]].interacting_res
print(sites[0])
PY
}

protein_interactions() {
  new_tmp ppi
  plip \
    -f "${ppi_fixture}" \
    -o "${tmp}" \
    -t \
    --name chains \
    --chains '[[A], [B]]' \
    --nohydro \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/chains.txt"
  grep -F 'Prediction of noncovalent interactions' "${tmp}/chains.txt" >/dev/null
  plip \
    -f "${ppi_fixture}" \
    -o "${tmp}" \
    -t \
    --name regions \
    --regions '({A: 1-99}, {B: 1-99})' \
    --nohydro \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/regions.txt"
  grep -F 'Prediction of noncovalent interactions' "${tmp}/regions.txt" >/dev/null
  plip \
    -f "${ppi_fixture}" \
    -o "${tmp}" \
    -t \
    --name peptide \
    --peptides B \
    --nohydro \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/peptide.txt"
  grep -F 'Prediction of noncovalent interactions' "${tmp}/peptide.txt" >/dev/null
  plip \
    -f "${ppi_fixture}" \
    -o "${tmp}" \
    -t \
    --name intra \
    --intra A \
    --nohydro \
    --nofixfile \
    --maxthreads 1 \
    --silent
  test -s "${tmp}/intra.txt"
  grep -F 'Prediction of noncovalent interactions' "${tmp}/intra.txt" >/dev/null
}

visualization() {
  new_tmp visualization
  if ! plip \
      -f "${ligand_fixture}" \
      -o "${tmp}" \
      --pymol \
      --pics \
      --nohydro \
      --nofixfile \
      --maxthreads 1 \
      --silent \
      > "${tmp}/plip.stdout" \
      2> "${tmp}/plip.stderr"; then
    cat "${tmp}/plip.stdout" >&2
    cat "${tmp}/plip.stderr" >&2
    return 1
  fi
  if grep -E 'Traceback|FileNotFoundError|CalledProcessError' \
      "${tmp}/plip.stdout" "${tmp}/plip.stderr"; then
    return 1
  fi
  local pse png dimensions width height
  pse="$(find "${tmp}" -maxdepth 1 -type f -name '*.pse' -print -quit)"
  png="$(find "${tmp}" -maxdepth 1 -type f -name '*.png' -print -quit)"
  test -n "${pse}"
  test -s "${pse}"
  test -n "${png}"
  test -s "${png}"
  dimensions="$(magick "${png}" -ping -format '%w %h' info:)"
  width="${dimensions%% *}"
  height="${dimensions##* }"
  test "${width}" -gt 0
  test "${width}" = "${height}"
  python3 - "${png}" <<'PY'
import pathlib
import sys

assert pathlib.Path(sys.argv[1]).read_bytes()[:8] == b"\x89PNG\r\n\x1a\n"
PY
}

case "${1:-all}" in
  identity) identity ;;
  interfaces) interfaces ;;
  reports) reports ;;
  stdin) stdin_report ;;
  python) python_api ;;
  ppi) protein_interactions ;;
  visualization) visualization ;;
  buildtime)
    identity
    interfaces
    reports
    ;;
  all)
    identity
    interfaces
    reports
    stdin_report
    python_api
    protein_interactions
    visualization
    ;;
  *)
    printf 'unknown PLIP smoke mode: %s\n' "$1" >&2
    exit 2
    ;;
esac

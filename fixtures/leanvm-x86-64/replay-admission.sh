#!/usr/bin/env bash
set -euo pipefail
unset CDPATH

fixture=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo=$(cd -- "$fixture/../.." && pwd -P)

stub_digest=a383fe100af5c52ec26dbe1efefa26aaef55111e026c76caad752aba6e43324e

if (($# == 0)); then
    check_encoding=0
elif [[ $# == 1 && $1 == --encoding ]]; then
    check_encoding=1
else
    printf 'Usage: %s [--encoding]\n' "$0" >&2
    exit 2
fi

proof_build=$(mktemp -d)
proof_build=$(cd -- "$proof_build" && pwd -P)
trap 'rm -rf -- "$proof_build"' EXIT
cp -- "$fixture"/{StackTable,AdmissionGuards,TableStateBridge,CallSetup,AdmissionImage,AdmissionFragment,CaseArgumentBridge,CaseSelection,StockStubText,StackWindow,AdmissionRun,StubFileBinding,EntrySetup}.lean \
    "$proof_build/"
(
    cd -- "$proof_build"
    if ! sha256sum --check --strict <<'SHA256'; then
f78f585ebe895e06f2e2d1c0d146c62f66aad921ec3ae193de00f09a1c38b192  StackTable.lean
01079a19445b90865f1d2a737a9692fc489432c91ae0aaf84fdce9c9ffc59299  AdmissionGuards.lean
6752a6f118bb8bc19159e28cf986db370a02070c57bea8639bfd3edb235a2a7f  TableStateBridge.lean
62ff22f79d73eba0e00ea6649c8614228f2d91960df20c34e5196cdc38e41402  CallSetup.lean
629b390f1baede98781528280035117823bf62b2d94b4268d2f714f2ddf898f9  AdmissionImage.lean
40dfa46da5f673d5acd852c0480592e0aa6a318393e4aa0e16a5f6b76caa4ac5  AdmissionFragment.lean
11c8cd12e19454f544e8320ad2fd56129404353a029eb0c91be4f803b093c01b  CaseArgumentBridge.lean
ae0ec8199d326274880ef7906c3b43dd6d3e4441805a0409b086d1abd5761d23  CaseSelection.lean
081c3692f3a54dc315d46c5c84b7eaec6f5e1d2dbfa624a832707fd91938be4b  StockStubText.lean
63c5e1e18468369b0b88fdc89535f9de24cfe8156290bd8995ef29e9ebcdf612  StackWindow.lean
95ddb02c7e5adb33617332d2a0dfe273fdc45bc94c8d56e1df321e4faa4339ec  AdmissionRun.lean
a8570410eba01eeba62e8a0d8c91489fb3e8180f9e2d6f3aa3ef59e9b3174bba  StubFileBinding.lean
ee8feafe064af5c0139b4360241f0eb57f6d19370653db45470927b521b379c7  EntrySetup.lean
SHA256
        printf 'Admission replay requires the pinned fixture sources.\n' >&2
        exit 1
    fi
)
if ((check_encoding)); then
    cp -- "$fixture/AdmissionEncodingReplay.lean" "$proof_build/"
    (
        cd -- "$proof_build"
        sha256sum --check --strict <<'SHA256'
cb4af8aeb15a3c7d6b8ddb19a0ead79a3e3716c28c8c9ce3ee2275a7afae0496  AdmissionEncodingReplay.lean
SHA256
        if ! grep -qF "let expected := \"$stub_digest\"" AdmissionEncodingReplay.lean; then
            printf 'The encoding replay must use the pinned stub digest.\n' >&2
            exit 1
        fi
    )
fi

cd -- "$repo"
expected_pin=leanprover/lean4:nightly-2026-09-21
expected_commit=ca39d2bc730f0382e4897ce314b93a4f168ff15e
if [[ $(<lean-toolchain) != "$expected_pin" ]]; then
    printf 'Expected lean-toolchain to pin %s\n' "$expected_pin" >&2
    exit 1
fi
if ! lean_on_path=$(command -v lean); then
    printf 'Install %s and put lean on PATH before replaying the proofs\n' "$expected_pin" >&2
    exit 1
fi
elan_cmd=$(dirname -- "$lean_on_path")/elan
if [[ -x $elan_cmd ]] && cmp -s -- "$lean_on_path" "$elan_cmd"; then
    installed=$("$elan_cmd" toolchain list)
    selected_pin=
    while read -r name _; do
        case $name in
            "$expected_pin"|leanprover/lean4-nightly:nightly-2026-09-21)
                selected_pin=$name
                break
                ;;
        esac
    done <<< "$installed"
    if [[ -z $selected_pin ]]; then
        printf 'Install %s before replaying the proofs\n' "$expected_pin" >&2
        exit 1
    fi
    toolchain=$("$elan_cmd" run "$selected_pin" lean --print-prefix)
else
    toolchain=$("$lean_on_path" --print-prefix)
fi
lean_cmd=$toolchain/bin/lean
lake_cmd=$toolchain/bin/lake
version=$("$lean_cmd" --version)
if [[ $version != *"commit $expected_commit,"* ]]; then
    printf 'Expected Lean %s (%s)\nFound: %s\n' "$expected_pin" "$expected_commit" "$version" >&2
    exit 1
fi

cat > "$proof_build/ReplayAxioms.lean" <<'LEAN'
import Lean
import AdmissionFragment
import TableStateBridge
import StockStubText
import StackWindow
import AdmissionRun
import StubFileBinding
import EntrySetup

open Lean Elab Command LeanVM.Admission

run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  let env ← getEnv
  let entryPoints := #[``provisionalAdmissionEventually, ``stockTableLoadOfMappedFile,
    ``admissionThenCall, ``stockAdmissionGuardPlacements, ``stockAdmissionFragmentPlacement,
    ``stockCaseInputOfMappedFile, ``stockCaseSelectionEventually, ``stockStubTextAdmissionPlacement,
    ``stockStackWindowEventually, ``stockStubTextStackWindowThenSelection,
    ``stockAdmissionRunEventually, ``stockStubTextAdmissionOutcome, ``stockHostAtSatisfiable,
    ``stockStubTextAdmissionAvoidsFixture, ``stockStubAdmissionSlice, ``stockStubFilePlacements,
    ``stockStubFileAdmissionOutcome, ``stockCliSelectionEventually, ``stockSetupChecksOutcome,
    ``provisionalSetupCallSatisfiable, ``stockCliSetupEventually, ``stockSetupDoneHostAt,
    ``stockEntryOutcome, ``stockStubFileEntryOutcome, ``stockEntrySatisfiable,
    ``stockEntryFileSatisfiable, ``stockSetupDoneSatisfiable, ``stockEntrySucceeds,
    ``stockEntryMemRequestsFree]
  let proofModules ← entryPoints.mapM fun name => do
    let some (.thmInfo _) := env.find? name
      | throwError "Required replay entry point {name} must be a theorem"
    let some index := env.getModuleIdxFor? name
      | throwError "Missing replay theorem {name}"
    pure index
  let mut count : Nat := 0
  for (name, info) in env.constants do
    let some index := env.getModuleIdxFor? name | continue
    unless proofModules.contains index && !isPrivateName name do continue
    match info with
    | .thmInfo _ | .axiomInfo _ =>
      let axioms ← collectAxioms name
      let unexpected := axioms.filter fun axiomName => !allowed.contains axiomName
      unless unexpected.isEmpty do
        throwError "{name} depends on unexpected axioms: {unexpected.toList}"
      count := count + 1
    | _ => pure ()
  logInfo m!"The {count} public theorem declarations use only standard axioms."
LEAN

cat > "$proof_build/ReplayStubBytes.lean" <<'LEAN'
import StubFileBinding

#eval IO.FS.writeBinFile "stub.text" ⟨LeanVM.Admission.stockStubBytes.toArray⟩
LEAN

unset LEAN_PATH LEAN_SRC_PATH
targets=(Kraken.X64.OmniSemantics Kraken.X64.Parser)
if ((check_encoding)); then
    targets+=(Kraken.X64.PrintATT)
fi
"$lake_cmd" --no-cache build "${targets[@]}"
"$lake_cmd" env bash -eu -c '
    proof_build=$1
    lean_cmd=$2
    export LEAN_PATH="$proof_build${LEAN_PATH:+:$LEAN_PATH}"
    options=(--root="$proof_build" -DautoImplicit=false -DrelaxedAutoImplicit=false -DwarningAsError=true)
    for module in StackTable AdmissionGuards TableStateBridge CallSetup AdmissionImage AdmissionFragment CaseArgumentBridge CaseSelection StockStubText StackWindow AdmissionRun StubFileBinding EntrySetup; do
        "$lean_cmd" "${options[@]}" -o "$proof_build/$module.olean" "$proof_build/$module.lean"
    done
    "$lean_cmd" "${options[@]}" "$proof_build/ReplayAxioms.lean"
    (
        cd -- "$proof_build"
        "$lean_cmd" "${options[@]}" ReplayStubBytes.lean
        printf "%s  stub.text\n" "$4" | sha256sum --check --strict --quiet
    )
    printf "The 555 Lean stub bytes match the pinned linked stub digest.\n"
    if [[ $3 == 1 ]]; then
        TMPDIR="$proof_build" "$lean_cmd" "${options[@]}" "$proof_build/AdmissionEncodingReplay.lean"
    fi
' _ "$proof_build" "$lean_cmd" "$check_encoding" "$stub_digest"

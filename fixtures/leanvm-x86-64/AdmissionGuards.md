# Admission guard proof

AI disclosure. Codex wrote `AdmissionGuards.lean` and this note from the linked admission instructions, Kraken's semantics, and the existing table generator. It ran the pinned Lean replay and checked the theorem dependencies.

`provisionalAdmissionEventually` composes the guards with a continuation at the exact successor state. The theorem assumes the instruction placements and resolved branch targets. For a length below 98, it assumes that the eight-byte memory load yields the entry from `StackTable.lean`.

`provisionalAdmissionSuccessorPc` gives the three outcomes. Lengths up to 96 reach the next admission block at `0x4003f3`. Length 97 reaches the budget rejection at `0x4004fa`. The range guard sends lengths of 98 and above directly to `0x400501`. The frame theorem gives the exact general-purpose register record and preserves the vector registers, Direction Flag, and data memory. The successor definition gives the compare flags.

For an in-range length `n`, `tableCmpReadStep` exposes the read effect for `[0x4049f8 + 8*n, 0x4049f8 + 8*n + 8)`. `Effects.All` invokes the continuations of the access effects without checking page permissions. Lifting the proof to the linked ELF requires evidence that the loader maps the table span with read permission and the guards with execute permission. The ELF must also supply the instruction and table bytes for the theorem's premises.

## Stock admission instruction rows

`AdmissionImage.lean` pairs the 16 exact stock instruction byte sequences with the sized directives from `AdmissionGuards.lean` and `CallSetup.lean`. Lean checks the starts and sizes and that the sequential instruction ends reach `0x400449` without a gap. The two conditional branches and direct call compute their targets by sign-extending the encoded 32-bit displacement and adding it to the instruction end. [Stock ELF checks](https://github.com/Verified-zkEVM/kraken/pull/15)

`stockAdmissionFileBytesAt` derives each stock row's bytes from a single file-slice equality. Its reader translates from virtual address `0x4003d1` to file offset `0x3d1` and checks that each read fits within the slice. `stockAdmissionPlacementOfFile` combines the file premise with the placements of the paired Kraken directives and the two branch labels. The guard and call-setup lemmas use that witness to supply their existing premises. The other 13 rows use the listed byte-to-directive pairs. ELF load permissions and correspondence between the typed executable and the loaded code remain obligations for the linked proof.

The concatenated Lean rows matched 120 bytes at file offset `0x3d1` in both stock images. To repeat the extraction, set `replay` to the directory containing the images checked by the stock ELF replay. Both hashes should be `91a8347d0d94e2faa16fd54d31962bdb0df82e5932c31883793e4005b113dea4`.

```sh
for linker in ld.bfd ld.lld; do
    dd if="$replay/$linker.elf" bs=1 skip=$((0x3d1)) count=120 status=none | sha256sum
done
```

## Construct the stock admission fragment

`stockAdmissionFragmentOfSlice` accepts exactly the 120 stock bytes and constructs an `Executable` from the 16 modeled rows. `stockAdmissionFragmentPlacement` proves that accepting the file slice yields all 16 directive lookups and both rejection-label bindings in `StockAdmissionPlacement`. The constructor uses the curated byte-to-directive pairs.

The zero-filled gaps after the last instruction are data placeholders used to position the two labels. The theorem covers the fragment's layout. The full linked proof still needs the continuation code at both rejection labels and at the call target. It also needs the loader, runtime state, and permissions arguments for the actual ELF.

The pinned Lean replay checks that the constructor accepts the exact slice and rejects a 119-byte prefix and a changed first byte. A separate replay checked acceptance of the extracted slice from both stock images.

AI disclosure. Codex wrote `AdmissionFragment.lean`, the replay pin, and this section from the curated rows and the existing placement lemmas.

## Read the stock case arguments

The 11 case records start at virtual address `0x403000` and file offset `0x3000`, with a 32-byte stride. The first 16 bytes of each record hold its input pointer and length. Both stock ELFs put the records in a file-backed, read-only `PT_LOAD`. [Stock image checker and replay](https://github.com/Verified-zkEVM/kraken/tree/dcd2b13b1c0b2f42c29962cad454c1b244de0e20/fixtures/leanvm-x86-64)

`stockCaseArgumentSpan` proves the address and file-offset calculation for each record. `stockCaseLoadsOfMappedFile` assumes that the file contains the stock words and that Kraken's memory reads return those file bytes. It derives unsigned `Mem.loadInt` results for both fields. `stockCaseInputOfMappedFile` supplies the call-setup pointer read when R12 selects the record.

The linked proof must establish the loader's mapping and read permissions. The selector proof below uses the length read to reach the range guard. The input bytes and P7's entry conditions for the region named by the pointer remain open. [leanVM tracker](https://github.com/leanEthereum/leanVM/issues/881)

The 176 argument bytes matched the Lean words in both images. Set `replay` to the stock replay's output directory. Both hashes should equal `4a6d830b92de6037d8444e1a16c094ab907a77d487df90aa63c975edf874e49b`.

```sh
for linker in ld.bfd ld.lld; do
    for index in $(seq 0 10); do
        dd if="$replay/$linker.elf" bs=1 skip=$((0x3000 + 32 * index)) count=16 status=none
    done | sha256sum
done
```

The stock replay checks the ELF segment layout and rejects a changed case-zero pointer. Set `checker` to `check-image.py` from the pinned stock replay. Run the length control once for each linker. Each run should fail with `case 0 pointer or length differs`.

```sh
linker=ld.bfd
scratch=$(mktemp -d)
changed="$scratch/$linker-length.elf"
cp "$replay/$linker.elf" "$changed"
printf '\001' | dd of="$changed" bs=1 seek=$((0x3008)) conv=notrunc status=none
python3 -I "$checker" --stock-admission "$replay/stack-table.bin" "$changed" \
    "$replay/$linker-small.elf" "$replay/$linker-inspect.elf"
```

AI disclosure. Codex wrote `CaseArgumentBridge.lean`, the runner changes, and this section from the linked case records and the call-setup proof. Codex extracted both images' argument words, checked their equality to the Lean words, and replayed separate pointer and length mutations.

## Select the case record and load its length

`stockCaseSelectionEventually` takes four typed instruction placements starting at `0x4003be` and assumes RBX holds a valid case index. It uses the case record's exact file bytes and the memory premise from `CaseArgumentBridge.lean`. The theorem composes with a continuation at `0x4003d1` with the record address in R12 and the corresponding length in RDX. The proof covers every modeled choice of the two undefined shift flags. ADD replaces those flags before the length load.

`stockCaseLengthReadEffects` exposes the eight-byte read of the length field. The loader must establish the memory mapping and the required read and execute permissions. The caller's argument parsing and checks must establish the initial RBX value. Linking this theorem to the ELF requires the four typed placements to correspond to the loaded code.

Both stock ELF files match the 19 bytes in the encoding replay at file offset `0x3be`. Set `replay` to the output directory from the pinned stock replay. Both hashes should equal `e647c4082719d228a96739153347a36eef9327362d9622b06e087e55be91418b`.

```sh
for linker in ld.bfd ld.lld; do
    dd if="$replay/$linker.elf" bs=1 skip=$((0x3be)) count=19 status=none | sha256sum
done
```

The `--encoding` replay prints and reassembles the four modeled directives, checks their boundaries, and compares all 19 bytes. An operand control replaces the modeled shift count of five with four. It checks that only that instruction's bytes change.

AI disclosure. Codex agents wrote `CaseSelection.lean`, the replay changes, and this section from the stock disassembly and the case-argument proof. They extracted the selector bytes from both linked images and ran the proof and encoding replays.

## Lay out the full stock entry stub

`stockStubText` lays out the stock `_start` stub from `0x4002f0` through `0x40051b` (exclusive). This 555-byte range contains 109 instructions and uses the normal replay variant. Its selector, guard, and call-setup directives reuse the existing proof inputs. `stockStubTextCaseSelectionAt` establishes the four selector placements. Given the exact admission file slice, `stockStubTextAdmissionPlacement` supplies the 16 admission placements and both rejection labels. [Stock image checker and replay](https://github.com/Verified-zkEVM/kraken/tree/dcd2b13b1c0b2f42c29962cad454c1b244de0e20/fixtures/leanvm-x86-64)

The transfer lemmas compare an accepted admission fragment with an executable satisfying `StockAdmissionPlacement`. They prove equality of the raw step effects at the 16 shared addresses and equality of the two label resolutions. The file slice and placement premises remain explicit.

The stub layout uses raw bytes at these sites. Executing them requires separate instruction semantics and host contracts.

| Instruction | Virtual addresses |
| --- | --- |
| `syscall` | `0x400337`, `0x400366`, `0x400388`, `0x400519` |
| `repz cmpsq` | `0x4004ea` |

The comparison covers the stub's byte range within `.text`. That ELF section also contains code from the X1 object. CLI parsing, syscall behavior, the return checks, and the X1 code remain outside the execution proofs in this section.

The `--encoding` replay checks the directive boundaries and the SHA-256 digest of all 555 reassembled bytes. It rejects remaining relocations. The full-stub control changes the CLI selector subtraction from 48 to 49 and checks that only that row's bytes differ.

Set `replay` to the stock replay's output directory. For both linkers, `readelf` should show a readable, executable `PT_LOAD` starting at virtual address `0x400000` and file offset zero. Its file-backed range should cover `[0x4002f0, 0x40051b)`. The corresponding bytes begin at file offset `0x2f0`. Both digests should equal `a383fe100af5c52ec26dbe1efefa26aaef55111e026c76caad752aba6e43324e`.

```sh
for linker in ld.bfd ld.lld; do
    image="$replay/$linker.elf"
    readelf -lW "$image"
    dd if="$image" bs=1 skip=$((0x2f0)) count=555 status=none | sha256sum
done
```

AI disclosure. Codex agents wrote `StockStubText.lean`, the full-stub encoding replay, the runner changes, and this section. They used the stock disassembly, the checked directive lists, and the existing printer replay. They compared both linked byte ranges and replayed the proof and encoding checks.

## Check the stack window

`stockStackWindowEventually` covers the seven instructions from `0x400393` to the selector at `0x4003be`. It takes the typed placements in `StockStackWindowAt`. With the stock immediates, both `jb` branches fall through for every machine state, so the stock path does not need the `reject_stack` label. The continuation starts at `stockStackWindowSuccessor s`. That state sets R13 to `0x10011000` by a zero-extending 32-bit write, sets RCX to `0xfff8`, and clears all six status flags. `stockStackWindowSuccessorFrame` shows that the other general-purpose registers, the vector registers, the Direction Flag, and data memory are unchanged.

`stockStackWindowStackTop` gives the R13 value that the `stackTop` premises of `callSetupEventually` and `admissionThenCall` in `CallSetup.lean` require. `stockStackWindowSelectionStackTop` shows that the selector keeps R13, so the `stackTop` premise of `admissionThenCall` holds at `0x4003d1`. `stockStackWindowRcx` checks the window arithmetic. RCX holds `stack_top - 8 - stack_base`, the bytes below the return-address slot at `0x10010ff8`. The guard requires the `0x4000` budget to fit there, so the budget and the eight-byte return address fit in `[stack_base, stack_top)`.

`stockStubTextStackWindowAt` derives the seven placements from `stockStubText`. `stockStubTextStackWindowThenSelection` composes the window with `stockCaseSelectionEventually`. It runs from `0x400393` to a continuation at `0x4003d1` under the selector's existing premises.

The negative control replaces the `stack_top` immediate with `0x10002000`, the value in the small-stack image built with `stack_size=0x1000`. RCX then holds `0xff8`, below the budget, and the second `jb` reaches `reject_stack`. The control proves the placements and binds `reject_stack` to `0x4004f3` in the changed text. It changes only that row of `stockStubText`. The small image's other immediates are not modeled.

`stockStackWindowEventually` holds for every machine state at `0x400393`. Reaching `0x400393` from the loader is not proved. The command-line section below covers the earlier `mmap` and `mprotect` calls under a provisional host-call premise. It does not show that `[stack_base, stack_top)` is writable. The block itself does not access memory. Linking the theorem to the ELF requires the loader correspondence for the seven instructions. The `--encoding` replay already compares their bytes as part of the 555-byte stub.

AI disclosure. Claude Code agents wrote `StackWindow.lean`, the replay changes, and this section from the stock stub source, the linked stub model, and Kraken's semantics. They also updated two cross-references in the replay section. A separate agent reviewed the change. It assembled the stub with GNU `as` to check the addresses, immediates, and the small-stack immediate, recomputed the flags, ran mutation checks, and reran the proof and encoding replays.

## Compose the admission path

`AdmissionRun.lean` composes the stack window, the case selector, the admission guards, and the call setup into one run from `0x400393`. `StockHostAt file s index` collects the premises on the machine state `s` and the mapped file bytes for a case index below 11.

| Field | Use |
| --- | --- |
| `selector` | RBX holds the case index. The selector shifts and adds it to form the record address. |
| `caseFile`, `caseMapped` | The file holds the selected record's pointer and length words, and memory reads at the record return those bytes. The selector loads the length into RDX. The call setup loads the pointer into RSI. |
| `tableFile`, `tableMapped` | The file holds the 784 table bytes at offset `0x49f8`, and memory at `0x4049f8` returns them. Only lengths below 98 use these fields. |
| `selectedSlot`, `returnSlot` | Memory holds eight bytes at the `selected_case` slot `0x405028` and at the return slot `0x10010ff8`. The write steps in `CallSetup.lean` require them. Only admitted lengths use these fields. |

No premise constrains RCX, RDX, RSP, R12, R13, or the status flags at `0x400393`. The window sets R13, RCX, and the flags. The selector sets R12 and RDX before the guards read them.

`stockAdmissionRunEventually` holds for any executable `e` with the placements in `StockStackWindowAt`, `StockCaseSelectionAt`, and `StockAdmissionPlacement`. Let `n` be the selected case length `(stockCaseLength index).toNat`. The theorem takes two continuations. For `n ≤ 96`, the run continues from `stockFixtureEntry s index` at the fixture entry `0x400120`. For `n > 96`, it continues from `stockRejection s index`. `stockAdmissionRunOutcome` closes both continuations with a three-way postcondition. Lengths up to 96 reach `stockFixtureEntry`. Length 97 reaches `reject_input` at `0x4004fa`. Lengths of 98 and above reach `reject_range` at `0x400501`. `stockStubTextAdmissionRun` and `stockStubTextAdmissionOutcome` state both forms for `stockStubText`.

The main theorem uses continuations because the existing pieces use them. A later proof of the fixture body or of the exit paths can start from the exact successor state. The three-way form follows by stopping both continuations immediately.

The same `n` governs every step. The selector loads it into RDX. The range guard compares RDX with 98. The budget guard reads the table entry at `0x4049f8 + 8n`, and `stockHostTableEntry` gives its value `4096 + 128n`. The call setup leaves RDX unchanged. `stockFixtureEntryAbi` gives the fixture entry state with RDI `0x405008` (`result`), RSI the case pointer, RDX the case length, RSP `0x10010ff8`, and return address `0x400449` in the return slot. `stockCaseAdmitted` classifies the 11 stock cases. Cases 5, 6, and 7 are rejected, and only case 5 fails the budget guard.

`Eventually` does not record the states that a run passes through. `stockStubTextAdmissionAvoidsFixture` therefore restates the outcome for a step relation that also requires the current address to differ from `0x400120`. `stockStubText` has no code at `0x400120`. The proof runs the general theorem on a copy of `stockStubText` that places a data block starting at `0x400120`. Kraken gives a step from that address no successor. `eventuallyAvoiding` transfers the run back to `stockStubText`. A rejected run therefore reaches its rejection label without executing `0x400120`. An admitted run reaches `0x400120` only as its final state. This statement covers `stockStubText` only. The placement premises of the general theorem say nothing about the code at `0x400120`.

`stockHostAtSatisfiable` shows that the host premises are consistent. `stockHostFile` is a `0x5030`-byte file with the 120 admission bytes at offset `0x3d1`, the 11 case records at `0x3000`, and the table at `0x49f8`. `stockHostState index` maps the file at virtual address `0x400000`, stores eight zero bytes at the return slot, and sets RBX to the index. The theorem proves `StockHostAt stockHostFile (stockHostState index) index` for every index. An example applies `stockStubTextAdmissionOutcome` to this state. The stub theorems take their admission placements from `stockHostFile`. The run uses only the directive and label fields of those placements. The witness only shows that the premises are consistent. It is not the loader's image. `stockHostFile` is zero outside the three byte ranges and is not the linked ELF. `stockHostState` backs the `selected_case` slot with file bytes instead of zero-filled `.bss`, and it stores the return slot without modelling the stack mapping.

The following obligations remain open.

- The stub's argument checks, its `mmap` and `mprotect` calls, and the loader must produce a state satisfying `StockHostAt`. The command-line section below proves the argument checks for every state in which `argc`, `argv[1]`, and the selector byte are readable, and the result checks between the calls for every machine state. Only the composition across the three calls rests on a provisional host-call premise. The loader remains unproved.
- Kraken does not check page permissions. The loader must still give read access to the case records and the table, write access to the `selected_case` slot, and execute access to the stub. The return slot lies in the stack that `mprotect` opens.
- The linked ELF must be bound to an `Executable` that satisfies the three placement structures.
- The fixture body at `0x400120`, the checks after the call returns, and the exit paths are not covered.
- The table entries are the provisional values from `StackTable.lean`.

AI disclosure. Claude Code agents wrote `AdmissionRun.lean`, the replay changes, and this section. They also updated the audit sentence in the replay section. They composed the existing public theorems, compiled the module with the pinned Lean toolchain, and ran `replay-admission.sh` with and without `--encoding`. The replay audit reported only standard axioms. A separate Claude Code agent reviewed the change. It checked the thresholds, case lengths, and addresses against the stub source, the linker script, and the existing modules, ran eight mutation checks, and reran both replays. The coordinating session then clarified the witness and avoidance paragraphs.

## Bind the stub to its file bytes

`StubFileBinding.lean` records the 555 linked stub bytes as `stockStubBytes`, one instruction per line. `stockStubBytesLength` checks the length. Virtual address `0x4003d1` lies `0xe1` bytes after `0x4002f0`, and `stockStubAdmissionSlice` proves that the 120 bytes at stub offset `0xe1` are `stockAdmissionBytes`. `stockStubCaseSelectionSlice` proves that the 19 bytes at stub offset `0xce` (virtual address `0x4003be`) are the selector bytes listed in `AdmissionEncodingReplay.lean`. That list is private to the encoding replay, so the theorem repeats its bytes. No existing module lists bytes for the stack window.

`stockStubOfSlice` returns `some stockStubText` when its argument equals `stockStubBytes` and `none` otherwise. It does not decode the bytes. It returns the curated executable. Let `stub` be `(file.drop 0x2f0).take 555`. If `stockStubOfSlice stub = some e`, then `stockStubFilePlacements` proves `StockStackWindowAt e`, `StockCaseSelectionAt e`, and `StockAdmissionPlacement e (readStockAdmissionFile file)`. `stockStubFileAdmissionSlice` derives the 120-byte admission slice at file offset `0x3d1` from the stub slice, so the admission byte reads come from the same file. `stockStubFileAdmissionRun` and `stockStubFileAdmissionOutcome` state the continuation and three-way forms of the composed run for `e` under `StockHostAt file s index`. Their proofs take the admission placement from `file` instead of `stockHostFile`. The placement does not appear in their conclusions, so the file binding is visible in a statement only in `stockStubFilePlacements`. Lean examples check that the constructor accepts `stockStubBytes`. They also check that it rejects the 554-byte prefix and a slice whose selector subtraction immediate at stub offset `0x15` changes from `0x30` to `0x31`.

Digest checks connect three copies of the stub bytes. `replay-admission.sh` writes `stockStubBytes` to a file and compares its SHA-256 digest with `a383fe100af5c52ec26dbe1efefa26aaef55111e026c76caad752aba6e43324e`. With `--encoding`, it also checks that `AdmissionEncodingReplay.lean` compares the reassembled stub with the same digest. During `replay.sh`, `check-image.py --stock-admission` now checks the main image from each linker. It reads the program headers with `image_layout` from the stock admission check. That function rejects a malformed header table and any `PT_LOAD` whose file size exceeds its memory size, which Linux v6.6 `binfmt_elf` also rejects. The `_start` symbol and the ELF entry must be `0x4002f0`. Exactly one `PT_LOAD` may touch the stub's pages. It must be readable and executable and not writable, and its file-backed range must map `[0x4002f0, 0x40051b)` from file offset `0x2f0`. The 555 bytes at that offset must have the pinned digest. Three controls must each be rejected. One flips one bit at file offset `0x305`. The second shortens the read-execute segment's `p_memsz` by one byte, which the header validation rejects. The third shortens both `p_filesz` and `p_memsz` so that the segment ends one byte before the stub, which the file-backed coverage check rejects. The Lean bytes, the GNU ld and LLD bytes, and the reassembled directives therefore share one digest.

The pairing of bytes with directives still rests on the external replay through Kraken's AT&T printer and GNU `as`. Kraken has no x86 decoder. The Lean proofs show that an accepted slice yields the curated executable. They do not show that the bytes decode to its directives. `check-image.py` checks the load-segment coverage and permissions outside Lean. The proofs do not model the ELF loader or page permissions. The loader and the stub's earlier instructions must still produce a state satisfying `StockHostAt`.

AI disclosure. Claude Code agents wrote `StubFileBinding.lean`, the replay changes in `replay-admission.sh` and `check-image.py`, and this section. They also updated the audit sentence in the replay section. They relinked both images from the pinned object with `strict.ld` and `start-stack-table.S`, confirmed that the relinked images were byte-identical to the stock images, and generated the byte list from the disassembled instruction rows after checking it against the extracted range. They compiled the module with the pinned Lean toolchain and checked that changing one byte in the stub list or in the selector list makes `decide` fail. A wrong pinned digest made both replays fail. They ran `replay-admission.sh` with and without `--encoding`. The x86-64 bare-metal target for rustc 1.96.0 was not installed at first, so they ran `replay.sh` with its build step replaced by a copy of the pinned object after checking its digest. A separate Claude Code agent reviewed the change. It compared the Lean bytes with the stub range of both images, ran the scratch replay for both linkers, rejected fourteen load-segment, entry, and byte mutations in `check-image.py`, and reran both admission replays. In response to external review, Claude Code merged the stock admission checker into this branch, rebuilt the stub check on its `image_layout` and load-segment lookup, added the two `p_memsz` controls, and revised the `check-image.py` sentences above. It confirmed that the previous stub check accepted both shortened headers in each linker's image and that the new check rejects them. It also changed `replay-admission.sh` to write the stub bytes from a module with no interpolated path, run from the temporary directory, and passed both admission replays with a temporary directory whose name contains a double quote and a space. After installing the bare-metal target and `llvm-tools` for rustc 1.96.0, it ran the unmodified `replay.sh` against the pinned leanVM revision. The build reproduced the pinned object digest, and both linkers passed every check, including the three stub controls. After a further separate Claude Code review, the coordinating Claude Code session made the third control shorten the file extent as well, so it reaches the coverage check, ran the stub check whether or not `--stock-admission` is given, and reran `replay.sh` for both linkers.

## Select the case from the command line

`EntrySetup.lean` covers the stub from `_start` at `0x4002f0` to the stack window at `0x400393`. The proofs hold for any executable with the typed placements in two structures. `StockCliSelectionAt` lists the 15 rows from `0x4002f0` through `0x400334` and binds the `fail` label to `0x40050f`. `StockSetupChecksAt` lists the 20 rows from `0x400337` through `0x40038d`, including the three raw `syscall` rows, and binds the same label. `stockStubTextCliSelectionAt` and `stockStubTextSetupChecksAt` derive both structures from `stockStubText`. `stockStubFileCliPlacements` derives them from a file slice accepted by `stockStubOfSlice`.

### Linux entry layout

`stockCliSelectionEventually` starts at `0x4002f0` from any machine state `s` and takes three memory premises. The eight-byte load at RSP returns `argc`. If `argc = 2`, the eight-byte load at RSP + 16 returns the `argv[1]` pointer, and the one-byte load at that pointer returns `byte`. This is the x86-64 System V process entry layout, with `argc` at `[rsp]`, `argv[0]` at `[rsp + 8]`, and `argv[1]` at `[rsp + 16]`. The stock code reads only these three values. No premise constrains any other register or memory location.

The theorem takes three continuations.

- If `argc` is not 2, the run reaches `fail` in the state `cliArgcFailure s argc`.
- Otherwise the code subtracts 48 from the zero-extended byte in the 32-bit EBX, compares the result with 10, and `ja` jumps when the result is above 10 as an unsigned value. `cliSelectorAbove` evaluates this branch for all 256 byte values. The jump is taken exactly when the byte lies outside `0x30` through `0x3a`, the ASCII characters `0` through `:`. Bytes below `0` wrap around. For example, `/` leaves `0xffffffff` in EBX. A rejected byte reaches `fail` in `cliSelectorFailure s argv1 byte`, with the pointer in RAX and the 32-bit difference in RBX.
- An accepted byte reaches the first `syscall` at `0x400337` in `cliSelectedData s byte af`. `cliSelectedFrame` gives RBX = `byte - 48`, which is at most 10, and RSP = entry RSP AND `-16`. It also gives the `mmap` arguments RAX = 9, RDI = `0x20000000`, RSI = `0x58000000`, RDX = 3, R10 = `0x100022`, R8 = `-1`, and R9 = 0. The other general-purpose registers, the vector registers, DF, and memory keep their entry values. Kraken leaves AF undefined after `xor %r9d,%r9d`, so the continuation holds for both values of `af`.

`stockCliSelectionOutcome` closes the three continuations with a three-way postcondition.

### Result checks between the calls

`stockArenaCheckEventually`, `stockGuardCheckEventually`, and `stockStackCheckEventually` start after the three calls, at `0x400339`, `0x400368`, and `0x40038a`. They hold for every machine state at those addresses. Each check sends the run to `fail` when RAX differs from the expected result, which is `0x20000000`, `0x10000000`, and 0 respectively. On the expected result, the first check reaches the second `syscall` at `0x400366` with RAX = 9, RDI = `0x10000000`, RSI = `0x11000`, RDX = 0, R10 = `0x100022`, R8 = `-1`, and R9 = 0. The second check reaches the third `syscall` at `0x400388` with the `mprotect` arguments RAX = 10, RDI = `0x10001000`, RSI = `0x10000`, and RDX = 3. The third check reaches `0x400393`. `stockSetupChecksOutcome` gives the three outcome forms.

### Provisional host-call premise

Kraken treats the raw `syscall` rows as data, and `cliSyscallStuck` shows that `step1` has no successor there. `provisionalSetupStep e` extends `step1 e` with one host transition. The transition applies when the directives at the current address are exactly the raw `syscall` row and the registers satisfy `ProvisionalSetupArgs`. The run then continues at the following instruction from every state `d` with `ProvisionalSetupCall s d`. `ProvisionalSetupArgs` admits two calls. It admits `mmap` (RAX = 9) with protection `PROT_NONE` or `PROT_READ | PROT_WRITE` in RDX, flags `MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED_NOREPLACE` (`0x100022`) in R10, and a page-aligned address and length. It admits `mprotect` (RAX = 10) with `PROT_READ | PROT_WRITE` and a page-aligned address and length. The aligned address rules out an `mmap` request whose address equals an error return. Other calls have no host transition. `stockStubTextExitStuck` checks this for the `exit` call at `0x400519`.

| Field of `ProvisionalSetupCall` | Linux behavior it records |
| --- | --- |
| `frame` | The call may change RAX, RCX, and R11. The other general-purpose registers, the vector registers, and DF keep their values. The `syscall` instruction writes the return address to RCX and RFLAGS to R11. On return Linux leaves the return address in RCX and restores RFLAGS from R11. The premise records neither: RCX, R11, and the status flags are arbitrary after the call. This is weaker than Linux, which is sound in any case. A `cmp` or `test` follows every call and sets the flags before a branch reads them, so the weakening loses nothing for the flags, and the composed run holds with RCX and R11 arbitrary. |
| `mmapNone` | If a `PROT_NONE` `mmap` call returns the requested address in RDI, the RSI bytes starting at RDI are absent from memory and all other bytes are unchanged. A Kraken load from an absent byte has no successor, so these bytes behave as a fault. |
| `mmapReadWrite` | If a read-write `mmap` call returns the requested address, those bytes read as zero and all other bytes are unchanged. |
| `mprotect` | If an `mprotect` call returns 0, every byte of the range is present, a byte that was present keeps its value, and all other bytes are unchanged. The premise does not fix the value of a byte that was absent, because an `mprotect` call can expose file-backed pages. |

Any other result is allowed and leaves memory unconstrained, because the stub then takes `fail`. The premise does not model `EEXIST`. Linux refuses a `MAP_FIXED_NOREPLACE` request that overlaps an existing mapping, but the premise still allows the requested address as the result. This is weaker than Linux and sound for these proofs. The success branch of the entry witness below matches Linux only if both request ranges are free of existing mappings. That is part of the exec-loader obligation.

The proofs cover every result the premise allows, including all failure returns. `provisionalSetupCallSatisfiable` shows that the premise allows every `mmap` result other than the requested address, a successful `mmap` of either protection, and every `mprotect` result. No branch of the composed theorem therefore holds vacuously. The premise is fixture-local. The leanVM tracker's A3 item has not yet chosen a reusable host-call interface, so the premise covers only the two calls that the stub makes, in the forms it makes them. Every part of the premise carries the `Provisional` prefix: `ProvisionalSetupArgs`, `ProvisionalSetupCall`, `ProvisionalSyscallFrame`, `ProvisionalZeroFilled`, `ProvisionalUnmapped`, `ProvisionalOpened`, and `provisionalSetupStep`.

### Compose the setup run

`stockCliSetupEventually` composes the selection, the three host calls, and the three checks from `0x4002f0`. Every failure continues at `fail` from an arbitrary state. When `argc = 2`, the byte is accepted, and all three calls succeed, the run reaches `0x400393` in a state `d` with `StockSetupDone s byte d`.

| Field of `StockSetupDone` | Value at `0x400393` |
| --- | --- |
| `regs` | RBX = `byte - 48` and RSP = entry RSP AND `-16`. RAX = 0 from `mprotect`. RDI, RSI, RDX, R8, R9, and R10 hold the last arguments. RCX and R11 are arbitrary. RBP and R12 through R15 keep their entry values. |
| `status` | The flags from `test %rax,%rax` with an arbitrary AF. |
| `zmms`, `df` | Unchanged from entry. |
| `memory` | The entry memory with three changes in order. The arena `[0x20000000, 0x78000000)` reads as zero. The guard and stack region `[0x10000000, 0x10011000)` is absent. The stack `[0x10001000, 0x10011000)` is then present. |

### Connect to the admission run

`StockEntryImage file m` states the case-record, table, and `selected_case` premises of `StockHostAt` for the entry memory `m`, for all 11 cases. `stockSetupDoneHostAt` derives `StockHostAt file d (cliCaseIndex byte digit)` from `StockEntryImage file s.dmem` and `StockSetupDone s byte d`. The selector field follows from RBX. The record, table, and slot addresses lie below `0x10000000`, outside both mapped ranges, so `stockSetupDoneBelowGuard` carries their bytes from the entry memory. The return slot at `0x10010ff8` lies in the stack opened by `mprotect`, so it holds eight present bytes. `stockEntryImageSatisfiable` shows that the file image `stockHostFile.At 0x400000#64` satisfies `StockEntryImage stockHostFile`. The image omits the eight bytes that `stockHostMem` from `AdmissionRun.lean` stores at the return slot `0x10010ff8`, which lies inside the guard request. `StockEntryImage` does not need the slot, because after `mprotect` the slot is present through `ProvisionalOpened`.

`stockEntryOutcome` chains the setup run with `stockAdmissionRunOutcome`. From `0x4002f0`, every run either reaches `fail` or has `argc = 2`, an accepted byte, a state satisfying `StockSetupDone`, and the three-way admission outcome of `StockAdmissionResult` for the selected case. `stockStubTextEntryOutcome` states this for `stockStubText`. Its proof takes the admission placement from the synthetic `stockHostFile`, but its conclusion does not depend on that placement, so the theorem holds for any `file` with `StockEntryImage file s.dmem` and does not bind `stockStubText` to the bytes of `file`. `stockStubFileEntryOutcome` is the file-bound statement. It states the outcome for an executable accepted from the stub slice of `file`. The run relation is `provisionalSetupStep`, so these statements rest on the host premise.

`stockEntrySatisfiable` shows that the entry premises of these theorems hold together. The state `stockEntryState` has RSP = `0x7f7000000000` and the memory `stockEntryMem`, which adds a 25-byte stack at that address to the file image `stockHostFile.At 0x400000#64`. The stack holds `argc = 2`, a null `argv[0]`, an `argv[1]` pointer to RSP + 24, and the byte `0` (`0x30`) at RSP + 24. The theorem proves the three load premises and `StockEntryImage stockHostFile stockEntryMem`. `stockEntryMemRequestsFree` shows that `stockEntryMem` holds no modeled byte in `[0x10000000, 0x78000000)`, which contains both `mmap` requests. It shows only the absence of modeled bytes. A Linux `PROT_NONE` mapping also has no readable bytes, and `MAP_FIXED_NOREPLACE` still returns `EEXIST` for a request that overlaps it. Whether the request ranges are free of existing mappings is part of the exec-loader obligation below, and the witness does not prove it. `stockEntryFileSatisfiable` copies `stockStubBytes` into `stockHostFile` at offset `0x2f0`. It shows that `stockStubOfSlice` accepts the slice of the resulting file and that `StockEntryImage` holds for that file and the same memory. The admission bytes at offset `0x3d1` are already the matching slice of the stub, and the copy leaves the case records and the table unchanged. Two examples apply `stockStubTextEntryOutcome` and `stockStubFileEntryOutcome` to `stockEntryState`.

These examples show only that the premises are consistent, because the `fail` branch alone would satisfy their postcondition. `stockEntrySucceeds` shows that the success branch is satisfiable for the witness. `stockSetupDoneSatisfiable` derives from `provisionalSetupCallSatisfiable` that every entry state and byte have a state satisfying `StockSetupDone`. For the witness, the theorem gives the byte load, `CliSelectorByte 0x30`, and a state `d` at `0x400393` with `StockSetupDone stockEntryState 0x30 d` and RBX = 0. The selected case is case 0, and the admission run from `d` reaches the fixture entry. Changing the witness byte to `;` breaks the build.

The witness is synthetic and is not the image the Linux exec loader builds. The stack has no program name, argument terminator, environment, or auxiliary vector, and the argument string has no terminating null byte. The memory maps `stockHostFile`, so it does not hold the stub code at `0x4002f0`. Kraken runs the stub from the `Executable`, and no premise reads those bytes.

### Stack facts

`stockSetupDoneStack` gives the stack facts at `0x400393`. The `mprotect` range is `[0x10001000, 0x10011000)`, which is `[stack_base, stack_top)`. `stack_top` is a multiple of 16. The window `[stack_top - 8 - 0x4000, stack_top)` checked by the stack window lies inside that range. Every byte of the range is present, and every byte of the guard page `[0x10000000, 0x10001000)` is absent. `stockFixtureEntryAligned` shows that RSP at the fixture entry is `0x10010ff8`, which is 8 modulo 16 as the System V ABI requires after a call. `stockAlignedEntryStack` shows that the aligned entry RSP is a multiple of 16, at most the entry RSP, and less than 16 bytes below it. The stub later loads RSP from R13 before the call, so the fixture does not run on the aligned entry stack.

### Controls

Lean examples check that `argc = 3` reaches `cliArgcFailure` and that the bytes `;` (`0x3b`) and `/` (`0x2f`) reach `cliSelectorFailure`. Another example evaluates the wrapped difference for `/`. The examples for `0` and `:` give RBX values 0 and 10. Two examples apply `stockStubTextEntryOutcome` and show that `argc = 3` and the byte `;` reach only `fail`.

### Open obligations

- `ProvisionalSetupCall` is a premise. No kernel model shows that Linux honors the three calls this way.
- Kraken checks no page permissions. The premise models `PROT_NONE` as absent bytes and read-write pages as present bytes, and it does not record the zero contents of the anonymous stack pages after `mprotect`. Kraken does not distinguish read-only from writable bytes, so the proofs do not show that the stack window is writable.
- The exec loader must produce the entry stack, map the stub, supply `StockEntryImage`, and leave both `mmap` request ranges free of existing mappings. These premises are not derived from a loader model.
- The `fail` and `exit` paths after `0x40050f` are not modeled.
- The placements rest on `stockStubText` and its byte binding, with the limits stated in the stub binding section.

AI disclosure. Claude Code agents, directed by a coordinating Claude Code agent, wrote `EntrySetup.lean`, the replay changes, and this section. They also updated the obligation list in the admission-path section and the audit sentence in the replay section. The writing agents derived the step lemmas from the stub source, `stockStubText`, and Kraken's semantics, and compiled the module with the pinned Lean toolchain against the earlier fixture modules. A first separate Claude Code review agent reviewed an earlier version against the source, Kraken's semantics, and the Linux system call conventions. It ran 25 mutation checks on the model rows, successor states, and host premise of that version, and each mutation broke the build. It found that the earlier version made the `PROT_NONE` guard page readable and allowed an `mmap` request whose address equals an error return. The writing agents then revised the host premise and the stack facts and renamed several definitions. The first review agent's mutation checks were not rerun after that revision. A second separate Claude Code review agent then checked the revised change. It ran both replays, checked the command-line semantics against the source for all 256 byte values, checked the Linux `mmap` flag bits and error returns, checked the soundness of the step relation, ran eight mutations, and drafted the entry witness. Its findings were applied by another Claude Code agent, which integrated and extended the witness, added the `Provisional` prefix to every part of the host premise, renamed the module from `CliSelection.lean` to `EntrySetup.lean`, and corrected this section. A third separate Claude Code review agent then found that the witness examples did not exercise the success branch, that the witness memory stored a byte inside the guard request, and several wording problems. The same applying agent added `stockSetupDoneSatisfiable`, `stockEntrySucceeds`, and `stockEntryMemRequestsFree`, rebuilt the witness memory from the file image, and corrected the wording here and in the stack-window section. It confirmed that changing the witness byte to `;` breaks the build. It ran `replay-admission.sh` with and without `--encoding`. Both runs passed, and the audit reported only standard axioms. A fourth separate Claude Code review agent reran both replays, checked the witness and the unchanged host premise, and ran four witness and host-premise mutations, each of which broke the build. The coordinating agent applied its wording nits. In response to external review, Claude Code removed the inference from `stockEntryMemRequestsFree` to the absence of `EEXIST`, added the free request ranges to the exec-loader obligation, and clarified that `stockStubTextEntryOutcome` takes its admission placement from `stockHostFile` and that `stockStubFileEntryOutcome` is the file-bound statement. It reran both admission replays. After a further separate Claude Code review, the coordinating agent corrected the remaining sentence that tied the witness's success branch to Linux behavior.

## Replay the admission proof suite

Install the Lean version in `lean-toolchain` and make GNU `sha256sum` available. Run `replay-admission.sh` from a checkout of the replay branch or invoke it by absolute path. The proof sources are beside the script. [Call-setup proof at 58bb1cbe](https://github.com/Verified-zkEVM/kraken/blob/58bb1cbe8910fcbcb8d1e73303bb88d7ce27c646/fixtures/leanvm-x86-64/CallSetup.lean) · [Table-state proof at f33d04ab](https://github.com/Verified-zkEVM/kraken/blob/f33d04ab9e1ef18aeb316398d1c6100d628a6b10/fixtures/leanvm-x86-64/TableStateBridge.lean)

```sh
/path/to/kraken/fixtures/leanvm-x86-64/replay-admission.sh
```

The script checks the SHA-256 digests of the temporary source copies before compilation. It builds Kraken's parser and semantics locally and replays the exact fixture sources. The axiom audit includes the public theorems for the command-line selection, the setup run, the entry witness, the stub file binding, the composed admission run, the stack window, the stock stub layout, and earlier proof modules. The replay also checks the digest of `stockStubBytes`. Lean compiles each module with warnings as errors, so a `sorry` fails the replay even in an anonymous `example`, which the axiom audit cannot name. The runner removes the temporary files on exit. Lake keeps its usual build output in the checkout.

The source hashes record the review baseline. When a proof source changes, update its hash in the same reviewed change. This replay checks the pinned sources and their axiom dependencies. Statement review and `lake comparator` replay are separate checks for the linked-code claim.

AI disclosure. Codex wrote the replay script and this section from the proof replays and reviewed source revisions. It added the stock rows, file reader, and placement lemmas from the image checks and existing proofs, and compared the Lean byte list with both linked images. In response to external review, Claude Code made the replay treat warnings as errors and added the sentence on `sorry`. It checked that every module compiles without warnings, and that replacing the small-stack control's proof with `sorry` fails the replay with the flag and passes without it.

## Replay the instruction encodings

Run the suite with `--encoding` to print the modeled directives with Kraken's AT&T printer and assemble them with GNU x86 binutils. Binutils 2.42 passed the replay. This follows the printer and assembler comparison used for leanVM #837. [Round-trip precedent](https://github.com/leanEthereum/leanVM/blob/df4acb9ce90c102d0019f145b4a9399abfee8e82/formal/native/rustc/ingest/faithful.sh#L25-L42)

```sh
/path/to/kraken/fixtures/leanvm-x86-64/replay-admission.sh --encoding
```

The harness gives the two admission CMP immediates forward `.set` names so GNU `as` preserves their stock immediate widths. It writes the printed CALL displacement relative to the label immediately after the instruction. The two Jcc labels have their decoded stock offsets. The RIP-relative data operands go directly from the printer to the assembler.

The replay checks each instruction's start and size, both branch label addresses, and all 120 guard and call-setup bytes. It rejects any remaining relocation. Before printing, one control changes the first modeled CMP immediate from 98 to 99. Another changes the destination of the modeled `movq %r13, %rsp` to `%rbp`. Each control checks that only the changed instruction's bytes differ.

This comparison checks the curated byte-to-directive pairs through Kraken's printer, the assembler syntax adjustments, and GNU binutils. The Lean proofs still require the typed placements and labels recorded in `StockAdmissionPlacement`, `StockCaseSelectionAt`, and `StockStackWindowAt`. The linked claim also requires the ELF byte and load-permission checks.

AI disclosure. Codex wrote `AdmissionEncodingReplay.lean`, the `--encoding` runner changes, and this section from the curated stock rows, the assembly tools, and #837's comparison. It ran the byte replay and both model operand controls.

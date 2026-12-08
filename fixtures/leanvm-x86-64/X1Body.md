# X1 `stack_offsets` body rows

`X1Body.lean` lays out the linked body of `verifier::multilinear::stack_offsets` as Kraken directive rows. `strict.ld` places the function's input section in the `.fixture` output section. GNU ld 2.42 and LLD 18.1.3 both put it at virtual address `0x400120` and file offset `0x120`, with size 452 bytes. The body ends at `0x4002e4`. The stock stub starts at `0x4002f0`.

## Rows, labels, and calls

`x1StackOffsetsCode` lists 116 rows as `(pc, Sized Directive)`. They are 114 instructions and two multi-byte NOPs that LLVM inserted to align loop heads. Each start and size comes from the linked disassembly. `x1StackOffsetsRowEnds` proves that the sizes chain from `0x400120` to `0x4002e4` without gaps.

The 15 conditional and unconditional jumps use labels named after their target addresses, such as `so_40016e`. `x1StackOffsetsLabels` binds the 12 distinct targets, which all start rows inside the body. `x1StackOffsetsBranchTargets` resolves each jump row through that list and states the 15 source and target pairs.

The six calls use numeric `.rel` displacements, as in `CallSetup.lean`. `x1StackOffsetsCallTargets` computes `pc + size + displacement` for each call row.

| Call row | Target | Symbol |
| --- | --- | --- |
| `0x40014b` | `0x400520` | `__rust_alloc` |
| `0x40021e` | `0x400590` | `__rust_alloc_zeroed` |
| `0x4002b8` | `0x401fc0` | `core::slice::sort::shared::smallsort::insertion_sort_shift_left` |
| `0x4002cd` | `0x4006e0` | `core::slice::sort::stable::driftsort_main` |
| `0x4002da` | `0x4006b9` | `core::panicking::panic_bounds_check` |
| `0x4002df` | `0x4006d0` | `core::panicking::panic_nounwind_fmt` |

`x1StackOffsetsText` is the executable starting at `0x400120` that places each row after the labels bound at its address. `X1StackOffsetsAt e` requires each row's `directivesAtAddress` result and every label binding. `x1StackOffsetsTextAt` proves the structure for `x1StackOffsetsText`. For any executable satisfying it, `x1StackOffsetsStep` reduces a step at a row address to that row's directive. `x1StackOffsetsStepTransfer` and `x1StackOffsetsLabelTransfer` equate its step effects and label resolutions with those of `x1StackOffsetsText`.

The row at `0x400269` is Kraken's `bsr %rdx,%rcx`. For any executable satisfying `X1StackOffsetsAt`, two theorems step this row to `0x40026d` for every value of the five other status flags, which Kraken leaves unconstrained. `x1StackOffsetsBsrNonzero` assumes a nonzero `RDX`. It sets `RCX` to `63 - clz RDX` and `ZF` to false. `x1StackOffsetsBsrZero` assumes `RDX` is zero. It leaves `RCX` unchanged, as the Intel and AMD manuals specify (see `fixtures/x64-bsr64`), and sets `ZF` to true. Both leave the other registers and memory unchanged.

## Rows that differ from the printed disassembly

| Instruction | Address | Representation | Reason |
| --- | --- | --- | --- |
| `nopl 0x0(%rax)` | `0x400189` | `nop 7` | The printer emits `nop 7`, which GNU as encodes as the 8-byte `nopl 0x7`. |
| `cs nopw 0x0(%rax,%rax,1)` | `0x4001e6` | `nop 10` | Same printer issue. |

The NOP rows keep Kraken's `nop n` directive instead of raw bytes. Both NOPs lie on executed fall-through paths into the loops at `0x400190` and `0x4001f0`. Kraken's `nop` steps to the next row, which matches a multi-byte NOP. The replay renders these rows as GNU as `.nops n`. GNU as 2.42 then emits the linked single-instruction encodings.

## Encoding replay

`replay-x1-body.sh` checks the SHA-256 digests of `X1Body.lean` and `X1BodyEncodingReplay.lean`. It builds Kraken's parser, semantics, and AT&T printer and compiles `X1Body.lean`. It then audits the axioms of every public theorem in that module. Only `propext`, `Classical.choice`, and `Quot.sound` are allowed.

```sh
/path/to/kraken/fixtures/leanvm-x86-64/replay-x1-body.sh
```

`X1BodyEncodingReplay.lean` prints every row of `x1StackOffsetsText`, including the label rows, with Kraken's AT&T printer, with two exceptions. The NOP rows are rendered as `.nops n`, and calls are rewritten to the `call .Lafter_N+(d)` form from the admission replay. GNU as assembles the rows after `.org 0x120` with `--fatal-warnings`. The script does not check the binutils version. A different assembler can only make the comparison fail, not pass with different bytes. The replay rejects any remaining relocation. It checks each row's start and size, each label's address, and that the bytes end at `0x2e4`. `objdump` must decode the reassembled body into exactly one instruction per non-label row. The SHA-256 of the 452 reassembled bytes must equal `45a6bf85a0084f53d2fbbab4f8696a84677c9c92221ba0ebef0a576751271061`.

Three controls each change one row. One adds one to the first call displacement. One changes the BSR destination from `%rcx` to `%rbx`. One changes the base-less LEA scale from 8 to 4. Each control must fail the digest check and change only its own row's bytes. The call control must also leave the opcode byte unchanged.

## Reproduce the slice

Set `replay` to the output directory from `replay.sh`. For both linkers, `readelf -SW` should show `.fixture` at address `0x400120`, offset `0x120`, and size `0x1c4`. Both digests should equal `45a6bf85a0084f53d2fbbab4f8696a84677c9c92221ba0ebef0a576751271061`.

```sh
for linker in ld.bfd ld.lld; do
    image="$replay/$linker.elf"
    readelf -SW "$image" | grep -F .fixture
    dd if="$image" bs=1 skip=$((0x120)) count=452 status=none | sha256sum
done
```

The section `.text._ZN8verifier11multilinear13stack_offsets17h895bb5299dc153eeE` in `bare/entry.o` has the same size. Its bytes differ from the linked slice only inside the four-byte fields of its six `R_X86_64_PLT32` relocations. Those fields are the six call displacements.

```sh
section=.text._ZN8verifier11multilinear13stack_offsets17h895bb5299dc153eeE
objcopy -O binary --only-section="$section" "$replay/bare/entry.o" object.bin
dd if="$replay/ld.bfd.elf" bs=1 skip=$((0x120)) count=452 status=none > linked.bin
cmp -l object.bin linked.bin
readelf -rW "$replay/bare/entry.o" | grep -A8 -F "rela$section'"
```

## Scope

These rows and lemmas do not cover the six callee bodies or the panic paths behind `panic_bounds_check` and `panic_nounwind_fmt`. They do not cover the GOT slots or other data the image provides. They do not prove the function's behavior or stack use. That work needs P7 instruction semantics. No Lean theorem derives these rows from file bytes as `StockAdmissionPlacement` does for the admission rows. The correspondence between the rows and the linked bytes rests on the encoding replay and the digest comparison above.

AI disclosure. Claude Code agents wrote `X1Body.lean`, `X1BodyEncodingReplay.lean`, `replay-x1-body.sh`, and this note. They relinked both images from the pinned `entry.o` with the fixture linker script. They then compared the loaded bytes and the body slice digests from both linkers and checked that the slice differs from the object only in the six relocated call fields. They generated the rows from the linked `objdump` listing and hand-wrote the raw BSR row, the LEA row, and the NOP rows. They ran `replay-x1-body.sh`, `replay-admission.sh`, and `replay-admission.sh --encoding`, and all three exited with status 0. A separate Claude Code agent reviewed the change. It relinked both images, compared every row with `objdump`, checked the call targets against `nm`, ran a branch-condition mutation, and reran the three replays. After Kraken's parser began accepting a memory operand with an index and no base, Claude Code replaced the hand-written LEA row at `0x40013b` with parsed syntax and reran `replay-x1-body.sh`. After Kraken added BSR, Claude Code replaced the raw BSR row at `0x400269` with parsed syntax, added the two BSR step theorems, and reran `replay-x1-body.sh`. Two separate Claude Code agents reviewed that change. One compiled mutated theorems and rows, and the other ran byte-check mutations of the BSR row.

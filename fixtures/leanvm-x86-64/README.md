# leanVM x86-64 scalar fixture

This bundle reproduces the bare X1 object and the native `stack_offsets` replay for [leanVM #881](https://github.com/leanEthereum/leanVM/issues/881). The replay checks the provisional admission table and stack layout and gives concrete ELF images for the linked-code proofs.

## Build and replay

Use x86-64 Linux with 4 KiB pages and an available fixed-address arena and stack reservation. The commands need Bash, Git, tar, GNU binutils and coreutils, LLD, Python 3.9 or later, rustup and elan. The recorded linker versions are GNU ld 2.42 and LLD 18.1.3.

Run these commands from the Kraken checkout.

```sh
scratch=$(mktemp -d)
git clone https://github.com/leanEthereum/leanVM.git "$scratch/leanVM"
rustup toolchain install 1.96.0 --profile minimal --component llvm-tools --target x86_64-unknown-none
elan toolchain install leanprover/lean4:v4.36.0
fixtures/leanvm-x86-64/replay.sh "$scratch/leanVM" "$scratch/replay"
```

The output directory must be new. For an object-only run, use `build.sh` with the same two arguments. The source checkout must contain leanVM revision [`db770635a`](https://github.com/leanEthereum/leanVM/tree/db770635a2a26928397e400c4ef1b572df755350). The build takes those source files from Git, so the checkout's branch and working-tree edits have no effect. Set `X1_RUST_TOOLCHAIN` if rustup stores the pinned compiler under a different name. The script verifies the compiler commit and object hash.

`src/` contains the unchanged X1 entry crate, runtime, memory routines, and bare standard-library facade. The build reconstructs their recorded source paths under its output directory and compiles the four leanVM crates from the pinned revision. It uses `x86_64-unknown-none`, target CPU `x86-64`, the target's default relocation model, and fat LTO. The build checks the SHA-256 below for `bare/entry.o`.

```text
d25682c205551c7cc367ac09fba4c97dcbaee751d4813db33c608f009bd0b275
```

The replay uses the pinned Rust toolchain's `llvm-readobj` from `llvm-tools`. It writes the ELF images, section inventories, relocations, program headers, and entry-stub disassembly to the output directory.

## Input section checks

Before linking, the replay inventories every allocated section of the hash-checked X1 object and each of the eleven assembled stubs. For X1 it checks the section families used by `strict.ld`. For each stub it requires exactly `.text`, `.rodata`, empty `.data`, and `.bss`, with the expected ELF types and flags. The current build lists 281 X1 sections and four per stub in `allocated-input-sections.tsv`.

Each row records the intended output section and whether linker garbage collection may discard the input section. The replay also adds an unreferenced allocated `.unexpected_alloc` section to a copy of the normal stub and requires the checker to reject it. In a separate control, both GNU ld and LLD discarded that section when linking the modified stub directly with garbage collection enabled.

Run the control from the Kraken checkout after the replay. It writes separate ELF files, checks that each omits `.unexpected_alloc`, and runs the 94-element case in each image.

```sh
(
    set -eu
    fixture="$PWD/fixtures/leanvm-x86-64"
    cd "$scratch/replay"
    for linker in ld.bfd ld.lld; do
        image="$linker-orphan-control.elf"
        "$linker" -static -no-pie --gc-sections --no-relax --orphan-handling=error \
            -T "$fixture/strict.ld" -o "$image" start-unexpected-alloc.o bare/entry.o
        sections=$(readelf -SW "$image")
        [[ $sections != *'.unexpected_alloc'* ]]
        timeout 10s "./$image" 8
    done
)
```

Codex generated `check-input-sections.py`, the pre-link checks in `replay.sh`, and this section from the pinned object, the stub outputs, and `strict.ld`.

## Stock admission image check

For each stock image, the checker compares the exact bytes of the 16 instructions at `[0x4003d1, 0x400449)` in their file-backed read-execute load segment. It checks signed relative displacements for the branches, data references, and call. It rejects overlaps between the pages of any two load segments. GNU and LLVM disassembly agree on the instruction boundaries and operands in both images. [Guard proof](https://github.com/Verified-zkEVM/kraken/pull/11) · [Call setup proof](https://github.com/Verified-zkEVM/kraken/pull/12)

Only the pointer and length from each case record feed admission and call setup. The checker compares those two words across all 11 file-backed records. After the fixture returns, the native replay uses the other two words to compare the returned offsets and depth. The checker ties the guard's table reference to the checked placement. It also checks the writable zero-fill range for `selected_case`. The small-stack and inspection images run the table, GOT, and layout checks.

The replay changes the range immediate, branch displacement, and case pointer in separate in-memory copies. It also tests writable code, too few file-backed code bytes, overlapping load pages, and a zero-fill range that ends before `selected_case`. Each control must fail the stock admission check at the expected condition.

This check supplies ELF bytes and load-segment facts. The Lean proofs still need a connection from those bytes to Kraken's typed directives. The host argument must establish the mappings and initial byte values used at runtime, including the writable return slot supplied by the stub.

AI disclosure. Codex wrote the stock checker, replay invocation, and this section from the stock ELF headers and independent GNU and LLVM disassembly.

## Evidence and proof scope

Each linker builds a static non-PIE image with a read-only stack table and GOT, non-executable stack permissions, and a 4 KiB guard directly below the 64 KiB writable stack. The replay checks the live guard mapping and disjointness of the stack and arena from the ELF load pages, and checks the linked table bytes against the Lean generator.

The replay checks five RIP-relative transfers through the GOT. The tail jump in `__rust_alloc_zeroed` resolves to the image's `memset`, and two calls each in `drift::sort` and `stable::quicksort` resolve to its `memcpy`. The instruction bytes and target entries must be in read-only executable load pages. Both slots must be in read-only load pages without overlapping load segments, and a separate mutation of each pointer must be rejected. The checker trusts the freshly linked images' symbol addresses reported by `nm`. Codex generated this paragraph and the checker changes from the pinned linked disassemblies and replayed both linkers.

The replay exercises eight synthetic inputs, including lengths 45, 54, and 94. The single-element input `[0]` reaches the zero-source `BSR` path, and `[63]` checks the maximum shift. The stub aligns the pre-call stack pointer to 16 bytes and checks that the writable interval can hold the stack budget and the 8-byte return address that `call` pushes. After each successful call, it checks the restored stack pointer and all six System V callee-saved general-purpose registers. It also checks the offsets, depth, length, and capacity of the pinned return layout. The capacity word equals the input length for these cases. The proof must establish ownership of the returned allocation.

Negative cases cover a modified entry for length 94, an undersized stack, a 97-element over-budget input, and out-of-range lengths. A fresh process serves each case. The replay stub indexes cases by the selector's ASCII offset from `0`, so `:` selects case 10. GNU ld 2.42 and LLD 18.1.3 each passed all eight cases and rejected the tested mutations and invalid inputs.

Eight separate `break_check` builds use the accepted input of length 94. Each changes one value after `call` returns and before the regular checks run. Six builds clear the upper 32 bits of one saved register. The other builds subtract eight from the restored stack pointer or increment the capacity word. Each ABI rejection must exit with status 1. A failed mapping syscall or a mismatch in the checked offsets, length, or depth exits with status 2.

The 16 KiB budget and all 98 entries generated by `StackTable.lean` are provisional. P6 still needs checked retained section placements and results for the remaining relocations. It must connect the checked image to the directives and host state used by the linked admission proof. P7 still needs a proof of the stack bound for every admitted length. The native replay records observed behavior for the concrete inputs above.

## Panic stops

AI disclosure. Codex drafted this section from the stock fixture disassembly and the cited Linux source and reran the fixture replay.

Disassemble the two unmodified ELF images from the replay above. GNU ld 2.42 and LLD 18.1.3 produced the same bytes and addresses at the sites below. [leanVM #881, P5](https://github.com/leanEthereum/leanVM/issues/881)

```sh
for linker in ld.bfd ld.lld; do
    objdump -dwC -Mintel "$scratch/replay/$linker.elf" > "$scratch/replay/$linker-panic-disassembly.txt"
done
```

In `stack_offsets`, the branch after the `__rust_alloc` null check is at `0x400153`. The branch after the `__rust_alloc_zeroed` null check is at `0x400226`. Both branch to the call to `panic_nounwind_fmt` at `0x4002df` without preparing panic arguments. The bounds failure calls `panic_bounds_check` at `0x4002da`.

Each linked panic wrapper starts with `55 48 89 e5` (`push rbp` and `mov rbp,rsp`), followed by a direct `call`. The only data accesses before the trap are stack writes.

| Wrapper | Call address | Call bytes | Resolved callee |
| --- | --- | --- | --- |
| `capacity_overflow` | `0x4006a4` | `e8 27 00 00 00` | `panic_nounwind_fmt` at `0x4006d0` |
| `slice_index_fail` | `0x4006b4` | `e8 17 00 00 00` | `panic_nounwind_fmt` at `0x4006d0` |
| `panic_bounds_check` | `0x4006bd` | `e8 0e 00 00 00` | `panic_nounwind_fmt` at `0x4006d0` |
| `panic_nounwind_fmt` | `0x4006d4` | `e8 a7 fe ff ff` | `rust_begin_unwind` at `0x400580` |

Measure the additional stack use from the originating caller's RSP just before its panic call. A direct call to `panic_nounwind_fmt` uses 24 bytes in three writes of eight bytes each. The originating `call` writes a return address. The wrapper pushes RBP and its `call` to `rust_begin_unwind` writes a second return address.

A call through any of the other three wrappers adds one RBP push and one return address for its `call` to `panic_nounwind_fmt`. This path uses 40 bytes in five writes of eight bytes each. The bound for the full execution includes the caller's existing frame and any earlier stack use separately.

The handler's bytes are `0f 0b 0f 0b`. With writable stack space for the calls and pushes, execution reaches the first `ud2` before any access through the unprepared arguments. The host policy makes that instruction a nonaccepting stop.

The standalone executable installs no SIGILL handler. Linux v6.6 resets caught dispositions on `exec`. A user-mode `ud2` enters the invalid-opcode handler, which delivers a forced SIGILL. [Exec setup](https://github.com/torvalds/linux/blob/v6.6/fs/exec.c#L1371) · [Disposition reset](https://github.com/torvalds/linux/blob/v6.6/kernel/signal.c#L537-L555) · [User-mode invalid-opcode entry](https://github.com/torvalds/linux/blob/v6.6/arch/x86/kernel/traps.c#L249-L265) · [SIGILL delivery](https://github.com/torvalds/linux/blob/v6.6/arch/x86/kernel/traps.c#L204-L212) · [Trap dispatch](https://github.com/torvalds/linux/blob/v6.6/arch/x86/kernel/traps.c#L147-L176)

The forced delivery restores the default disposition when SIGILL was ignored or blocked and clears any SIGILL mask bit. Under normal Linux v6.6 delivery, the default action terminates the untraced fixture process. This fatal path adds no signal handler frame to the fixture's user stack. [Forced signal delivery](https://github.com/torvalds/linux/blob/v6.6/kernel/signal.c#L1324-L1368) · [Default fatal action](https://github.com/torvalds/linux/blob/v6.6/kernel/signal.c#L2856-L2892)

The `ud2` at `0x401aed` is inside `stable::quicksort` and has incoming conditional branches at `0x4011f5` and `0x401575`. P8 must prove that separate trap unreachable. P5 still needs a linked-code proof that each declared panic path reaches the handler's first `ud2`, with the stack writes covered on every prefix. The replay exercises normal cases and stub rejections. The panic evidence here comes from disassembly and the cited kernel source.

## Allocator replay

Run the allocator replay with the object from the build above or from `build.sh`.

```sh
fixtures/leanvm-x86-64/replay-allocator.sh "$scratch/replay/bare/entry.o" "$scratch/allocator-replay"
```

The script checks the object hash and links a dedicated static executable with each linker. The extra linker script exposes the pinned allocator entries and the `NEXT` word by section address. The script checks each alias against its symbol. It also checks that the actual RIP-relative jump in the zeroed allocator reads a read-only slot containing the linked `memset` address. The kernel loads the ELF as usual, and the stub maps the arena at the address required by the runtime.

The contract candidates assume single-threaded execution and exclusive access to `NEXT` and the vacant range `[NEXT, 0x78000000)`. `NEXT` starts at `0x20000000` and stays within the arena. Live blocks are disjoint and lie below `NEXT`. For a positive layout size `k` and alignment 8, `p` is `NEXT` rounded up to 8 and `q = p + k` must be representable without wraparound.

- **`X1Alloc8`.** If `q ≤ 0x78000000`, return `p`, advance `NEXT` to `q`, and grant the fresh range `[p,q)` with its bytes unchanged. On exhaustion, return null and preserve memory and `NEXT`.
- **`X1AllocZeroed8`.** Use the same bound with size in RDI and alignment fixed at 8. On success, advance `NEXT` and tail-call `memset(p, 0, k)`. Return `p` with the granted range zeroed. On exhaustion, return null and preserve memory and `NEXT`.
- **`X1PrivateMemset`.** For a positive count, require a writable destination range that does not wrap. Fill the range with the low byte of the value and return the destination. A count of zero performs no writes.

GNU ld 2.42 and LLD 18.1.3 both passed the alias and slot checks, aligned allocation, word and byte zeroing, direct `memset`, and exact-fit and exhaustion cases. A direct seven-byte zeroed request exercises the byte loop. The harness starts each boundary scenario with no live block retained from an earlier one. It sets `NEXT` directly and initializes sentinel bytes as needed. The harness checks the adjacent bytes after writes.

`X1Alloc8` uses alignment 8 because the scalar fixture passes 8 in RSI. In the pinned linked helper, a zero upper half of `NEXT` selects `div esi`. Every allowed cursor value satisfies that condition. The instruction takes its divisor from ESI, which is zero for an alignment of `2^32`. In a separate process, the control calls the helper with that out-of-contract alignment and observes SIGFPE.

The replay observes selected final states. P3 still needs the ownership, return-state and write-footprint proofs for all admitted executions, including every prefix. P5 covers the fixture's treatment of allocation failure.

**Tooling disclosure.** Codex agents generated `allocator.ld`, `start-allocator.S`, `replay-allocator.sh`, and this README section from the pinned source and disassembly. Other Codex agents reviewed those files and independently ran `replay-allocator.sh` with both linkers.

The build approach and memory routines originally came from [leanVM #837](https://github.com/leanEthereum/leanVM/pull/837). The X1 sources in `src/` are available under the accompanying [leanVM MIT license](src/LICENSE-MIT).

## Bounded sort path

After a successful `replay.sh` run, run this command from the Kraken checkout.

```sh
python3 -I fixtures/leanvm-x86-64/check-sort-path.py "$scratch/replay"
```

The check verifies the original X1 object hash and pins the instruction prefixes in the object and both linked images. It resolves the stack-path call displacement to the linked `drift::sort`. The table lists stack requirements within the provisional 16 KiB budget for exactly lengths 0 through 96. The preceding replay checks that the table matches the linked bytes in both images.

Assume a valid `driftsort_main` entry with RSI equal to a length `n` from 21 through 96 and a writable stack. The prefix computes `max(min(n, 1_000_000), n - floor(n/2)) = n`. The compare at offset `0x3e` and unsigned branch at `0x45` test whether the request is at least 513 elements. These lengths fall through to the 512-element stack scratch and reach the call at offset `0x5f` without taking the heap branch.

The call passes `n` unchanged in RSI. Within `drift::sort`, the prefix through offset `0x32` has no branch or call. It sets `RDX:RAX` to `2^62`, leaves RSI unchanged, and executes `48 f7 f6` (`div rsi`). The divisor is nonzero and the unsigned quotient fits in 64 bits. This byte check records the path to the division. P4 and P8 still need a sort contract and a proof for the linked routines.

With the recorded layout the check prints the following.

```text
X1 hash and prefixes match. Lengths 21 through 96 use the stack scratch path.
ld.bfd.elf: stack-path call to 0x4007d0, DIV RSI at 0x400802 (48 f7 f6)
ld.lld.elf: stack-path call to 0x4007d0, DIV RSI at 0x400802 (48 f7 f6)
```

Codex drafted this section and the checker from the pinned object and the linked disassemblies.

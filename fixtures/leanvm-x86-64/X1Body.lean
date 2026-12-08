import Kraken.X64.OmniSemantics
import Kraken.X64.Parser

namespace LeanVM.X1

def x1StackOffsetsCode : List (Int64 × Kraken.Sized Directive) :=
  [ (0x400120, ⟨⸨dir| push %r15⸩, 2⟩)
  , (0x400122, ⟨⸨dir| push %r14⸩, 2⟩)
  , (0x400124, ⟨⸨dir| push %r13⸩, 2⟩)
  , (0x400126, ⟨⸨dir| push %r12⸩, 2⟩)
  , (0x400128, ⟨⸨dir| push %rbx⸩, 1⟩)
  , (0x400129, ⟨⸨dir| sub $0x20,%rsp⸩, 4⟩)
  , (0x40012d, ⟨⸨dir| mov %rdx,%rbx⸩, 3⟩)
  , (0x400130, ⟨⸨dir| mov %rdi,%r14⸩, 3⟩)
  , (0x400133, ⟨⸨dir| test %rdx,%rdx⸩, 3⟩)
  , (0x400136, ⟨⸨dir| je so_40016e⸩, 2⟩)
  , (0x400138, ⟨⸨dir| mov %rsi,%r15⸩, 3⟩)
  , (0x40013b, ⟨⸨dir| lea 0x0(,%rbx,8),%r12⸩, 8⟩)
  , (0x400143, ⟨⸨dir| mov $0x8,%esi⸩, 5⟩)
  , (0x400148, ⟨⸨dir| mov %r12,%rdi⸩, 3⟩)
  , (0x40014b, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x3d0)))), 5⟩)
  , (0x400150, ⟨⸨dir| test %rax,%rax⸩, 3⟩)
  , (0x400153, ⟨⸨dir| je so_4002df⸩, 6⟩)
  , (0x400159, ⟨⸨dir| mov %rax,%r13⸩, 3⟩)
  , (0x40015c, ⟨⸨dir| mov %ebx,%eax⸩, 2⟩)
  , (0x40015e, ⟨⸨dir| and $0x7,%eax⸩, 3⟩)
  , (0x400161, ⟨⸨dir| cmp $0x8,%rbx⸩, 4⟩)
  , (0x400165, ⟨⸨dir| jae so_40017a⸩, 2⟩)
  , (0x400167, ⟨⸨dir| xor %ecx,%ecx⸩, 2⟩)
  , (0x400169, ⟨⸨dir| jmp so_4001f0⸩, 5⟩)
  , (0x40016e, ⟨⸨dir| mov $0x8,%eax⸩, 5⟩)
  , (0x400173, ⟨⸨dir| xor %ecx,%ecx⸩, 2⟩)
  , (0x400175, ⟨⸨dir| jmp so_400275⸩, 5⟩)
  , (0x40017a, ⟨⸨dir| movabs $0xffffffffffffff8,%rdx⸩, 10⟩)
  , (0x400184, ⟨⸨dir| and %rbx,%rdx⸩, 3⟩)
  , (0x400187, ⟨⸨dir| xor %ecx,%ecx⸩, 2⟩)
  , (0x400189, ⟨⸨dir| nop 7⸩, 7⟩)
  , (0x400190, ⟨⸨dir| mov %rcx,0x0(%r13,%rcx,8)⸩, 5⟩)
  , (0x400195, ⟨⸨dir| lea 0x1(%rcx),%rsi⸩, 4⟩)
  , (0x400199, ⟨⸨dir| mov %rsi,0x8(%r13,%rcx,8)⸩, 5⟩)
  , (0x40019e, ⟨⸨dir| lea 0x2(%rcx),%rsi⸩, 4⟩)
  , (0x4001a2, ⟨⸨dir| mov %rsi,0x10(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001a7, ⟨⸨dir| lea 0x3(%rcx),%rsi⸩, 4⟩)
  , (0x4001ab, ⟨⸨dir| mov %rsi,0x18(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001b0, ⟨⸨dir| lea 0x4(%rcx),%rsi⸩, 4⟩)
  , (0x4001b4, ⟨⸨dir| mov %rsi,0x20(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001b9, ⟨⸨dir| lea 0x5(%rcx),%rsi⸩, 4⟩)
  , (0x4001bd, ⟨⸨dir| mov %rsi,0x28(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001c2, ⟨⸨dir| lea 0x6(%rcx),%rsi⸩, 4⟩)
  , (0x4001c6, ⟨⸨dir| mov %rsi,0x30(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001cb, ⟨⸨dir| lea 0x7(%rcx),%rsi⸩, 4⟩)
  , (0x4001cf, ⟨⸨dir| mov %rsi,0x38(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001d4, ⟨⸨dir| add $0x8,%rcx⸩, 4⟩)
  , (0x4001d8, ⟨⸨dir| cmp %rdx,%rcx⸩, 3⟩)
  , (0x4001db, ⟨⸨dir| jne so_400190⸩, 2⟩)
  , (0x4001dd, ⟨⸨dir| test %rax,%rax⸩, 3⟩)
  , (0x4001e0, ⟨⸨dir| je so_400292⸩, 6⟩)
  , (0x4001e6, ⟨⸨dir| nop 10⸩, 10⟩)
  , (0x4001f0, ⟨⸨dir| mov %rcx,0x0(%r13,%rcx,8)⸩, 5⟩)
  , (0x4001f5, ⟨⸨dir| inc %rcx⸩, 3⟩)
  , (0x4001f8, ⟨⸨dir| dec %rax⸩, 3⟩)
  , (0x4001fb, ⟨⸨dir| jne so_4001f0⸩, 2⟩)
  , (0x4001fd, ⟨⸨dir| mov %r15,0x8(%rsp)⸩, 5⟩)
  , (0x400202, ⟨⸨dir| mov %rbx,0x10(%rsp)⸩, 5⟩)
  , (0x400207, ⟨⸨dir| lea 0x8(%rsp),%rax⸩, 5⟩)
  , (0x40020c, ⟨⸨dir| mov %rax,0x18(%rsp)⸩, 5⟩)
  , (0x400211, ⟨⸨dir| cmp $0x1,%rbx⸩, 4⟩)
  , (0x400215, ⟨⸨dir| jne so_4002a6⸩, 6⟩)
  , (0x40021b, ⟨⸨dir| mov %r12,%rdi⸩, 3⟩)
  , (0x40021e, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x36d)))), 5⟩)
  , (0x400223, ⟨⸨dir| test %rax,%rax⸩, 3⟩)
  , (0x400226, ⟨⸨dir| je so_4002df⸩, 6⟩)
  , (0x40022c, ⟨⸨dir| xor %edx,%edx⸩, 2⟩)
  , (0x40022e, ⟨⸨dir| xor %esi,%esi⸩, 2⟩)
  , (0x400230, ⟨⸨dir| mov 0x0(%r13,%rsi,1),%rdi⸩, 5⟩)
  , (0x400235, ⟨⸨dir| cmp %rbx,%rdi⸩, 3⟩)
  , (0x400238, ⟨⸨dir| jae so_4002d7⸩, 6⟩)
  , (0x40023e, ⟨⸨dir| movzbl (%r15,%rdi,8),%ecx⸩, 5⟩)
  , (0x400243, ⟨⸨dir| mov $0x1,%r8d⸩, 6⟩)
  , (0x400249, ⟨⸨dir| shl %cl,%r8⸩, 3⟩)
  , (0x40024c, ⟨⸨dir| mov %rdx,(%rax,%rdi,8)⸩, 4⟩)
  , (0x400250, ⟨⸨dir| add %r8,%rdx⸩, 3⟩)
  , (0x400253, ⟨⸨dir| add $0x8,%rsi⸩, 4⟩)
  , (0x400257, ⟨⸨dir| cmp %rsi,%r12⸩, 3⟩)
  , (0x40025a, ⟨⸨dir| jne so_400230⸩, 2⟩)
  , (0x40025c, ⟨⸨dir| cmp $0x1,%rdx⸩, 4⟩)
  , (0x400260, ⟨⸨dir| adc $0xffffffffffffffff,%rdx⸩, 4⟩)
  , (0x400264, ⟨⸨dir| mov $0x7f,%ecx⸩, 5⟩)
  , (0x400269, ⟨⸨dir| bsr %rdx,%rcx⸩, 4⟩)
  , (0x40026d, ⟨⸨dir| xor $0xffffffffffffffc0,%rcx⸩, 4⟩)
  , (0x400271, ⟨⸨dir| add $0x41,%rcx⸩, 4⟩)
  , (0x400275, ⟨⸨dir| mov %rbx,(%r14)⸩, 3⟩)
  , (0x400278, ⟨⸨dir| mov %rax,0x8(%r14)⸩, 4⟩)
  , (0x40027c, ⟨⸨dir| mov %rbx,0x10(%r14)⸩, 4⟩)
  , (0x400280, ⟨⸨dir| mov %rcx,0x18(%r14)⸩, 4⟩)
  , (0x400284, ⟨⸨dir| add $0x20,%rsp⸩, 4⟩)
  , (0x400288, ⟨⸨dir| pop %rbx⸩, 1⟩)
  , (0x400289, ⟨⸨dir| pop %r12⸩, 2⟩)
  , (0x40028b, ⟨⸨dir| pop %r13⸩, 2⟩)
  , (0x40028d, ⟨⸨dir| pop %r14⸩, 2⟩)
  , (0x40028f, ⟨⸨dir| pop %r15⸩, 2⟩)
  , (0x400291, ⟨⸨dir| ret⸩, 1⟩)
  , (0x400292, ⟨⸨dir| mov %r15,0x8(%rsp)⸩, 5⟩)
  , (0x400297, ⟨⸨dir| mov %rbx,0x10(%rsp)⸩, 5⟩)
  , (0x40029c, ⟨⸨dir| lea 0x8(%rsp),%rax⸩, 5⟩)
  , (0x4002a1, ⟨⸨dir| mov %rax,0x18(%rsp)⸩, 5⟩)
  , (0x4002a6, ⟨⸨dir| cmp $0x15,%rbx⸩, 4⟩)
  , (0x4002aa, ⟨⸨dir| jae so_4002c2⸩, 2⟩)
  , (0x4002ac, ⟨⸨dir| mov %r13,%rdi⸩, 3⟩)
  , (0x4002af, ⟨⸨dir| mov %rbx,%rsi⸩, 3⟩)
  , (0x4002b2, ⟨⸨dir| mov %r15,%rdx⸩, 3⟩)
  , (0x4002b5, ⟨⸨dir| mov %rbx,%rcx⸩, 3⟩)
  , (0x4002b8, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x1d03)))), 5⟩)
  , (0x4002bd, ⟨⸨dir| jmp so_40021b⸩, 5⟩)
  , (0x4002c2, ⟨⸨dir| lea 0x18(%rsp),%rdx⸩, 5⟩)
  , (0x4002c7, ⟨⸨dir| mov %r13,%rdi⸩, 3⟩)
  , (0x4002ca, ⟨⸨dir| mov %rbx,%rsi⸩, 3⟩)
  , (0x4002cd, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x40e)))), 5⟩)
  , (0x4002d2, ⟨⸨dir| jmp so_40021b⸩, 5⟩)
  , (0x4002d7, ⟨⸨dir| mov %rbx,%rsi⸩, 3⟩)
  , (0x4002da, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x3da)))), 5⟩)
  , (0x4002df, ⟨.instr (.regular .W64 .W64 (.call (.rel (.int64 0x3ec)))), 5⟩) ]

def x1StackOffsetsLabels : List (Label × Int64) :=
  [ ("so_40016e", 0x40016e)
  , ("so_40017a", 0x40017a)
  , ("so_400190", 0x400190)
  , ("so_4001f0", 0x4001f0)
  , ("so_40021b", 0x40021b)
  , ("so_400230", 0x400230)
  , ("so_400275", 0x400275)
  , ("so_400292", 0x400292)
  , ("so_4002a6", 0x4002a6)
  , ("so_4002c2", 0x4002c2)
  , ("so_4002d7", 0x4002d7)
  , ("so_4002df", 0x4002df) ]

def x1StackOffsetsLabelsAt (pc : Int64) : List (Kraken.Sized Directive) :=
  (x1StackOffsetsLabels.filter (·.2 == pc)).map fun (name, _) => ⟨.label name, 0⟩

def x1StackOffsetsText : Executable :=
  ⟨0x400120, x1StackOffsetsCode.flatMap fun (pc, instr) => x1StackOffsetsLabelsAt pc ++ [instr]⟩

structure X1StackOffsetsAt (e : Executable) : Prop where
  directiveAt : ∀ pc instr, (pc, instr) ∈ x1StackOffsetsCode →
    e.directivesAtAddress pc = x1StackOffsetsLabelsAt pc ++ [instr]
  labelAt : ∀ name addr, (name, addr) ∈ x1StackOffsetsLabels → e.labels.label? name = some addr

private def addressed : Int64 → List (Kraken.Sized Directive) → List (Kraken.Addressable Directive)
  | _, [] => []
  | start, d :: ds => { d with addr := start } :: addressed (start + .ofNat d.size) ds

private theorem withAddressesAddressed (start : Int64) (program : List (Kraken.Sized Directive)) :
    Kraken.Executable.withAddresses ⟨start, program⟩ = addressed start program := by
  induction program generalizing start with
  | nil => rw [Kraken.Executable.withAddresses]; rfl
  | cons d ds ih => rw [Kraken.Executable.withAddresses, ih]; rfl

private def sizedKey (d : Kraken.Sized Directive) : Directive × Nat := (d.directive, d.size)

private def textAt (pc : Int64) : List (Kraken.Sized Directive) :=
  let rows := addressed 0x400120 x1StackOffsetsText.program
  ((rows.dropWhile (·.addr ≠ pc)).takeWhile (·.addr = pc)).map (·.toSized)

private def textLabel (name : Label) : Option Int64 :=
  (addressed 0x400120 x1StackOffsetsText.program).findSome? fun d =>
    if d.directive = .label name then some d.addr else none

set_option maxRecDepth 8192 in
private theorem textRows :
    x1StackOffsetsCode.all (fun (pc, instr) =>
      decide ((textAt pc).map sizedKey = (x1StackOffsetsLabelsAt pc ++ [instr]).map sizedKey)) =
        true := by
  decide +kernel

set_option maxRecDepth 8192 in
private theorem textLabels :
    x1StackOffsetsLabels.all (fun (name, addr) => decide (textLabel name = some addr)) = true := by
  decide +kernel

private theorem sizedKeysEq {xs ys : List (Kraken.Sized Directive)}
    (h : xs.map sizedKey = ys.map sizedKey) : xs = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp_all
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      cases x
      cases y
      simp only [List.map_cons, List.cons.injEq, sizedKey, Prod.mk.injEq] at h
      rw [h.1.1, h.1.2, ih h.2]

theorem x1StackOffsetsTextAt : X1StackOffsetsAt x1StackOffsetsText := by
  constructor
  · intro pc instr row
    have check := of_decide_eq_true (List.all_eq_true.mp textRows _ row)
    have text : x1StackOffsetsText.directivesAtAddress pc = textAt pc := by
      simp only [Kraken.Executable.directivesAtAddress, textAt]
      rw [show x1StackOffsetsText = ⟨0x400120, x1StackOffsetsText.program⟩ from rfl,
        withAddressesAddressed]
    rw [text]
    exact sizedKeysEq check
  · intro name addr label
    have check := of_decide_eq_true (List.all_eq_true.mp textLabels _ label)
    change x1StackOffsetsText.withAddresses.findSome? (fun d =>
      if d.directive.isLabel name then some d.addr else none) = some addr
    have isLabel : (fun d : Kraken.Addressable Directive =>
        if d.directive.isLabel name then some d.addr else none) =
        fun d => if d.directive = .label name then some d.addr else none := by
      funext d
      by_cases h : d.directive = .label name <;> simp [h]
    rw [isLabel, show x1StackOffsetsText = ⟨0x400120, x1StackOffsetsText.program⟩ from rfl,
      withAddressesAddressed]
    exact check

private theorem interpLabels [Kraken.Labels] (names : List Label) (ds : List (Kraken.Sized Directive))
    (s : MachineData) (pc : Int64) (ret : Int64 → MachineData → Effects) :
    Directives.interp ((names.map fun name => ⟨.label name, 0⟩) ++ ds) s pc ret =
      Directives.interp ds s pc ret := by
  induction names with
  | nil => rfl
  | cons name names ih =>
    simp only [List.map_cons, List.cons_append, Directives.interp, Directive.interp]
    rw [show pc + Int64.ofNat 0 = pc by simp]
    exact ih

theorem x1StackOffsetsStep {e : Executable} (placed : X1StackOffsetsAt e)
    {pc : Int64} {instr : Kraken.Sized Directive} (row : (pc, instr) ∈ x1StackOffsetsCode)
    (s : MachineData) (next : MachineState → Effects) :
    e.step ⟨s, pc⟩ next = @Directives.interp e.labels [instr] s pc (fun pc s => next ⟨s, pc⟩) := by
  simp only [Executable.step, placed.directiveAt pc instr row, x1StackOffsetsLabelsAt]
  letI := e.labels
  have labels := interpLabels ((x1StackOffsetsLabels.filter (·.2 == pc)).map Prod.fst) [instr] s pc
    (fun pc s => next ⟨s, pc⟩)
  simpa only [List.map_map, Function.comp_def] using labels

theorem x1StackOffsetsStepTransfer {e : Executable} (placed : X1StackOffsetsAt e)
    {pc : Int64} {instr : Kraken.Sized Directive} (row : (pc, instr) ∈ x1StackOffsetsCode)
    (s : MachineData) (next : MachineState → Effects) :
    e.step ⟨s, pc⟩ next = x1StackOffsetsText.step ⟨s, pc⟩ next := by
  rw [x1StackOffsetsStep placed row, x1StackOffsetsStep x1StackOffsetsTextAt row]
  let names := x1StackOffsetsLabels.map Prod.fst
  let shared : Kraken.Labels :=
    ⟨fun l => if l ∈ names then x1StackOffsetsText.labels.label? l else none⟩
  have toText : shared ⊆ x1StackOffsetsText.labels := by
    intro l a h
    change (if l ∈ names then x1StackOffsetsText.labels.label? l else none) = some a at h
    split at h
    · exact h
    · contradiction
  have toPlaced : shared ⊆ e.labels := by
    intro l a h
    change (if l ∈ names then x1StackOffsetsText.labels.label? l else none) = some a at h
    split at h
    · rename_i named
      obtain ⟨⟨name, addr⟩, label, rfl⟩ := List.mem_map.mp named
      rw [placed.labelAt name addr label, ← x1StackOffsetsTextAt.labelAt name addr label]
      exact h
    · contradiction
  have rowLabels : ∀ row ∈ x1StackOffsetsCode, ∀ l ∈ row.2.directive.usedLabels, l ∈ names := by
    decide +kernel
  have used : ∀ c ∈ [instr], ∀ l ∈ c.directive.usedLabels, (shared.label? l).isSome := by
    intro c hc l hl
    rw [List.mem_singleton] at hc
    subst c
    change (if l ∈ names then x1StackOffsetsText.labels.label? l else none).isSome
    have named := rowLabels _ row l hl
    rw [ite_eq_left named]
    obtain ⟨⟨name, addr⟩, label, rfl⟩ := List.mem_map.mp named
    rw [x1StackOffsetsTextAt.labelAt name addr label]
    rfl
  exact (Directives.interp_mono toPlaced _ used _ _ _).symm.trans
    (Directives.interp_mono toText _ used _ _ _)

theorem x1StackOffsetsLabelTransfer {e : Executable} (placed : X1StackOffsetsAt e)
    {name : Label} {addr : Int64} (label : (name, addr) ∈ x1StackOffsetsLabels) :
    e.labels.label? name = x1StackOffsetsText.labels.label? name := by
  rw [placed.labelAt name addr label, x1StackOffsetsTextAt.labelAt name addr label]

private theorem x1BsrStep {e : Executable} (placed : X1StackOffsetsAt e) (s : MachineData)
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x400269⟩ post ↔ ∀ status : StatusFlags,
      post ⟨{ (if s.regs.rdx = 0 then s else
          { s with regs := { s.regs with rcx := UInt64.ofBitVec (63#64 - s.regs.rdx.toBitVec.clz) } })
        with status := { status with zf := s.regs.rdx = 0 } }, 0x40026d⟩ := by
  unfold step1
  rw [x1StackOffsetsStep (pc := 0x400269) (instr := ⟨⸨dir| bsr %rdx,%rcx⸩, 4⟩) placed
    (List.mem_of_getElem? (i := 82) rfl)]
  simp only [Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    RegOrMem.interp, Effects.All]
  have rdx : s.regs.get (.low .rdx .W64) = s.regs.rdx.toBitVec := by
    simp [Reg64s.get, Reg64s.get64, Reg.base, Reg.offset, BitVec.take, BitVec.drop]
  have pc : (0x400269 : Int64) + Int64.ofNat 4 = 0x40026d := by decide
  rw [rdx, pc]
  by_cases zero : s.regs.rdx = 0
  · simp [zero]
  · have nonzero : (s.regs.rdx.toBitVec == 0) = false := by
      simpa [← UInt64.toBitVec_inj] using zero
    simp only [nonzero, zero, Bool.false_eq_true, ↓reduceIte, decide_false]
    rfl

theorem x1StackOffsetsBsrNonzero {e : Executable} (placed : X1StackOffsetsAt e) (s : MachineData)
    (nonzero : s.regs.rdx ≠ 0) (post : MachineState → Prop) :
    step1 e ⟨s, 0x400269⟩ post ↔ ∀ status : StatusFlags,
      post ⟨{ s with
        regs := { s.regs with rcx := UInt64.ofBitVec (63#64 - s.regs.rdx.toBitVec.clz) }
        status := { status with zf := false } }, 0x40026d⟩ := by
  rw [x1BsrStep placed]
  simp only [nonzero, ↓reduceIte, decide_false]

theorem x1StackOffsetsBsrZero {e : Executable} (placed : X1StackOffsetsAt e) (s : MachineData)
    (zero : s.regs.rdx = 0) (post : MachineState → Prop) :
    step1 e ⟨s, 0x400269⟩ post ↔ ∀ status : StatusFlags,
      post ⟨{ s with status := { status with zf := true } }, 0x40026d⟩ := by
  rw [x1BsrStep placed]
  simp only [zero, ↓reduceIte, decide_true]

theorem x1StackOffsetsRowEnds :
    0x400120 :: x1StackOffsetsCode.map (fun (pc, instr) => pc + .ofNat instr.size) =
      x1StackOffsetsCode.map Prod.fst ++ [0x4002e4] := by
  decide +kernel

def x1BranchLabel? : Int64 × Kraken.Sized Directive → Option (Int64 × Label)
  | (pc, ⟨.instr (.regular _ _ (.jcc _ name)), _⟩) => some (pc, name)
  | (pc, ⟨.instr (.regular _ _ (.jmp (.rel (.sub (.label name) .after_current_instruction)))), _⟩) =>
    some (pc, name)
  | _ => none

theorem x1StackOffsetsBranchTargets :
    x1StackOffsetsCode.filterMap (fun row => (x1BranchLabel? row).bind fun (pc, name) =>
      (x1StackOffsetsLabels.lookup name).map (pc, ·)) =
      [ (0x400136, 0x40016e), (0x400153, 0x4002df), (0x400165, 0x40017a), (0x400169, 0x4001f0)
      , (0x400175, 0x400275), (0x4001db, 0x400190), (0x4001e0, 0x400292), (0x4001fb, 0x4001f0)
      , (0x400215, 0x4002a6), (0x400226, 0x4002df), (0x400238, 0x4002d7), (0x40025a, 0x400230)
      , (0x4002aa, 0x4002c2), (0x4002bd, 0x40021b), (0x4002d2, 0x40021b) ] := by
  decide +kernel

def x1CallTarget? : Int64 × Kraken.Sized Directive → Option (Int64 × Int64)
  | (pc, ⟨.instr (.regular _ _ (.call (.rel (.int64 rel)))), size⟩) =>
    some (pc, pc + .ofNat size + rel)
  | _ => none

theorem x1StackOffsetsCallTargets :
    x1StackOffsetsCode.filterMap x1CallTarget? =
      [ (0x40014b, 0x400520), (0x40021e, 0x400590), (0x4002b8, 0x401fc0)
      , (0x4002cd, 0x4006e0), (0x4002da, 0x4006b9), (0x4002df, 0x4006d0) ] := by
  decide +kernel

#print axioms x1StackOffsetsTextAt
#print axioms x1StackOffsetsStep
#print axioms x1StackOffsetsStepTransfer
#print axioms x1StackOffsetsLabelTransfer
#print axioms x1StackOffsetsBsrNonzero
#print axioms x1StackOffsetsBsrZero
#print axioms x1StackOffsetsCallTargets
#print axioms x1StackOffsetsRowEnds
#print axioms x1StackOffsetsBranchTargets

end LeanVM.X1

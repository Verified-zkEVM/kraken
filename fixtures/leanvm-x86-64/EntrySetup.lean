import StubFileBinding

namespace LeanVM.Admission

def cliStart : Kraken.Sized Directive :=
  ⟨.label "_start", 0⟩

def cliArgcCmp : Kraken.Sized Directive :=
  ⟨⸨dir| cmpq   $0x2,(%rsp)⸩, 5⟩

def cliJneFail : Kraken.Sized Directive :=
  ⟨⸨dir| jne fail⸩, 6⟩

def cliArgvLoad : Kraken.Sized Directive :=
  ⟨⸨dir| mov    0x10(%rsp),%rax⸩, 5⟩

def cliByteLoad : Kraken.Sized Directive :=
  ⟨⸨dir| movzbl (%rax),%ebx⸩, 3⟩

def cliSelectorSub : Kraken.Sized Directive :=
  ⟨⸨dir| sub    $0x30,%ebx⸩, 3⟩

def cliSelectorCmp : Kraken.Sized Directive :=
  ⟨⸨dir| cmp    $0xa,%ebx⸩, 3⟩

def cliSelectorJa : Kraken.Sized Directive :=
  ⟨⸨dir| ja fail⸩, 6⟩

def cliStackAlign : Kraken.Sized Directive :=
  ⟨⸨dir| and    $0xfffffffffffffff0,%rsp⸩, 4⟩

def cliMmapNumber : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x9,%eax⸩, 5⟩

def cliArenaAddress : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x20000000,%edi⸩, 5⟩

def cliArenaLength : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x58000000,%esi⸩, 5⟩

def cliReadWrite : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x3,%edx⸩, 5⟩

def cliMmapFlags : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x100022,%r10d⸩, 6⟩

def cliMmapFd : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0xffffffffffffffff,%r8⸩, 7⟩

def cliMmapOffset : Kraken.Sized Directive :=
  ⟨⸨dir| xor    %r9d,%r9d⸩, 3⟩

def cliSyscall : Kraken.Sized Directive :=
  ⟨.byteArray ⟨#[0x0f, 0x05]⟩, 2⟩

def cliArenaCheck : Kraken.Sized Directive :=
  ⟨⸨dir| cmp    $0x20000000,%rax⸩, 6⟩

def cliGuardAddress : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x10000000,%edi⸩, 5⟩

def cliGuardLength : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x11000,%esi⸩, 5⟩

def cliGuardProt : Kraken.Sized Directive :=
  ⟨⸨dir| xor    %edx,%edx⸩, 2⟩

def cliGuardCheck : Kraken.Sized Directive :=
  ⟨⸨dir| cmp    $0x10000000,%rax⸩, 6⟩

def cliMprotectNumber : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0xa,%eax⸩, 5⟩

def cliStackAddress : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x10001000,%edi⸩, 5⟩

def cliStackLength : Kraken.Sized Directive :=
  ⟨⸨dir| mov    $0x10000,%esi⸩, 5⟩

def cliStackCheck : Kraken.Sized Directive :=
  ⟨⸨dir| test   %rax,%rax⸩, 3⟩

structure StockCliSelectionAt (e : Executable) : Prop where
  argcCmp : e.directivesAtAddress 0x4002f0 = [cliStart, cliArgcCmp]
  argcJne : e.directivesAtAddress 0x4002f5 = [cliJneFail]
  argvLoad : e.directivesAtAddress 0x4002fb = [cliArgvLoad]
  byteLoad : e.directivesAtAddress 0x400300 = [cliByteLoad]
  selectorSub : e.directivesAtAddress 0x400303 = [cliSelectorSub]
  selectorCmp : e.directivesAtAddress 0x400306 = [cliSelectorCmp]
  selectorJa : e.directivesAtAddress 0x400309 = [cliSelectorJa]
  stackAlign : e.directivesAtAddress 0x40030f = [cliStackAlign]
  arenaNumber : e.directivesAtAddress 0x400313 = [cliMmapNumber]
  arenaAddress : e.directivesAtAddress 0x400318 = [cliArenaAddress]
  arenaLength : e.directivesAtAddress 0x40031d = [cliArenaLength]
  arenaProt : e.directivesAtAddress 0x400322 = [cliReadWrite]
  arenaFlags : e.directivesAtAddress 0x400327 = [cliMmapFlags]
  arenaFd : e.directivesAtAddress 0x40032d = [cliMmapFd]
  arenaOffset : e.directivesAtAddress 0x400334 = [cliMmapOffset]
  failLabel : e.labels.label? "fail" = some 0x40050f

structure StockSetupChecksAt (e : Executable) : Prop where
  arenaCall : e.directivesAtAddress 0x400337 = [cliSyscall]
  arenaCheck : e.directivesAtAddress 0x400339 = [cliArenaCheck]
  arenaJne : e.directivesAtAddress 0x40033f = [cliJneFail]
  guardNumber : e.directivesAtAddress 0x400345 = [cliMmapNumber]
  guardAddress : e.directivesAtAddress 0x40034a = [cliGuardAddress]
  guardLength : e.directivesAtAddress 0x40034f = [cliGuardLength]
  guardProt : e.directivesAtAddress 0x400354 = [cliGuardProt]
  guardFlags : e.directivesAtAddress 0x400356 = [cliMmapFlags]
  guardFd : e.directivesAtAddress 0x40035c = [cliMmapFd]
  guardOffset : e.directivesAtAddress 0x400363 = [cliMmapOffset]
  guardCall : e.directivesAtAddress 0x400366 = [cliSyscall]
  guardCheck : e.directivesAtAddress 0x400368 = [cliGuardCheck]
  guardJne : e.directivesAtAddress 0x40036e = [cliJneFail]
  stackNumber : e.directivesAtAddress 0x400374 = [cliMprotectNumber]
  stackAddress : e.directivesAtAddress 0x400379 = [cliStackAddress]
  stackLength : e.directivesAtAddress 0x40037e = [cliStackLength]
  stackProt : e.directivesAtAddress 0x400383 = [cliReadWrite]
  stackCall : e.directivesAtAddress 0x400388 = [cliSyscall]
  stackCheck : e.directivesAtAddress 0x40038a = [cliStackCheck]
  stackJne : e.directivesAtAddress 0x40038d = [cliJneFail]
  failLabel : e.labels.label? "fail" = some 0x40050f

def cliCompareFlags {w : Nat} (a b : BitVec w) : StatusFlags :=
  let v := a - b
  StatusFlags.from_result v {
    cf := v.unsigned != a.unsigned - b.unsigned
    af := (v.take 4).unsigned != (a.take 4).unsigned - (b.take 4).unsigned
    of := v.signed != a.signed - b.signed }

def cliLogicFlags {w : Nat} (v : BitVec w) (af : Bool) : StatusFlags :=
  StatusFlags.from_result v { cf := false, af, of := false }

def cliSelectorOffset (byte : UInt8) : BitVec 32 :=
  byte.toBitVec.setWidth 32 - 48#32

def CliSelectorByte (byte : UInt8) : Prop :=
  48 ≤ byte.toNat ∧ byte.toNat ≤ 58

instance (byte : UInt8) : Decidable (CliSelectorByte byte) :=
  inferInstanceAs (Decidable (48 ≤ byte.toNat ∧ byte.toNat ≤ 58))

def cliArgcFailure (s : MachineData) (argc : UInt64) : MachineState :=
  ⟨{ s with status := cliCompareFlags argc.toBitVec 2#64 }, 0x40050f⟩

def cliSelectorFailure (s : MachineData) (argv1 : UInt64) (byte : UInt8) : MachineState :=
  ⟨{ s with
      regs := { s.regs with
        rax := argv1, rbx := UInt64.ofBitVec ((cliSelectorOffset byte).setWidth 64) }
      status := cliCompareFlags (cliSelectorOffset byte) 10#32 }, 0x40050f⟩

def cliSelectedData (s : MachineData) (byte : UInt8) (af : Bool) : MachineData :=
  { s with
    regs := { s.regs with
      rax := 9, rbx := UInt64.ofNat (byte.toNat - 48), rdx := 3, rsi := 0x58000000,
      rdi := 0x20000000, rsp := s.regs.rsp &&& 0xfffffffffffffff0, r8 := 0xffffffffffffffff,
      r9 := 0, r10 := 0x100022 }
    status := cliLogicFlags 0#32 af }

private theorem loadThen [Labels] (s : MachineData) (addr : BitVec 64) (w : Width) (i : Int)
    (read : s.dmem.loadInt addr w.bytes = some i) (ret : w.type → MachineData → Effects)
    (post : MachineState → Prop) :
    (s.load addr w ret).All post ↔ (ret (.ofInt _ i) s).All post := by
  unfold MachineData.load
  rw [Effects.All_require_read_access]
  simp only [read]

private theorem failJccStep (e : Executable) (failAt : e.labels.label? "fail" = some 0x40050f)
    (cc : CondCode) (pc : Int64) (size : Nat)
    (code : e.directivesAtAddress pc = [⟨.instr (.regular .W64 .W64 (.jcc cc "fail")), size⟩])
    (s : MachineData) (post : MachineState → Prop) :
    step1 e ⟨s, pc⟩ post ↔
      post ⟨s, if cc.interp s.status then 0x40050f else pc + Int64.ofNat size⟩ := by
  unfold step1 Executable.step
  rw [code]
  letI := e.labels
  cases cond : cc.interp s.status
  · simp [Directives.interp, Directive.interp, Instr.interp, Operation.interp, cond, Effects.All]
  · simp [Directives.interp, Directive.interp, Instr.interp, Operation.interp, cond, Effects.All]
    rw [show (label? "fail" : Option Int64) = some 0x40050f from failAt]

private theorem argcCmpStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (argc : UInt64) (read : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x4002f0⟩ post ↔
      post ⟨{ s with status := cliCompareFlags argc.toBitVec 2#64 }, 0x4002f5⟩ := by
  unfold step1 Executable.step
  rw [code.argcCmp]
  simp only [cliStart, cliArgcCmp, Directives.interp, Directive.interp, Instr.interp,
    Operation.interp, Operand.interp, RegOrMem.interp, AddrExpr.interp, ConstExpr.interp]
  simp only [Width.bits, Reg64s.get64, BitVec.toAddressSize, AddressSize.address_size,
    BitVec.signed, BitVec.zeroExtend_eq_setWidth, BitVec.setWidth_eq, BitVec.take,
    BitVec.extractLsb'_eq_self]
  have zero : (0 : Int64).toInt = 0 := by decide
  rw [zero, Int.add_zero, Int.add_zero, BitVec.ofInt_toInt]
  letI := e.labels
  simp only [Effects.All]
  rw [loadThen _ _ _ _ read]
  have decode : BitVec.ofInt 64 (argc.toNat : Int) = argc.toBitVec := by
    rw [BitVec.ofInt_natCast]
    apply BitVec.eq_of_toNat_eq
    simp
  simp only [decode]
  rfl

private theorem argvLoadStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (argv1 : UInt64)
    (read : s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x4002fb⟩ post ↔
      post ⟨{ s with regs := { s.regs with rax := argv1 } }, 0x400300⟩ := by
  unfold step1 Executable.step
  rw [code.argvLoad]
  simp only [cliArgvLoad, Directives.interp, Directive.interp, Instr.interp,
    Operation.interp, Operand.interp, RegOrMem.interp, AddrExpr.interp, ConstExpr.interp]
  simp only [Width.bits, Reg64s.get64, BitVec.toAddressSize, AddressSize.address_size,
    BitVec.signed, BitVec.zeroExtend_eq_setWidth, BitVec.setWidth_eq, BitVec.take,
    BitVec.extractLsb'_eq_self, Int.add_zero]
  have sixteen : (16 : Int64).toInt = 16 := by decide
  have offset : BitVec.ofInt 64 16 = 16#64 := by decide
  rw [sixteen, BitVec.ofInt_add, BitVec.ofInt_toInt, offset]
  letI := e.labels
  simp only [Effects.All]
  rw [loadThen _ _ _ _ read]
  have decode : BitVec.ofInt 64 (argv1.toNat : Int) = argv1.toBitVec := by
    rw [BitVec.ofInt_natCast]
    apply BitVec.eq_of_toNat_eq
    simp
  simp only [decode]
  rfl

private theorem byteLoadStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (byte : UInt8) (read : s.dmem.loadInt s.regs.rax.toBitVec 1 = some (byte.toNat : Int))
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x400300⟩ post ↔
      post ⟨{ s with regs := { s.regs with
        rbx := UInt64.ofBitVec ((byte.toBitVec.setWidth 32).setWidth 64) } }, 0x400303⟩ := by
  unfold step1 Executable.step
  rw [code.byteLoad]
  simp only [cliByteLoad, Directives.interp, Directive.interp, Instr.interp,
    Operation.interp, RegOrMem.interp, AddrExpr.interp, ConstExpr.interp]
  simp only [Width.bits, Reg64s.get64, BitVec.toAddressSize, AddressSize.address_size,
    BitVec.signed, BitVec.zeroExtend_eq_setWidth, BitVec.setWidth_eq, BitVec.take,
    BitVec.extractLsb'_eq_self]
  have zero : (0 : Int64).toInt = 0 := by decide
  rw [zero, Int.add_zero, Int.add_zero, BitVec.ofInt_toInt]
  letI := e.labels
  simp only [Effects.All]
  rw [loadThen _ _ _ _ read]
  have decode : BitVec.ofInt 8 (byte.toNat : Int) = byte.toBitVec := by
    rw [BitVec.ofInt_natCast]
    apply BitVec.eq_of_toNat_eq
    simp
  simp only [decode]
  rfl

private theorem low32Rbx (r : Reg64s) (x : BitVec 32)
    (h : r.rbx = UInt64.ofBitVec (x.setWidth 64)) :
    r.get (.low .rbx .W32) = x := by
  simp only [Reg64s.get, Reg64s.get64, Reg.base, Reg.offset, h]
  apply BitVec.eq_of_toNat_eq
  simp [BitVec.take, BitVec.drop]
  exact x.isLt

private theorem digitSubStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (byte : UInt8) (rbx : s.regs.rbx = UInt64.ofBitVec ((byte.toBitVec.setWidth 32).setWidth 64))
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x400303⟩ post ↔
      post ⟨{ s with
        regs := { s.regs with rbx := UInt64.ofBitVec ((cliSelectorOffset byte).setWidth 64) }
        status := cliCompareFlags (byte.toBitVec.setWidth 32) 48#32 }, 0x400306⟩ := by
  unfold step1 Executable.step
  rw [code.selectorSub]
  simp only [cliSelectorSub, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, ConstExpr.interp, MachineData.set, MachineData.setReg]
  rw [low32Rbx _ _ rbx]
  rfl

private theorem digitCmpStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (byte : UInt8) (rbx : s.regs.rbx = UInt64.ofBitVec ((cliSelectorOffset byte).setWidth 64))
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x400306⟩ post ↔
      post ⟨{ s with status := cliCompareFlags (cliSelectorOffset byte) 10#32 }, 0x400309⟩ := by
  unfold step1 Executable.step
  rw [code.selectorCmp]
  simp only [cliSelectorCmp, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, ConstExpr.interp]
  rw [low32Rbx _ _ rbx]
  rfl

private theorem stackAlignStep (e : Executable) (code : StockCliSelectionAt e) (s : MachineData)
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x40030f⟩ post ↔ ∀ af, post ⟨{ s with
      regs := { s.regs with rsp := s.regs.rsp &&& 0xfffffffffffffff0 }
      status := cliLogicFlags (s.regs.rsp &&& 0xfffffffffffffff0).toBitVec af }, 0x400313⟩ := by
  unfold step1 Executable.step
  rw [code.stackAlign]
  simp only [cliStackAlign, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, ConstExpr.interp, MachineData.set, MachineData.setReg]
  have rsp : s.regs.get (.low .rsp .W64) = s.regs.rsp.toBitVec := by
    simp [Reg64s.get, Reg64s.get64, Reg.base, Reg.offset, BitVec.take, BitVec.drop]
  rw [rsp]
  exact Iff.rfl

private theorem selectionMovesStep (e : Executable) (code : StockCliSelectionAt e)
    (s : MachineData) (post : MachineState → Prop) :
    (step1 e ⟨s, 0x400313⟩ post ↔
      post ⟨{ s with regs := { s.regs with rax := 9 } }, 0x400318⟩) ∧
    (step1 e ⟨s, 0x400318⟩ post ↔
      post ⟨{ s with regs := { s.regs with rdi := 0x20000000 } }, 0x40031d⟩) ∧
    (step1 e ⟨s, 0x40031d⟩ post ↔
      post ⟨{ s with regs := { s.regs with rsi := 0x58000000 } }, 0x400322⟩) ∧
    (step1 e ⟨s, 0x400322⟩ post ↔
      post ⟨{ s with regs := { s.regs with rdx := 3 } }, 0x400327⟩) ∧
    (step1 e ⟨s, 0x400327⟩ post ↔
      post ⟨{ s with regs := { s.regs with r10 := 0x100022 } }, 0x40032d⟩) ∧
    (step1 e ⟨s, 0x40032d⟩ post ↔
      post ⟨{ s with regs := { s.regs with r8 := 0xffffffffffffffff } }, 0x400334⟩) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> unfold step1 Executable.step
  · rw [code.arenaNumber]; rfl
  · rw [code.arenaAddress]; rfl
  · rw [code.arenaLength]; rfl
  · rw [code.arenaProt]; rfl
  · rw [code.arenaFlags]; rfl
  · rw [code.arenaFd]; rfl

private theorem offsetXorStep (e : Executable) (pc : Int64)
    (code : e.directivesAtAddress pc = [cliMmapOffset]) (s : MachineData)
    (post : MachineState → Prop) :
    step1 e ⟨s, pc⟩ post ↔ ∀ af, post ⟨{ s with
      regs := { s.regs with r9 := 0 }
      status := cliLogicFlags 0#32 af }, pc + Int64.ofNat 3⟩ := by
  unfold step1 Executable.step
  rw [code]
  simp only [cliMmapOffset, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, MachineData.set, MachineData.setReg, BitVec.xor_self]
  exact Iff.rfl

theorem cliSelectorAbove (byte : UInt8) :
    CondCode.a.interp (cliCompareFlags (cliSelectorOffset byte) 10#32) =
      !decide (CliSelectorByte byte) := by
  have all : ∀ n, n < 256 →
      CondCode.a.interp (cliCompareFlags (cliSelectorOffset (UInt8.ofNat n)) 10#32) =
        !decide (CliSelectorByte (UInt8.ofNat n)) := by
    decide +kernel
  have := all byte.toNat byte.toNat_lt
  rwa [UInt8.ofNat_toNat] at this

private theorem cliSelectorValue (byte : UInt8) (digit : CliSelectorByte byte) :
    UInt64.ofBitVec ((cliSelectorOffset byte).setWidth 64) = UInt64.ofNat (byte.toNat - 48) := by
  have all : ∀ n, n < 256 → CliSelectorByte (UInt8.ofNat n) →
      UInt64.ofBitVec ((cliSelectorOffset (UInt8.ofNat n)).setWidth 64) =
        UInt64.ofNat ((UInt8.ofNat n).toNat - 48) := by
    decide +kernel
  have := all byte.toNat byte.toNat_lt
  rw [UInt8.ofNat_toNat] at this
  exact this digit

private theorem jccFallThrough (e : Executable) (failAt : e.labels.label? "fail" = some 0x40050f)
    (cc : CondCode) (pc : Int64) (size : Nat)
    (code : e.directivesAtAddress pc = [⟨.instr (.regular .W64 .W64 (.jcc cc "fail")), size⟩])
    (s : MachineData) (stay : cc.interp s.status = false) (next : Int64)
    (fits : pc + Int64.ofNat size = next) (post : MachineState → Prop) :
    step1 e ⟨s, pc⟩ post ↔ post ⟨s, next⟩ := by
  rw [failJccStep e failAt cc pc size code s post, stay, ← fits]
  rfl

private theorem cliCompareZf {w : Nat} (a b : BitVec w) : (cliCompareFlags a b).zf = (a == b) := by
  simp only [cliCompareFlags, StatusFlags.from_result]
  rw [show BitVec.zero w = 0#w from rfl]
  by_cases h : a = b
  · subst h
    simp
  · have ne : a - b ≠ 0#w := fun z => h (by
      rw [← BitVec.sub_add_cancel a b, z, BitVec.zero_add])
    rw [beq_eq_false_iff_ne.mpr ne, beq_eq_false_iff_ne.mpr h]

private theorem jccTaken (e : Executable) (failAt : e.labels.label? "fail" = some 0x40050f)
    (cc : CondCode) (pc : Int64) (size : Nat)
    (code : e.directivesAtAddress pc = [⟨.instr (.regular .W64 .W64 (.jcc cc "fail")), size⟩])
    (s : MachineData) (taken : cc.interp s.status = true) (post : MachineState → Prop) :
    step1 e ⟨s, pc⟩ post ↔ post ⟨s, 0x40050f⟩ := by
  rw [failJccStep e failAt cc pc size code s post, taken]
  rfl

private theorem advance {e : Executable} {post : MachineState → Prop} {s t : MachineState}
    (step : ∀ q, step1 e s q ↔ q t) (next : Eventually (step1 e) post t) :
    Eventually (step1 e) post s :=
  .step s (· = t) ((step _).mpr rfl) (fun _ eq => eq ▸ next)

private theorem advanceFlag {e : Executable} {post : MachineState → Prop} {s : MachineState}
    {t : Bool → MachineState} (step : ∀ q, step1 e s q ↔ ∀ af, q (t af))
    (next : ∀ af, Eventually (step1 e) post (t af)) : Eventually (step1 e) post s :=
  .step s (fun u => ∃ af, u = t af) ((step _).mpr fun af => ⟨af, rfl⟩)
    (fun _ ⟨af, eq⟩ => eq ▸ next af)

theorem stockCliSelectionEventually (e : Executable) (code : StockCliSelectionAt e)
    (s : MachineData) (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int))
    (post : MachineState → Prop)
    (argcRejected : argc ≠ 2 → Eventually (step1 e) post (cliArgcFailure s argc))
    (selectorRejected : argc = 2 → ¬ CliSelectorByte byte →
      Eventually (step1 e) post (cliSelectorFailure s argv1 byte))
    (selected : argc = 2 → CliSelectorByte byte → ∀ af,
      Eventually (step1 e) post ⟨cliSelectedData s byte af, 0x400337⟩) :
    Eventually (step1 e) post ⟨s, 0x4002f0⟩ := by
  apply advance (argcCmpStep e code s argc argcRead)
  by_cases two : argc = 2
  case neg =>
    have ne : argc.toBitVec ≠ 2#64 := fun h => two (UInt64.toBitVec_inj.mp h)
    apply advance (jccTaken e code.failLabel .nz 0x4002f5 6 code.argcJne _
      (by simp [CondCode.interp, cliCompareZf, ne]))
    exact argcRejected two
  subst two
  refine advance (jccFallThrough e code.failLabel .nz 0x4002f5 6 code.argcJne _ rfl 0x4002fb
    (by decide)) ?_
  refine advance (argvLoadStep e code _ argv1 ?_) ?_
  · exact argvRead rfl
  refine advance (byteLoadStep e code _ byte ?_) ?_
  · exact byteRead rfl
  refine advance (digitSubStep e code _ byte rfl) ?_
  refine advance (digitCmpStep e code _ byte rfl) ?_
  by_cases digit : CliSelectorByte byte
  case neg =>
    apply advance (jccTaken e code.failLabel .a 0x400309 6 code.selectorJa _
      (by rw [cliSelectorAbove]; simp [digit]))
    exact selectorRejected rfl digit
  refine advance (jccFallThrough e code.failLabel .a 0x400309 6 code.selectorJa _
    (by rw [cliSelectorAbove]; simp [digit]) 0x40030f (by decide)) ?_
  apply advanceFlag (stackAlignStep e code _)
  intro _
  refine advance (fun q => (selectionMovesStep e code _ q).1) ?_
  refine advance (fun q => (selectionMovesStep e code _ q).2.1) ?_
  refine advance (fun q => (selectionMovesStep e code _ q).2.2.1) ?_
  refine advance (fun q => (selectionMovesStep e code _ q).2.2.2.1) ?_
  refine advance (fun q => (selectionMovesStep e code _ q).2.2.2.2.1) ?_
  refine advance (fun q => (selectionMovesStep e code _ q).2.2.2.2.2) ?_
  apply advanceFlag (offsetXorStep e 0x400334 code.arenaOffset _)
  intro af
  have done := selected rfl digit af
  unfold cliSelectedData at done
  rw [← cliSelectorValue byte digit] at done
  exact done

theorem stockCliSelectionOutcome (e : Executable) (code : StockCliSelectionAt e)
    (s : MachineData) (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int)) :
    Eventually (step1 e) (fun t =>
      (argc ≠ 2 ∧ t = cliArgcFailure s argc) ∨
      (argc = 2 ∧ ¬ CliSelectorByte byte ∧ t = cliSelectorFailure s argv1 byte) ∨
      (argc = 2 ∧ CliSelectorByte byte ∧ ∃ af, t = ⟨cliSelectedData s byte af, 0x400337⟩))
      ⟨s, 0x4002f0⟩ :=
  stockCliSelectionEventually e code s argc argv1 byte argcRead argvRead byteRead _
    (fun two => .done _ (.inl ⟨two, rfl⟩))
    (fun two digit => .done _ (.inr (.inl ⟨two, digit, rfl⟩)))
    (fun two digit af => .done _ (.inr (.inr ⟨two, digit, af, rfl⟩)))

theorem cliSelectedFrame (s : MachineData) (byte : UInt8) (digit : CliSelectorByte byte)
    (af : Bool) :
    (cliSelectedData s byte af).regs.rbx.toNat = byte.toNat - 48 ∧
    (cliSelectedData s byte af).regs.rbx.toNat ≤ 10 ∧
    (cliSelectedData s byte af).regs.rsp = s.regs.rsp &&& 0xfffffffffffffff0 ∧
    (cliSelectedData s byte af).regs.rax = 9 ∧
    (cliSelectedData s byte af).regs.rdi = 0x20000000 ∧
    (cliSelectedData s byte af).regs.rsi = 0x58000000 ∧
    (cliSelectedData s byte af).regs.rdx = 3 ∧
    (cliSelectedData s byte af).regs.r10 = 0x100022 ∧
    (cliSelectedData s byte af).regs.r8 = 0xffffffffffffffff ∧
    (cliSelectedData s byte af).regs.r9 = 0 ∧
    (cliSelectedData s byte af).zmms = s.zmms ∧
    (cliSelectedData s byte af).df = s.df ∧
    (cliSelectedData s byte af).dmem = s.dmem := by
  have bound : byte.toNat - 48 < 2 ^ 64 := by
    have := byte.toNat_lt
    omega
  have rbx : (UInt64.ofNat (byte.toNat - 48)).toNat = byte.toNat - 48 := by
    simp only [UInt64.toNat_ofNat']
    exact Nat.mod_eq_of_lt bound
  refine ⟨rbx, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  change (UInt64.ofNat (byte.toNat - 48)).toNat ≤ 10
  have := digit.2
  omega

def cliArenaCheckFailure (d : MachineData) : MachineState :=
  ⟨{ d with status := cliCompareFlags d.regs.rax.toBitVec 0x20000000#64 }, 0x40050f⟩

def cliArenaCheckedData (d : MachineData) (af : Bool) : MachineData :=
  { d with
    regs := { d.regs with
      rax := 9, rdx := 0, rsi := 0x11000, rdi := 0x10000000, r8 := 0xffffffffffffffff, r9 := 0,
      r10 := 0x100022 }
    status := cliLogicFlags 0#32 af }

def cliGuardCheckFailure (d : MachineData) : MachineState :=
  ⟨{ d with status := cliCompareFlags d.regs.rax.toBitVec 0x10000000#64 }, 0x40050f⟩

def cliGuardCheckedData (d : MachineData) : MachineData :=
  { d with
    regs := { d.regs with rax := 10, rdx := 3, rsi := 0x10000, rdi := 0x10001000 }
    status := cliCompareFlags 0x10000000#64 0x10000000#64 }

def cliStackCheckFailure (d : MachineData) (af : Bool) : MachineState :=
  ⟨{ d with status := cliLogicFlags d.regs.rax.toBitVec af }, 0x40050f⟩

def cliStackCheckedData (d : MachineData) (af : Bool) : MachineData :=
  { d with status := cliLogicFlags 0#64 af }

private theorem cliLogicZf {w : Nat} (v : BitVec w) (af : Bool) :
    (cliLogicFlags v af).zf = (v == 0#w) := by
  simp only [cliLogicFlags, StatusFlags.from_result]
  rfl

private theorem raxGet (r : Reg64s) : r.get (.low .rax .W64) = r.rax.toBitVec := by
  simp [Reg64s.get, Reg64s.get64, Reg.base, Reg.offset, BitVec.take, BitVec.drop]

private theorem raxCompareStep (e : Executable) (pc : Int64) (size : Nat) (bound : Int64)
    (code : e.directivesAtAddress pc =
      [⟨.instr (.regular .W64 .W64
        (.cmp (.reg (.low .rax .W64)) (.imm (.int64 bound)))), size⟩])
    (d : MachineData) (post : MachineState → Prop) :
    step1 e ⟨d, pc⟩ post ↔
      post ⟨{ d with status := cliCompareFlags d.regs.rax.toBitVec bound.toBitVec },
        pc + Int64.ofNat size⟩ := by
  unfold step1 Executable.step
  rw [code]
  simp only [Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, ConstExpr.interp, raxGet]
  rfl

private theorem stackTestStep (e : Executable) (code : StockSetupChecksAt e) (d : MachineData)
    (post : MachineState → Prop) :
    step1 e ⟨d, 0x40038a⟩ post ↔
      ∀ af, post ⟨{ d with status := cliLogicFlags d.regs.rax.toBitVec af }, 0x40038d⟩ := by
  unfold step1 Executable.step
  rw [code.stackCheck]
  simp only [cliStackCheck, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, raxGet, BitVec.and_self]
  exact Iff.rfl

private theorem checkMovesStep (e : Executable) (code : StockSetupChecksAt e)
    (s : MachineData) (post : MachineState → Prop) :
    (step1 e ⟨s, 0x400345⟩ post ↔
      post ⟨{ s with regs := { s.regs with rax := 9 } }, 0x40034a⟩) ∧
    (step1 e ⟨s, 0x40034a⟩ post ↔
      post ⟨{ s with regs := { s.regs with rdi := 0x10000000 } }, 0x40034f⟩) ∧
    (step1 e ⟨s, 0x40034f⟩ post ↔
      post ⟨{ s with regs := { s.regs with rsi := 0x11000 } }, 0x400354⟩) ∧
    (step1 e ⟨s, 0x400356⟩ post ↔
      post ⟨{ s with regs := { s.regs with r10 := 0x100022 } }, 0x40035c⟩) ∧
    (step1 e ⟨s, 0x40035c⟩ post ↔
      post ⟨{ s with regs := { s.regs with r8 := 0xffffffffffffffff } }, 0x400363⟩) ∧
    (step1 e ⟨s, 0x400374⟩ post ↔
      post ⟨{ s with regs := { s.regs with rax := 10 } }, 0x400379⟩) ∧
    (step1 e ⟨s, 0x400379⟩ post ↔
      post ⟨{ s with regs := { s.regs with rdi := 0x10001000 } }, 0x40037e⟩) ∧
    (step1 e ⟨s, 0x40037e⟩ post ↔
      post ⟨{ s with regs := { s.regs with rsi := 0x10000 } }, 0x400383⟩) ∧
    (step1 e ⟨s, 0x400383⟩ post ↔
      post ⟨{ s with regs := { s.regs with rdx := 3 } }, 0x400388⟩) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> unfold step1 Executable.step
  · rw [code.guardNumber]; rfl
  · rw [code.guardAddress]; rfl
  · rw [code.guardLength]; rfl
  · rw [code.guardFlags]; rfl
  · rw [code.guardFd]; rfl
  · rw [code.stackNumber]; rfl
  · rw [code.stackAddress]; rfl
  · rw [code.stackLength]; rfl
  · rw [code.stackProt]; rfl

private theorem guardProtStep (e : Executable) (code : StockSetupChecksAt e) (s : MachineData)
    (post : MachineState → Prop) :
    step1 e ⟨s, 0x400354⟩ post ↔ ∀ af, post ⟨{ s with
      regs := { s.regs with rdx := 0 }
      status := cliLogicFlags 0#32 af }, 0x400356⟩ := by
  unfold step1 Executable.step
  rw [code.guardProt]
  simp only [cliGuardProt, Directives.interp, Directive.interp, Instr.interp, Operation.interp,
    Operand.interp, RegOrMem.interp, MachineData.set, MachineData.setReg, BitVec.xor_self]
  exact Iff.rfl

theorem stockArenaCheckEventually (e : Executable) (code : StockSetupChecksAt e) (d : MachineData)
    (post : MachineState → Prop)
    (rejected : d.regs.rax ≠ 0x20000000 → Eventually (step1 e) post (cliArenaCheckFailure d))
    (accepted : d.regs.rax = 0x20000000 → ∀ af,
      Eventually (step1 e) post ⟨cliArenaCheckedData d af, 0x400366⟩) :
    Eventually (step1 e) post ⟨d, 0x400339⟩ := by
  refine advance (raxCompareStep e 0x400339 6 0x20000000 code.arenaCheck d) ?_
  by_cases ok : d.regs.rax = 0x20000000
  case neg =>
    have ne : d.regs.rax.toBitVec ≠ 0x20000000#64 :=
      fun h => ok (UInt64.toBitVec_inj.mp h)
    refine advance (jccTaken e code.failLabel .nz _ 6 code.arenaJne _
      (by simp [CondCode.interp, cliCompareZf, ne])) ?_
    exact rejected ok
  refine advance (jccFallThrough e code.failLabel .nz _ 6 code.arenaJne _
    (by simp [CondCode.interp, cliCompareZf, ok]) 0x400345 (by decide)) ?_
  refine advance (fun q => (checkMovesStep e code _ q).1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.1) ?_
  refine advanceFlag (guardProtStep e code _) fun _ => ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.2.1) ?_
  refine advanceFlag (offsetXorStep e 0x400363 code.guardOffset _) fun af => ?_
  exact accepted ok af

theorem stockGuardCheckEventually (e : Executable) (code : StockSetupChecksAt e) (d : MachineData)
    (post : MachineState → Prop)
    (rejected : d.regs.rax ≠ 0x10000000 → Eventually (step1 e) post (cliGuardCheckFailure d))
    (accepted : d.regs.rax = 0x10000000 →
      Eventually (step1 e) post ⟨cliGuardCheckedData d, 0x400388⟩) :
    Eventually (step1 e) post ⟨d, 0x400368⟩ := by
  refine advance (raxCompareStep e 0x400368 6 0x10000000 code.guardCheck d) ?_
  by_cases ok : d.regs.rax = 0x10000000
  case neg =>
    have ne : d.regs.rax.toBitVec ≠ 0x10000000#64 :=
      fun h => ok (UInt64.toBitVec_inj.mp h)
    refine advance (jccTaken e code.failLabel .nz _ 6 code.guardJne _
      (by simp [CondCode.interp, cliCompareZf, ne])) ?_
    exact rejected ok
  refine advance (jccFallThrough e code.failLabel .nz _ 6 code.guardJne _
    (by simp [CondCode.interp, cliCompareZf, ok]) 0x400374 (by decide)) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.2.2.1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.2.2.2.1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.2.2.2.2.1) ?_
  refine advance (fun q => (checkMovesStep e code _ q).2.2.2.2.2.2.2.2) ?_
  have equal : d.regs.rax.toBitVec = 0x10000000#64 := by
    rw [ok]
    rfl
  rw [equal]
  exact accepted ok

theorem stockStackCheckEventually (e : Executable) (code : StockSetupChecksAt e) (d : MachineData)
    (post : MachineState → Prop)
    (rejected : d.regs.rax ≠ 0 → ∀ af, Eventually (step1 e) post (cliStackCheckFailure d af))
    (accepted : d.regs.rax = 0 → ∀ af,
      Eventually (step1 e) post ⟨cliStackCheckedData d af, 0x400393⟩) :
    Eventually (step1 e) post ⟨d, 0x40038a⟩ := by
  refine advanceFlag (stackTestStep e code d) fun af => ?_
  by_cases ok : d.regs.rax = 0
  case neg =>
    have ne : d.regs.rax.toBitVec ≠ 0#64 := fun h => ok (UInt64.toBitVec_inj.mp h)
    refine advance (jccTaken e code.failLabel .nz _ 6 code.stackJne _
      (by simp [CondCode.interp, cliLogicZf, ne])) ?_
    exact rejected ok af
  have zero : d.regs.rax.toBitVec = 0#64 := by rw [ok]; rfl
  refine advance (jccFallThrough e code.failLabel .nz _ 6 code.stackJne _
    (by simp [CondCode.interp, cliLogicZf, zero]) 0x400393 (by decide)) ?_
  rw [zero]
  exact accepted ok af

theorem stockSetupChecksOutcome (e : Executable) (code : StockSetupChecksAt e) (d : MachineData) :
    Eventually (step1 e) (fun t =>
      (d.regs.rax ≠ 0x20000000 ∧ t = cliArenaCheckFailure d) ∨
      (d.regs.rax = 0x20000000 ∧ ∃ af, t = ⟨cliArenaCheckedData d af, 0x400366⟩))
      ⟨d, 0x400339⟩ ∧
    Eventually (step1 e) (fun t =>
      (d.regs.rax ≠ 0x10000000 ∧ t = cliGuardCheckFailure d) ∨
      (d.regs.rax = 0x10000000 ∧ t = ⟨cliGuardCheckedData d, 0x400388⟩)) ⟨d, 0x400368⟩ ∧
    Eventually (step1 e) (fun t =>
      (d.regs.rax ≠ 0 ∧ ∃ af, t = cliStackCheckFailure d af) ∨
      (d.regs.rax = 0 ∧ ∃ af, t = ⟨cliStackCheckedData d af, 0x400393⟩)) ⟨d, 0x40038a⟩ :=
  ⟨stockArenaCheckEventually e code d _ (fun ne => .done _ (.inl ⟨ne, rfl⟩))
      (fun ok af => .done _ (.inr ⟨ok, af, rfl⟩)),
    stockGuardCheckEventually e code d _ (fun ne => .done _ (.inl ⟨ne, rfl⟩))
      (fun ok => .done _ (.inr ⟨ok, rfl⟩)),
    stockStackCheckEventually e code d _ (fun ne af => .done _ (.inl ⟨ne, af, rfl⟩))
      (fun ok af => .done _ (.inr ⟨ok, af, rfl⟩))⟩

structure ProvisionalSyscallFrame (pre post : MachineData) : Prop where
  regs : ∃ rax rcx r11, post.regs = { pre.regs with rax, rcx, r11 }
  zmms : post.zmms = pre.zmms
  df : post.df = pre.df

def ProvisionalZeroFilled (base : UInt64) (length : Nat) (pre post : Mem 64) : Prop :=
  ∀ a : BitVec 64, post.get? a = if (a - base.toBitVec).toNat < length then some 0 else pre.get? a

def ProvisionalUnmapped (base : UInt64) (length : Nat) (pre post : Mem 64) : Prop :=
  ∀ a : BitVec 64, post.get? a = if (a - base.toBitVec).toNat < length then none else pre.get? a

def ProvisionalOpened (base : UInt64) (length : Nat) (pre post : Mem 64) : Prop :=
  ∀ a : BitVec 64, if (a - base.toBitVec).toNat < length then
      (post.get? a).isSome ∧ ∀ v, pre.get? a = some v → post.get? a = some v
    else post.get? a = pre.get? a

def ProvisionalSetupArgs (regs : Reg64s) : Prop :=
  (regs.rax = 9 ∧ (regs.rdx = 0 ∨ regs.rdx = 3) ∧ regs.r10 = 0x100022 ∧
    regs.rdi.toNat % 0x1000 = 0 ∧ regs.rsi.toNat % 0x1000 = 0) ∨
  (regs.rax = 10 ∧ regs.rdx = 3 ∧ regs.rdi.toNat % 0x1000 = 0 ∧ regs.rsi.toNat % 0x1000 = 0)

structure ProvisionalSetupCall (pre post : MachineData) : Prop where
  frame : ProvisionalSyscallFrame pre post
  mmapNone : pre.regs.rax = 9 → pre.regs.rdx = 0 → post.regs.rax = pre.regs.rdi →
    ProvisionalUnmapped pre.regs.rdi pre.regs.rsi.toNat pre.dmem post.dmem
  mmapReadWrite : pre.regs.rax = 9 → pre.regs.rdx = 3 → post.regs.rax = pre.regs.rdi →
    ProvisionalZeroFilled pre.regs.rdi pre.regs.rsi.toNat pre.dmem post.dmem
  mprotect : pre.regs.rax = 10 → post.regs.rax = 0 →
    ProvisionalOpened pre.regs.rdi pre.regs.rsi.toNat pre.dmem post.dmem

def provisionalSetupStep (e : Executable) (s : MachineState) (post : MachineState → Prop) :
    Prop :=
  step1 e s post ∨
    (e.directivesAtAddress s.pc = [cliSyscall] ∧ ProvisionalSetupArgs s.data.regs ∧
      ∀ d, ProvisionalSetupCall s.data d → post ⟨d, s.pc + 2⟩)

theorem provisionalSetupCallSatisfiable (pre : MachineData) :
    (pre.regs.rax = 9 → ∀ result, result ≠ pre.regs.rdi →
      ∃ post, ProvisionalSetupCall pre post ∧ post.regs.rax = result) ∧
    (pre.regs.rax = 9 → pre.regs.rdx = 0 →
      ∃ post, ProvisionalSetupCall pre post ∧ post.regs.rax = pre.regs.rdi) ∧
    (pre.regs.rax = 9 → pre.regs.rdx = 3 →
      ∃ post, ProvisionalSetupCall pre post ∧ post.regs.rax = pre.regs.rdi) ∧
    (pre.regs.rax = 10 →
      ∀ result, ∃ post, ProvisionalSetupCall pre post ∧ post.regs.rax = result) := by
  let zeros := List.replicate pre.regs.rsi.toNat (0 : UInt8)
  have fits : zeros.length ≤ 2 ^ 64 := by
    simp only [zeros, List.length_replicate]
    exact Nat.le_of_lt pre.regs.rsi.toNat_lt
  have zerosAt : ∀ a : BitVec 64, (zeros.At pre.regs.rdi.toBitVec)[a]? =
      if (a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat then some 0 else none := by
    intro a
    rw [get?_At _ _ _ fits, List.getElem?_replicate]
  refine ⟨fun nine result ne => ?_, fun nine protNone => ?_, fun nine rw => ?_,
    fun ten result => ?_⟩
  · refine ⟨{ pre with regs := { pre.regs with rax := result } },
      ⟨⟨⟨result, _, _, rfl⟩, rfl, rfl⟩, fun _ _ eq => absurd eq ne,
        fun _ _ eq => absurd eq ne,
        fun ten => absurd (nine.symm.trans ten) (by decide)⟩, rfl⟩
  · refine ⟨{ pre with
        regs := { pre.regs with rax := pre.regs.rdi }
        dmem := pre.dmem.filter fun a _ =>
          !decide ((a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat) },
      ⟨⟨⟨_, _, _, rfl⟩, rfl, rfl⟩, fun _ _ _ a => ?_,
        fun _ three => absurd (protNone.symm.trans three) (by decide),
        fun ten => absurd (nine.symm.trans ten) (by decide)⟩, rfl⟩
    change (pre.dmem.filter _)[a]? = _
    rw [Std.ExtHashMap.getElem?_filter', Std.ExtHashMap.get?_eq_getElem?]
    by_cases inside : (a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat
    · cases pre.dmem[a]? <;>
        simp only [Option.filter, inside, decide_true, Bool.not_true, ite_true, Bool.false_eq_true,
          ite_false]
    · cases pre.dmem[a]? <;>
        simp only [Option.filter, inside, decide_false, Bool.not_false, ite_true, ite_false]
  · refine ⟨{ pre with
        regs := { pre.regs with rax := pre.regs.rdi }
        dmem := pre.dmem.storeBytes pre.regs.rdi.toBitVec zeros },
      ⟨⟨⟨_, _, _, rfl⟩, rfl, rfl⟩, fun _ zero => absurd (zero.symm.trans rw) (by decide),
        fun _ _ _ a => ?_, fun ten => absurd (nine.symm.trans ten) (by decide)⟩, rfl⟩
    change (pre.dmem ∪ zeros.At pre.regs.rdi.toBitVec)[a]? = _
    rw [Std.ExtHashMap.getElem?_union, zerosAt, Std.ExtHashMap.get?_eq_getElem?]
    by_cases inside : (a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat
    · simp only [inside, ite_true, Option.some_or]
    · simp only [inside, ite_false, Option.none_or]
  · refine ⟨{ pre with
        regs := { pre.regs with rax := result }
        dmem := zeros.At pre.regs.rdi.toBitVec ∪ pre.dmem },
      ⟨⟨⟨result, _, _, rfl⟩, rfl, rfl⟩,
        fun nine => absurd (ten.symm.trans nine) (by decide),
        fun nine => absurd (ten.symm.trans nine) (by decide), fun _ _ a => ?_⟩, rfl⟩
    change if (a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat then
        ((zeros.At pre.regs.rdi.toBitVec ∪ pre.dmem).get? a).isSome ∧
          ∀ v, pre.dmem.get? a = some v →
            (zeros.At pre.regs.rdi.toBitVec ∪ pre.dmem).get? a = some v
      else (zeros.At pre.regs.rdi.toBitVec ∪ pre.dmem).get? a = pre.dmem.get? a
    simp only [Std.ExtHashMap.get?_eq_getElem?, Std.ExtHashMap.getElem?_union, zerosAt]
    by_cases inside : (a - pre.regs.rdi.toBitVec).toNat < pre.regs.rsi.toNat
    · simp only [inside, ite_true]
      refine ⟨?_, fun v old => by rw [old, Option.some_or]⟩
      cases pre.dmem[a]? <;> simp
    · simp only [inside, ite_false, Option.or_none]

theorem provisionalSetupStepOfStep1 {e : Executable} {post : MachineState → Prop}
    {s : MachineState} (run : Eventually (step1 e) post s) :
    Eventually (provisionalSetupStep e) post s := by
  induction run with
  | done t holds => exact .done t holds
  | step t mid first _ next => exact .step t mid (.inl first) next

private theorem hostCallAdvance {e : Executable} {post : MachineState → Prop} (pc next : Int64)
    (fits : pc + 2 = next) (code : e.directivesAtAddress pc = [cliSyscall]) (d : MachineData)
    (args : ProvisionalSetupArgs d.regs)
    (cont : ∀ d', ProvisionalSetupCall d d' →
      Eventually (provisionalSetupStep e) post ⟨d', next⟩) :
    Eventually (provisionalSetupStep e) post ⟨d, pc⟩ :=
  .step _ (fun t => ∃ d', ProvisionalSetupCall d d' ∧ t = ⟨d', next⟩)
    (.inr ⟨code, args, fun d' call => ⟨d', call, by rw [← fits]⟩⟩)
    (fun _ ⟨d', call, eq⟩ => eq ▸ cont d' call)

structure StockSetupDone (entry : MachineData) (byte : UInt8) (d : MachineData) : Prop where
  regs : d.regs = { entry.regs with
    rax := 0, rbx := UInt64.ofNat (byte.toNat - 48), rcx := d.regs.rcx, rdx := 3, rsi := 0x10000,
    rdi := 0x10001000, rsp := entry.regs.rsp &&& 0xfffffffffffffff0, r8 := 0xffffffffffffffff,
    r9 := 0, r10 := 0x100022, r11 := d.regs.r11 }
  status : ∃ af, d.status = cliLogicFlags 0#64 af
  zmms : d.zmms = entry.zmms
  df : d.df = entry.df
  memory : ∃ arena guard, ProvisionalZeroFilled 0x20000000 0x58000000 entry.dmem arena ∧
    ProvisionalUnmapped 0x10000000 0x11000 arena guard ∧
    ProvisionalOpened 0x10001000 0x10000 guard d.dmem

theorem stockCliSetupEventually (e : Executable) (selection : StockCliSelectionAt e)
    (checks : StockSetupChecksAt e) (s : MachineData) (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int))
    (post : MachineState → Prop)
    (failed : ∀ d, Eventually (provisionalSetupStep e) post ⟨d, 0x40050f⟩)
    (ready : argc = 2 → CliSelectorByte byte → ∀ d, StockSetupDone s byte d →
      Eventually (provisionalSetupStep e) post ⟨d, 0x400393⟩) :
    Eventually (provisionalSetupStep e) post ⟨s, 0x4002f0⟩ := by
  refine eventually_trans _ _ _ _ (provisionalSetupStepOfStep1
    (stockCliSelectionOutcome e selection s argc argv1 byte argcRead argvRead byteRead)) ?_
  rintro _ (⟨_, rfl⟩ | ⟨_, _, rfl⟩ | ⟨two, digit, af, rfl⟩)
  · exact failed _
  · exact failed _
  refine hostCallAdvance 0x400337 0x400339 (by decide) checks.arenaCall _
    (.inl ⟨rfl, .inr rfl, rfl, by change (0x20000000 : UInt64).toNat % 0x1000 = 0; decide,
      by change (0x58000000 : UInt64).toNat % 0x1000 = 0; decide⟩)
    fun d1 call1 => ?_
  refine eventually_trans _ _ _ _ (provisionalSetupStepOfStep1
    (stockSetupChecksOutcome e checks d1).1) ?_
  rintro _ (⟨_, rfl⟩ | ⟨ok1, af1, rfl⟩)
  · exact failed _
  refine hostCallAdvance 0x400366 0x400368 (by decide) checks.guardCall _
    (.inl ⟨rfl, .inl rfl, rfl, by change (0x10000000 : UInt64).toNat % 0x1000 = 0; decide,
      by change (0x11000 : UInt64).toNat % 0x1000 = 0; decide⟩)
    fun d2 call2 => ?_
  refine eventually_trans _ _ _ _ (provisionalSetupStepOfStep1
    (stockSetupChecksOutcome e checks d2).2.1) ?_
  rintro _ (⟨_, rfl⟩ | ⟨ok2, rfl⟩)
  · exact failed _
  refine hostCallAdvance 0x400388 0x40038a (by decide) checks.stackCall _
    (.inr ⟨rfl, rfl, by change (0x10001000 : UInt64).toNat % 0x1000 = 0; decide,
      by change (0x10000 : UInt64).toNat % 0x1000 = 0; decide⟩)
    fun d3 call3 => ?_
  refine eventually_trans _ _ _ _ (provisionalSetupStepOfStep1
    (stockSetupChecksOutcome e checks d3).2.2) ?_
  rintro _ (⟨_, _, rfl⟩ | ⟨ok3, af3, rfl⟩)
  · exact failed _
  apply ready two digit
  obtain ⟨⟨rax1, rcx1, r111, regs1⟩, zmms1, df1⟩ := call1.frame
  obtain ⟨⟨rax2, rcx2, r112, regs2⟩, zmms2, df2⟩ := call2.frame
  obtain ⟨⟨rax3, rcx3, r113, regs3⟩, zmms3, df3⟩ := call3.frame
  have arena := call1.mmapReadWrite rfl rfl (by rw [ok1]; rfl)
  have guard := call2.mmapNone rfl rfl (by rw [ok2]; rfl)
  have stack := call3.mprotect rfl ok3
  refine ⟨?_, ⟨af3, rfl⟩, ?_, ?_, ⟨d1.dmem, d2.dmem, arena, guard, stack⟩⟩
  · dsimp only [cliStackCheckedData]
    rw [regs3] at ok3 ⊢
    change rax3 = 0 at ok3
    rw [ok3]
    change { (cliGuardCheckedData d2).regs with rax := 0, rcx := rcx3, r11 := r113 } = _
    unfold cliGuardCheckedData
    rw [regs2]
    unfold cliArenaCheckedData
    rw [regs1]
    rfl
  · exact zmms3.trans (zmms2.trans zmms1)
  · exact df3.trans (df2.trans df1)

theorem stockSetupDoneSatisfiable (entry : MachineData) (byte : UInt8) :
    ∃ d, StockSetupDone entry byte d := by
  let arenaCall : MachineData := { entry with
    regs := { entry.regs with rax := 9, rdx := 3, rdi := 0x20000000, rsi := 0x58000000 } }
  obtain ⟨arena, arenaOk, arenaRax⟩ := (provisionalSetupCallSatisfiable arenaCall).2.2.1 rfl rfl
  let guardCall : MachineData := { entry with
    regs := { entry.regs with rax := 9, rdx := 0, rdi := 0x10000000, rsi := 0x11000 }
    dmem := arena.dmem }
  obtain ⟨guard, guardOk, guardRax⟩ := (provisionalSetupCallSatisfiable guardCall).2.1 rfl rfl
  let stackCall : MachineData := { entry with
    regs := { entry.regs with rax := 10, rdi := 0x10001000, rsi := 0x10000 }
    dmem := guard.dmem }
  obtain ⟨stack, stackOk, stackRax⟩ := (provisionalSetupCallSatisfiable stackCall).2.2.2 rfl 0
  refine ⟨{ entry with
      regs := { entry.regs with
        rax := 0, rbx := UInt64.ofNat (byte.toNat - 48), rdx := 3, rsi := 0x10000,
        rdi := 0x10001000, rsp := entry.regs.rsp &&& 0xfffffffffffffff0,
        r8 := 0xffffffffffffffff, r9 := 0, r10 := 0x100022 }
      status := cliLogicFlags 0#64 false
      dmem := stack.dmem }, rfl, ⟨false, rfl⟩, rfl, rfl, arena.dmem, guard.dmem,
    arenaOk.mmapReadWrite rfl rfl arenaRax, guardOk.mmapNone rfl rfl guardRax,
    stackOk.mprotect rfl stackRax⟩

private theorem loadBytesAgree (m m' : Mem 64) (addr : BitVec 64) (n : Nat)
    (agree : ∀ i, i < n →
      m'.get? (addr + BitVec.ofNat 64 i) = m.get? (addr + BitVec.ofNat 64 i)) :
    m'.loadBytes addr n = m.loadBytes addr n := by
  unfold Mem.loadBytes
  congr 1
  apply List.map_congr_left
  intro i member
  exact agree i (List.mem_range.mp member)

private theorem loadBytesPresent (m : Mem 64) (addr : BitVec 64) (n : Nat)
    (present : ∀ i, i < n → (m.get? (addr + BitVec.ofNat 64 i)).isSome) :
    ∃ bytes, m.loadBytes addr n = some bytes := by
  unfold Mem.loadBytes
  have all : ∀ x ∈ (List.range n).map (fun i => m.get? (addr + BitVec.ofNat 64 i)),
      x.isSome := by
    intro x member
    obtain ⟨i, inRange, rfl⟩ := List.mem_map.mp member
    exact present i (List.mem_range.mp inRange)
  generalize (List.range n).map (fun i => m.get? (addr + BitVec.ofNat 64 i)) = lookups at all ⊢
  induction lookups with
  | nil => exact ⟨[], rfl⟩
  | cons x rest ih =>
    obtain ⟨v, found⟩ := Option.isSome_iff_exists.mp (all x List.mem_cons_self)
    obtain ⟨bytes, loaded⟩ := ih (fun y member => all y (List.mem_cons_of_mem _ member))
    exact ⟨v :: bytes, by simp [List.mapM_cons, found, loaded]⟩

private theorem outsideRange (a : BitVec 64) (base : UInt64) (length : Nat)
    (fits : base.toNat + length ≤ 2 ^ 64)
    (out : a.toNat < base.toNat ∨ base.toNat + length ≤ a.toNat) :
    ¬ (a - base.toBitVec).toNat < length := by
  rw [BitVec.toNat_sub]
  change ¬ (2 ^ 64 - base.toNat + a.toNat) % 2 ^ 64 < length
  have := a.isLt
  have := base.toNat_lt
  rcases out with low | high
  · rw [Nat.mod_eq_of_lt (by omega)]
    omega
  · rw [show 2 ^ 64 - base.toNat + a.toNat = (a.toNat - base.toNat) + 2 ^ 64 by omega,
      Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
    omega

private theorem insideRange (a : BitVec 64) (base : UInt64) (length : Nat)
    (low : base.toNat ≤ a.toNat) (high : a.toNat < base.toNat + length) :
    (a - base.toBitVec).toNat < length := by
  rw [BitVec.toNat_sub]
  change (2 ^ 64 - base.toNat + a.toNat) % 2 ^ 64 < length
  have := a.isLt
  have := base.toNat_lt
  rw [show 2 ^ 64 - base.toNat + a.toNat = (a.toNat - base.toNat) + 2 ^ 64 by omega,
    Nat.add_mod_right, Nat.mod_eq_of_lt (by omega)]
  omega

theorem stockSetupDoneBelowGuard {entry d : MachineData} {byte : UInt8}
    (done : StockSetupDone entry byte d) (a : BitVec 64) (below : a.toNat < 0x10000000) :
    d.dmem.get? a = entry.dmem.get? a := by
  obtain ⟨arena, guard, arenaFilled, guardUnmapped, stackOpened⟩ := done.memory
  have stackOut := outsideRange a 0x10001000 0x10000 (by decide)
    (.inl (by change a.toNat < 0x10001000; omega))
  have guardOut := outsideRange a 0x10000000 0x11000 (by decide)
    (.inl (by change a.toNat < 0x10000000; omega))
  have arenaOut := outsideRange a 0x20000000 0x58000000 (by decide)
    (.inl (by change a.toNat < 0x20000000; omega))
  have opened := stackOpened a
  simp only [stackOut, ite_false] at opened
  rw [opened]
  simp only [guardUnmapped a, arenaFilled a, guardOut, arenaOut, ite_false]

theorem stockSetupDoneStack {entry d : MachineData} {byte : UInt8}
    (done : StockSetupDone entry byte d) :
    d.regs.rdi.toNat = 0x10001000 ∧ d.regs.rdi.toNat + d.regs.rsi.toNat = 0x10011000 ∧
    0x10011000 % 16 = 0 ∧ 0x10001000 ≤ 0x10011000 - 8 - 0x4000 ∧
    (∀ a : BitVec 64, 0x10001000 ≤ a.toNat → a.toNat < 0x10011000 →
      (d.dmem.get? a).isSome) ∧
    (∀ a : BitVec 64, 0x10000000 ≤ a.toNat → a.toNat < 0x10001000 →
      d.dmem.get? a = none) := by
  have rdi : d.regs.rdi = 0x10001000 := by rw [done.regs]
  have rsi : d.regs.rsi = 0x10000 := by rw [done.regs]
  obtain ⟨arena, guard, _, guardUnmapped, stackOpened⟩ := done.memory
  refine ⟨by rw [rdi]; rfl, by rw [rdi, rsi]; rfl, by decide, by decide, fun a low high => ?_,
    fun a low high => ?_⟩
  · have opened := stackOpened a
    simp only [insideRange a 0x10001000 0x10000 low high, ite_true] at opened
    exact opened.1
  · have opened := stackOpened a
    simp only [outsideRange a 0x10001000 0x10000 (by decide) (.inl high), ite_false]
      at opened
    have inside := insideRange a 0x10000000 0x11000 low (by
      change a.toNat < 0x10000000 + 0x11000
      omega)
    simp only [opened, guardUnmapped a, inside, ite_true]

theorem stockAlignedEntryStack (rsp : UInt64) :
    (rsp &&& 0xfffffffffffffff0).toNat % 16 = 0 ∧
    (rsp &&& 0xfffffffffffffff0).toNat ≤ rsp.toNat ∧
    rsp.toNat < (rsp &&& 0xfffffffffffffff0).toNat + 16 := by
  have mask : (0xfffffffffffffff0 : UInt64).toNat = 2 ^ 64 - (15 + 1) := rfl
  have low : rsp.toNat &&& (2 ^ 64 - (15 + 1)) = rsp.toNat - rsp.toNat % 16 := by
    have bound := rsp.toNat_lt
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_and, Nat.testBit_two_pow_sub_succ (by decide),
      show rsp.toNat - rsp.toNat % 16 = (rsp.toNat >>> 4) <<< 4 by
        rw [Nat.shiftLeft_eq, Nat.shiftRight_eq_div_pow]; omega,
      Nat.testBit_shiftLeft, Nat.testBit_shiftRight,
      show (15 : Nat) = 2 ^ 4 - 1 from rfl, Nat.testBit_two_pow_sub_one]
    by_cases small : i < 4
    · simp only [small, decide_true, Bool.not_true, Bool.and_false, Bool.false_eq,
        Bool.and_eq_false_iff, decide_eq_false_iff_not]
      omega
    rw [show 4 + (i - 4) = i by omega]
    by_cases word : i < 64
    · have four : 4 ≤ i := by omega
      simp [word, four]
    · have high : rsp.toNat.testBit i = false :=
        Nat.testBit_lt_two_pow
          (Nat.lt_of_lt_of_le bound (Nat.pow_le_pow_right (by decide) (by omega)))
      simp [high]
  have := Nat.mod_lt rsp.toNat (show 16 > 0 by decide)
  have := Nat.mod_le rsp.toNat 16
  rw [UInt64.toNat_and, mask, low]
  refine ⟨?_, by omega, by omega⟩
  rw [Nat.sub_mod_eq_zero_of_mod_eq]
  simp

theorem stockFixtureEntryAligned (s : MachineData) (index : Fin stockCaseArguments.length) :
    (stockFixtureEntry s index).data.regs.rsp.toNat % 16 = 8 ∧
    (stockFixtureEntry s index).data.regs.rsp.toNat + 8 = 0x10011000 := by
  rw [(stockFixtureEntryAbi s index).2.2.2.2.1]
  decide

structure StockEntryImage (file : List UInt8) (m : Mem 64) : Prop where
  caseFile : ∀ index, stockCaseFileArguments file index = stockCaseArgumentBytes index
  caseMapped : ∀ index, StockCaseArgumentsMapped file m index
  tableFile : (file.drop 0x49f8).take 784 = stockTableBytes
  tableMapped : ∀ i : Nat, i < 784 →
    m.get? (BitVec.ofNat 64 (0x4049f8 + i)) = file[0x49f8 + i]?
  selectedSlot : ∃ old, m.loadInt 0x405028#64 8 = some old

private theorem stockEntryImageOfLow {file : List UInt8} {m m' : Mem 64}
    (low : ∀ a : BitVec 64, a.toNat < 0x10000000 → m'.get? a = m.get? a)
    (image : StockEntryImage file m) : StockEntryImage file m' := by
  have agreeAt : ∀ (addr : BitVec 64) (n : Nat), addr.toNat + n ≤ 0x10000000 →
      m'.loadBytes addr n = m.loadBytes addr n := by
    intro addr n fits
    apply loadBytesAgree
    intro i inRange
    apply low
    rw [BitVec.toNat_add, BitVec.toNat_ofNat]
    omega
  refine ⟨image.caseFile, fun index => ?_, image.tableFile, fun i inTable => ?_, ?_⟩
  · obtain ⟨first, second⟩ := image.caseMapped index
    have bound : index.val < 11 := index.isLt
    have record : (stockCaseRecordAddress index).toNat = 0x403000 + 32 * index.val := by
      unfold stockCaseRecordAddress
      rw [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (by omega)]
    refine ⟨?_, ?_⟩
    · rw [agreeAt _ 8 (by omega)]
      exact first
    · rw [agreeAt _ 8 (by rw [(stockCaseArgumentSpan _).2.2.2]; omega)]
      exact second
  · rw [low _ (by rw [BitVec.toNat_ofNat]; omega)]
    exact image.tableMapped i inTable
  · obtain ⟨old, slot⟩ := image.selectedSlot
    refine ⟨old, ?_⟩
    unfold Mem.loadInt at slot ⊢
    rw [agreeAt _ 8 (by decide)]
    exact slot

private theorem stockHostMemLow (a : BitVec 64) (low : a.toNat < 0x10000000) :
    stockHostMem.get? a = (stockHostFile.At 0x400000#64).get? a := by
  have far : ¬ (a - 0x10010ff8#64).toNat < 8 := by
    rw [BitVec.toNat_sub]
    have := a.isLt
    simp
    omega
  change (stockHostFile.At 0x400000#64 ∪ (Int.toBytes 8 0).At 0x10010ff8#64)[a]? = _
  rw [Std.ExtHashMap.getElem?_union, get?_At _ _ _ (by simp [Int.toBytes_length]),
    List.getElem?_eq_none (by simpa [Int.toBytes_length] using far), Option.none_or,
    Std.ExtHashMap.get?_eq_getElem?]

theorem stockEntryImageSatisfiable :
    StockEntryImage stockHostFile (stockHostFile.At 0x400000#64) :=
  stockEntryImageOfLow (fun a low => (stockHostMemLow a low).symm)
    ⟨stockHostFileCases, fun index => (stockHostAtSatisfiable index).caseMapped,
      stockHostFileTable, (stockHostAtSatisfiable ⟨0, by decide⟩).tableMapped,
      (stockHostAtSatisfiable ⟨0, by decide⟩).selectedSlot⟩

def cliCaseIndex (byte : UInt8) (digit : CliSelectorByte byte) : Fin stockCaseArguments.length :=
  ⟨byte.toNat - 48, by
    have := digit.2
    change byte.toNat - 48 < 11
    omega⟩

theorem stockSetupDoneHostAt {file : List UInt8} {entry d : MachineData} {byte : UInt8}
    (digit : CliSelectorByte byte) (image : StockEntryImage file entry.dmem)
    (done : StockSetupDone entry byte d) :
    StockHostAt file d (cliCaseIndex byte digit) := by
  have below := stockSetupDoneBelowGuard done
  have bound : (cliCaseIndex byte digit).val < 11 := (cliCaseIndex byte digit).isLt
  have record : (stockCaseRecordAddress (cliCaseIndex byte digit)).toNat =
      0x403000 + 32 * (cliCaseIndex byte digit).val := by
    unfold stockCaseRecordAddress
    rw [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (by omega)]
  have agreeAt : ∀ (addr : BitVec 64) (n : Nat), addr.toNat + n ≤ 0x10000000 →
      d.dmem.loadBytes addr n = entry.dmem.loadBytes addr n := by
    intro addr n fits
    apply loadBytesAgree
    intro i inRange
    apply below
    rw [BitVec.toNat_add, BitVec.toNat_ofNat]
    omega
  obtain ⟨first, second⟩ := image.caseMapped (cliCaseIndex byte digit)
  refine ⟨?_, image.caseFile _, ⟨?_, ?_⟩, image.tableFile, ?_, ?_, ?_⟩
  · rw [done.regs]
    change (UInt64.ofNat (byte.toNat - 48)).toBitVec = _
    rw [UInt64.toBitVec_ofNat']
    rfl
  · rw [agreeAt _ 8 (by omega)]
    exact first
  · rw [agreeAt _ 8 (by rw [(stockCaseArgumentSpan _).2.2.2]; omega)]
    exact second
  · intro i inTable
    rw [below _ (by rw [BitVec.toNat_ofNat]; omega)]
    exact image.tableMapped i inTable
  · obtain ⟨old, slot⟩ := image.selectedSlot
    refine ⟨old, ?_⟩
    unfold Mem.loadInt at slot ⊢
    rw [agreeAt _ 8 (by decide)]
    exact slot
  · obtain ⟨bytes, loaded⟩ := loadBytesPresent d.dmem 0x10010ff8#64 8 fun i inWord =>
      (stockSetupDoneStack done).2.2.2.2.1 _
        (by rw [BitVec.toNat_add, BitVec.toNat_ofNat, BitVec.toNat_ofNat]; omega)
        (by rw [BitVec.toNat_add, BitVec.toNat_ofNat, BitVec.toNat_ofNat]; omega)
    refine ⟨Int.ofBytes bytes, ?_⟩
    unfold Mem.loadInt
    rw [loaded]
    rfl

attribute [local simp] selectCaseLea selectCaseShift selectCaseAdd selectCaseLength
  rangeCmp rangeJae tableLea tableCmp budgetJa cliStart cliArgcCmp cliJneFail cliArgvLoad
  cliByteLoad cliSelectorSub cliSelectorCmp cliSelectorJa cliStackAlign cliMmapNumber
  cliArenaAddress
  cliArenaLength cliReadWrite cliMmapFlags cliMmapFd cliMmapOffset cliSyscall cliArenaCheck
  cliGuardAddress cliGuardLength cliGuardProt cliGuardCheck cliMprotectNumber cliStackAddress
  cliStackLength cliStackCheck

set_option maxRecDepth 8192 in
set_option maxHeartbeats 1000000 in
private theorem stockStubFailLabel : stockStubText.labels.label? "fail" = some 0x40050f := by
  change stockStubText.withAddresses.findSome? (fun d =>
    if d.directive = .label "fail" then some d.addr else none) = some 0x40050f
  simp [Kraken.Executable.withAddresses, stockStubText, stockAdmissionCode, callSetupCode]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 1000000 in
theorem stockStubTextCliSelectionAt : StockCliSelectionAt stockStubText := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, stockStubFailLabel⟩
  all_goals simp [Kraken.Executable.directivesAtAddress, Kraken.Executable.withAddresses,
    stockStubText, stockAdmissionCode, callSetupCode]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 1000000 in
theorem stockStubTextSetupChecksAt : StockSetupChecksAt stockStubText := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
    stockStubFailLabel⟩
  all_goals simp [Kraken.Executable.directivesAtAddress, Kraken.Executable.withAddresses,
    stockStubText, stockAdmissionCode, callSetupCode]

theorem stockStubFileCliPlacements (file : List UInt8) {e : Executable}
    (accepted : stockStubOfSlice ((file.drop 0x2f0).take 555) = some e) :
    StockCliSelectionAt e ∧ StockSetupChecksAt e := by
  obtain ⟨_, rfl⟩ := stockStubOfSliceSome accepted
  exact ⟨stockStubTextCliSelectionAt, stockStubTextSetupChecksAt⟩

theorem cliSyscallStuck (e : Executable) (pc : Int64)
    (code : e.directivesAtAddress pc = [cliSyscall]) (s : MachineData)
    (post : MachineState → Prop) : ¬ step1 e ⟨s, pc⟩ post := by
  unfold step1 Executable.step
  rw [code]
  have filled : (⟨#[0x0f, 0x05]⟩ : ByteArray).isEmpty = false := by decide
  simp [Directives.interp, Directive.interp, cliSyscall, filled, Effects.All]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 1000000 in
private theorem stockStubExitCall : stockStubText.directivesAtAddress 0x400519 = [cliSyscall] := by
  simp [Kraken.Executable.directivesAtAddress, Kraken.Executable.withAddresses,
    stockStubText, stockAdmissionCode, callSetupCode]

theorem stockStubTextExitStuck (d : MachineData) (exit : d.regs.rax = 60)
    (post : MachineState → Prop) :
    ¬ provisionalSetupStep stockStubText ⟨d, 0x400519⟩ post := by
  rintro (run | ⟨_, args, _⟩)
  · exact cliSyscallStuck _ _ stockStubExitCall d post run
  · rcases args with ⟨number, _⟩ | ⟨number, _⟩ <;> rw [exit] at number <;>
      exact absurd number (by decide)

def StockAdmissionResult (s : MachineData) (index : Fin stockCaseArguments.length)
    (t : MachineState) : Prop :=
  ((stockCaseLength index).toNat ≤ 96 ∧ t = stockFixtureEntry s index) ∨
  ((stockCaseLength index).toNat = 97 ∧ t = stockRejection s index ∧ t.pc = 0x4004fa) ∨
  (98 ≤ (stockCaseLength index).toNat ∧ t = stockRejection s index ∧ t.pc = 0x400501)

theorem stockEntryOutcome (e : Executable) (selection : StockCliSelectionAt e)
    (checks : StockSetupChecksAt e) (window : StockStackWindowAt e)
    (caseSelection : StockCaseSelectionAt e) {readCode : Int64 → Nat → Option (List UInt8)}
    (admission : StockAdmissionPlacement e readCode) (file : List UInt8) (s : MachineData)
    (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int))
    (image : StockEntryImage file s.dmem) :
    Eventually (provisionalSetupStep e) (fun t =>
      t.pc = 0x40050f ∨
      (argc = 2 ∧ ∃ (digit : CliSelectorByte byte) (d : MachineData),
        StockSetupDone s byte d ∧
        StockAdmissionResult d (cliCaseIndex byte digit) t)) ⟨s, 0x4002f0⟩ := by
  apply stockCliSetupEventually e selection checks s argc argv1 byte argcRead argvRead byteRead
  · intro d
    exact .done _ (.inl rfl)
  · intro two digit d done
    exact eventually_weaken _ _ _ _ (fun t result => .inr ⟨two, digit, d, done, result⟩)
      (provisionalSetupStepOfStep1 (stockAdmissionRunOutcome e window caseSelection admission
        file d (cliCaseIndex byte digit) (stockSetupDoneHostAt digit image done)))

theorem stockStubFileEntryOutcome (file : List UInt8) {e : Executable}
    (accepted : stockStubOfSlice ((file.drop 0x2f0).take 555) = some e) (s : MachineData)
    (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int))
    (image : StockEntryImage file s.dmem) :
    Eventually (provisionalSetupStep e) (fun t =>
      t.pc = 0x40050f ∨
      (argc = 2 ∧ ∃ (digit : CliSelectorByte byte) (d : MachineData),
        StockSetupDone s byte d ∧
        StockAdmissionResult d (cliCaseIndex byte digit) t)) ⟨s, 0x4002f0⟩ :=
  let ⟨selection, checks⟩ := stockStubFileCliPlacements file accepted
  let ⟨window, caseSelection, admission⟩ := stockStubFilePlacements file accepted
  stockEntryOutcome e selection checks window caseSelection admission file s argc argv1 byte
    argcRead argvRead byteRead image

theorem stockStubTextEntryOutcome (file : List UInt8) (s : MachineData)
    (argc argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some (argc.toNat : Int))
    (argvRead : argc = 2 →
      s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : argc = 2 → s.dmem.loadInt argv1.toBitVec 1 = some (byte.toNat : Int))
    (image : StockEntryImage file s.dmem) :
    Eventually (provisionalSetupStep stockStubText) (fun t =>
      t.pc = 0x40050f ∨
      (argc = 2 ∧ ∃ (digit : CliSelectorByte byte) (d : MachineData),
        StockSetupDone s byte d ∧
        StockAdmissionResult d (cliCaseIndex byte digit) t)) ⟨s, 0x4002f0⟩ :=
  stockEntryOutcome stockStubText stockStubTextCliSelectionAt stockStubTextSetupChecksAt
    stockStubTextStackWindowAt stockStubTextCaseSelectionAt
    (stockStubTextAdmissionPlacement stockHostFile stockHostFileAdmission) file s argc argv1 byte
    argcRead argvRead byteRead image

def stockEntryStack : List UInt8 :=
  [2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x18, 0, 0, 0, 0x70, 0x7f, 0, 0, 0x30]

def stockEntryMem : Mem 64 :=
  stockHostFile.At 0x400000#64 ∪ stockEntryStack.At 0x7f7000000000#64

def stockEntryState : MachineData :=
  { regs := { rsp := 0x7f7000000000 }, dmem := stockEntryMem }

def stockEntryFile : List UInt8 :=
  stockHostFile.take 0x2f0 ++ stockStubBytes ++ stockHostFile.drop 0x51b

private theorem stockEntryMemStack (i : Nat) (inStack : i < 25) :
    stockEntryMem.get? (0x7f7000000000#64 + BitVec.ofNat 64 i) = stockEntryStack[i]? := by
  have stack := get?_At_idx stockEntryStack 0x7f7000000000#64 i (by omega)
    (by simp [stockEntryStack])
  obtain ⟨v, found⟩ := Option.isSome_iff_exists.mp
    (show stockEntryStack[i]?.isSome by simp [stockEntryStack]; omega)
  rw [Std.ExtHashMap.get?_eq_getElem?] at stack
  unfold stockEntryMem
  rw [Std.ExtHashMap.get?_eq_getElem?, Std.ExtHashMap.getElem?_union, stack, found]
  rfl

private theorem stockEntryMemLow (a : BitVec 64) (low : a.toNat < 0x10000000) :
    stockEntryMem.get? a = (stockHostFile.At 0x400000#64).get? a := by
  have far : ¬ (a - 0x7f7000000000#64).toNat < 25 := by
    rw [BitVec.toNat_sub]
    have := a.isLt
    simp
    omega
  have size : stockEntryStack.length = 25 := rfl
  unfold stockEntryMem
  rw [Std.ExtHashMap.get?_eq_getElem?, Std.ExtHashMap.getElem?_union,
    get?_At _ _ _ (by simp [stockEntryStack]), List.getElem?_eq_none (by rw [size]; omega),
    Option.none_or, Std.ExtHashMap.get?_eq_getElem?]

private theorem stockEntryStackLoad (offset n : Nat) (fits : offset + n ≤ 25) :
    stockEntryMem.loadBytes (0x7f7000000000#64 + BitVec.ofNat 64 offset) n =
      ((List.range n).map fun i => stockEntryStack[offset + i]?).mapM id := by
  unfold Mem.loadBytes
  have lookups : ∀ i ∈ List.range n, stockEntryMem.get?
      (0x7f7000000000#64 + BitVec.ofNat 64 offset + BitVec.ofNat 64 i) =
        stockEntryStack[offset + i]? := by
    intro i member
    have := List.mem_range.mp member
    rw [BitVec.add_assoc, ← BitVec.ofNat_add]
    exact stockEntryMemStack _ (by omega)
  rw [List.map_congr_left lookups]

private theorem stockEntryImageOfSuffix {file file' : List UInt8} {m : Mem 64}
    (same : file'.drop 0x51b = file.drop 0x51b) (image : StockEntryImage file m) :
    StockEntryImage file' m := by
  have dropAt : ∀ (l : List UInt8) (k : Nat), 0x51b ≤ k →
      l.drop k = (l.drop 0x51b).drop (k - 0x51b) := by
    intro l k above
    rw [List.drop_drop, Nat.add_sub_cancel' above]
  have cases : ∀ index,
      stockCaseFileArguments file' index = stockCaseFileArguments file index := by
    intro index
    have bound : index.val < 11 := index.isLt
    have above : 0x51b ≤ stockCaseRecordOffset index := by
      unfold stockCaseRecordOffset
      omega
    unfold stockCaseFileArguments
    rw [dropAt file' _ above, dropAt file _ above, same]
  refine ⟨fun index => (cases index).trans (image.caseFile index), fun index => ?_, ?_,
    fun i inTable => ?_, image.selectedSlot⟩
  · unfold StockCaseArgumentsMapped
    rw [cases index]
    exact image.caseMapped index
  · rw [dropAt file' 0x49f8 (by decide), same, ← dropAt file 0x49f8 (by decide)]
    exact image.tableFile
  · rw [image.tableMapped i inTable, show 0x49f8 + i = 0x51b + (0x49f8 + i - 0x51b) by omega,
      ← List.getElem?_drop, ← List.getElem?_drop, same]

theorem stockEntrySatisfiable :
    stockEntryState.dmem.loadInt stockEntryState.regs.rsp.toBitVec 8 =
      some ((2 : UInt64).toNat : Int) ∧
    stockEntryState.dmem.loadInt (stockEntryState.regs.rsp.toBitVec + 16#64) 8 =
      some ((0x7f7000000018 : UInt64).toNat : Int) ∧
    stockEntryState.dmem.loadInt (0x7f7000000018 : UInt64).toBitVec 1 =
      some ((0x30 : UInt8).toNat : Int) ∧
    StockEntryImage stockHostFile stockEntryState.dmem := by
  refine ⟨?_, ?_, ?_, stockEntryImageOfLow stockEntryMemLow stockEntryImageSatisfiable⟩
  · have load := stockEntryStackLoad 0 8 (by decide)
    simp only [BitVec.add_zero] at load
    change (stockEntryMem.loadBytes 0x7f7000000000#64 8).map Int.ofBytes = _
    rw [load]
    rfl
  · change (stockEntryMem.loadBytes (0x7f7000000000#64 + BitVec.ofNat 64 16) 8).map
      Int.ofBytes = _
    rw [stockEntryStackLoad 16 8 (by decide)]
    rfl
  · change (stockEntryMem.loadBytes (0x7f7000000000#64 + BitVec.ofNat 64 24) 1).map
      Int.ofBytes = _
    rw [stockEntryStackLoad 24 1 (by decide)]
    rfl

theorem stockEntryFileSatisfiable :
    stockStubOfSlice ((stockEntryFile.drop 0x2f0).take 555) = some stockStubText ∧
    StockEntryImage stockEntryFile stockEntryState.dmem := by
  have prefixSize : (stockHostFile.take 0x2f0).length = 0x2f0 := by
    simp [stockHostFileLength]
  have stubSize : (stockHostFile.take 0x2f0 ++ stockStubBytes).length = 0x51b := by
    simp [prefixSize, stockStubBytesLength]
  refine ⟨?_, stockEntryImageOfSuffix ?_ stockEntrySatisfiable.2.2.2⟩
  · unfold stockEntryFile stockStubOfSlice
    rw [List.append_assoc, List.drop_left' prefixSize, List.take_left' stockStubBytesLength]
    simp
  · unfold stockEntryFile
    rw [List.drop_left' stubSize]

theorem stockEntryMemRequestsFree (a : BitVec 64) (low : 0x10000000 ≤ a.toNat)
    (high : a.toNat < 0x78000000) : stockEntryMem.get? a = none := by
  have stackFar : ¬ (a - 0x7f7000000000#64).toNat < 25 := by
    rw [BitVec.toNat_sub]
    have := a.isLt
    simp
    omega
  have fileFar : ¬ (a - 0x400000#64).toNat < 0x5030 := by
    rw [BitVec.toNat_sub]
    have := a.isLt
    simp
    omega
  have size : stockEntryStack.length = 25 := rfl
  unfold stockEntryMem
  rw [Std.ExtHashMap.get?_eq_getElem?, Std.ExtHashMap.getElem?_union,
    get?_At _ _ _ (by simp [stockEntryStack]), List.getElem?_eq_none (by rw [size]; omega),
    Option.none_or, get?_At _ _ _ (by rw [stockHostFileLength]; decide),
    List.getElem?_eq_none (by rw [stockHostFileLength]; omega)]

theorem stockEntrySucceeds :
    stockEntryState.dmem.loadInt (0x7f7000000018 : UInt64).toBitVec 1 =
      some ((0x30 : UInt8).toNat : Int) ∧
    ∃ (digit : CliSelectorByte 0x30) (d : MachineData),
      StockSetupDone stockEntryState 0x30 d ∧ d.regs.rbx = 0 ∧
      cliCaseIndex 0x30 digit = ⟨0, by decide⟩ ∧
      Eventually (step1 stockStubText) (· = stockFixtureEntry d (cliCaseIndex 0x30 digit))
        ⟨d, 0x400393⟩ := by
  have digit : CliSelectorByte 0x30 := by decide
  obtain ⟨d, done⟩ := stockSetupDoneSatisfiable stockEntryState 0x30
  have admitted : (stockCaseLength (cliCaseIndex 0x30 digit)).toNat ≤ 96 :=
    (stockCaseAdmitted ⟨0, by decide⟩).1.2 (by decide)
  refine ⟨stockEntrySatisfiable.2.2.1, digit, d, done, by rw [done.regs]; rfl, rfl, ?_⟩
  refine eventually_weaken _ _ _ _ ?_ (stockStubTextAdmissionOutcome stockHostFile d
    (cliCaseIndex 0x30 digit) (stockSetupDoneHostAt digit stockEntrySatisfiable.2.2.2 done))
  rintro t (⟨_, rfl⟩ | ⟨long, _⟩ | ⟨long, _⟩)
  · rfl
  all_goals omega

example : Eventually (provisionalSetupStep stockStubText) (fun t =>
      t.pc = 0x40050f ∨
      ((2 : UInt64) = 2 ∧ ∃ (digit : CliSelectorByte 0x30) (d : MachineData),
        StockSetupDone stockEntryState 0x30 d ∧
        StockAdmissionResult d (cliCaseIndex 0x30 digit) t)) ⟨stockEntryState, 0x4002f0⟩ :=
  let ⟨argc, argv, byte, image⟩ := stockEntrySatisfiable
  stockStubTextEntryOutcome stockHostFile stockEntryState 2 0x7f7000000018 0x30 argc
    (fun _ => argv) (fun _ => byte) image

example : Eventually (provisionalSetupStep stockStubText) (fun t =>
      t.pc = 0x40050f ∨
      ((2 : UInt64) = 2 ∧ ∃ (digit : CliSelectorByte 0x30) (d : MachineData),
        StockSetupDone stockEntryState 0x30 d ∧
        StockAdmissionResult d (cliCaseIndex 0x30 digit) t)) ⟨stockEntryState, 0x4002f0⟩ :=
  let ⟨argc, argv, byte, _⟩ := stockEntrySatisfiable
  let ⟨accepted, image⟩ := stockEntryFileSatisfiable
  stockStubFileEntryOutcome stockEntryFile accepted stockEntryState 2 0x7f7000000018 0x30 argc
    (fun _ => argv) (fun _ => byte) image

example (s : MachineData) (argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some ((3 : UInt64).toNat : Int)) :
    Eventually (step1 stockStubText) (· = cliArgcFailure s 3) ⟨s, 0x4002f0⟩ := by
  refine eventually_weaken _ _ _ _ ?_ (stockCliSelectionOutcome stockStubText
    stockStubTextCliSelectionAt s 3 argv1 byte argcRead
    (fun three => absurd three (by decide)) (fun three => absurd three (by decide)))
  rintro t (⟨_, rfl⟩ | ⟨two, _⟩ | ⟨two, _⟩)
  · rfl
  all_goals exact absurd two (by decide)

example (s : MachineData) (argv1 : UInt64)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some ((2 : UInt64).toNat : Int))
    (argvRead : s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : s.dmem.loadInt argv1.toBitVec 1 = some ((0x3b : UInt8).toNat : Int)) :
    Eventually (step1 stockStubText) (· = cliSelectorFailure s argv1 0x3b) ⟨s, 0x4002f0⟩ := by
  refine eventually_weaken _ _ _ _ ?_ (stockCliSelectionOutcome stockStubText
    stockStubTextCliSelectionAt s 2 argv1 0x3b argcRead (fun _ => argvRead) (fun _ => byteRead))
  rintro t (⟨two, _⟩ | ⟨_, _, rfl⟩ | ⟨_, digit, _⟩)
  · exact absurd rfl two
  · rfl
  · exact absurd digit (by decide)

example (s : MachineData) (argv1 : UInt64)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some ((2 : UInt64).toNat : Int))
    (argvRead : s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : s.dmem.loadInt argv1.toBitVec 1 = some ((0x2f : UInt8).toNat : Int)) :
    Eventually (step1 stockStubText) (· = cliSelectorFailure s argv1 0x2f) ⟨s, 0x4002f0⟩ := by
  refine eventually_weaken _ _ _ _ ?_ (stockCliSelectionOutcome stockStubText
    stockStubTextCliSelectionAt s 2 argv1 0x2f argcRead (fun _ => argvRead) (fun _ => byteRead))
  rintro t (⟨two, _⟩ | ⟨_, _, rfl⟩ | ⟨_, digit, _⟩)
  · exact absurd rfl two
  · rfl
  · exact absurd digit (by decide)

example : (cliSelectorOffset 0x2f).setWidth 64 = 0xffffffff#64 ∧ CondCode.a.interp
    (cliCompareFlags (cliSelectorOffset 0x2f) 10#32) = true := by
  decide

example (s : MachineData) (af : Bool) :
    (cliSelectedData s 0x30 af).regs.rbx = 0 ∧ (cliSelectedData s 0x3a af).regs.rbx = 10 :=
  ⟨rfl, rfl⟩

example (file : List UInt8) (s : MachineData) (argv1 : UInt64) (byte : UInt8)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some ((3 : UInt64).toNat : Int))
    (image : StockEntryImage file s.dmem) :
    Eventually (provisionalSetupStep stockStubText) (·.pc = 0x40050f) ⟨s, 0x4002f0⟩ := by
  refine eventually_weaken _ _ _ _ ?_ (stockStubTextEntryOutcome file s 3 argv1 byte argcRead
    (fun three => absurd three (by decide)) (fun three => absurd three (by decide)) image)
  rintro t (fail | ⟨two, _⟩)
  · exact fail
  · exact absurd two (by decide)

example (file : List UInt8) (s : MachineData) (argv1 : UInt64)
    (argcRead : s.dmem.loadInt s.regs.rsp.toBitVec 8 = some ((2 : UInt64).toNat : Int))
    (argvRead : s.dmem.loadInt (s.regs.rsp.toBitVec + 16#64) 8 = some (argv1.toNat : Int))
    (byteRead : s.dmem.loadInt argv1.toBitVec 1 = some ((0x3b : UInt8).toNat : Int))
    (image : StockEntryImage file s.dmem) :
    Eventually (provisionalSetupStep stockStubText) (·.pc = 0x40050f) ⟨s, 0x4002f0⟩ := by
  refine eventually_weaken _ _ _ _ ?_ (stockStubTextEntryOutcome file s 2 argv1 0x3b argcRead
    (fun _ => argvRead) (fun _ => byteRead) image)
  rintro t (fail | ⟨_, digit, _⟩)
  · exact fail
  · exact absurd digit (by decide)

end LeanVM.Admission

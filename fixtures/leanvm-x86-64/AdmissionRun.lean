import TableStateBridge
import StackWindow

namespace LeanVM.Admission

structure StockHostAt (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) : Prop where
  selector : s.regs.rbx.toBitVec = BitVec.ofNat 64 index.val
  caseFile : stockCaseFileArguments file index = stockCaseArgumentBytes index
  caseMapped : StockCaseArgumentsMapped file s.dmem index
  tableFile : (file.drop 0x49f8).take 784 = stockTableBytes
  tableMapped : ∀ i : Nat, i < 784 →
    s.dmem.get? (BitVec.ofNat 64 (0x4049f8 + i)) = file[0x49f8 + i]?
  selectedSlot : ∃ old, s.dmem.loadInt 0x405028#64 8 = some old
  returnSlot : ∃ old, s.dmem.loadInt 0x10010ff8#64 8 = some old

def stockSelectedData (s : MachineData) (index : Fin stockCaseArguments.length) : MachineData :=
  (stockCaseSelectionSuccessor (stockStackWindowSuccessor s).data index).data

def stockFixtureEntry (s : MachineData) (index : Fin stockCaseArguments.length) : MachineState :=
  callSetupSuccessor (provisionalAdmissionSuccessor (stockSelectedData s index)).data
    (stockCasePointer index).toBitVec

def stockRejection (s : MachineData) (index : Fin stockCaseArguments.length) : MachineState :=
  provisionalAdmissionSuccessor (stockSelectedData s index)

theorem stockSelectedLength (s : MachineData) (index : Fin stockCaseArguments.length) :
    (stockSelectedData s index).regs.rdx = stockCaseLength index :=
  rfl

theorem stockSelectedRecord (s : MachineData) (index : Fin stockCaseArguments.length)
    (selector : s.regs.rbx.toBitVec = BitVec.ofNat 64 index.val) :
    (stockSelectedData s index).regs.r12.toBitVec = stockCaseRecordAddress index := by
  have r12 : (stockSelectedData s index).regs.r12.toBitVec =
      (s.regs.rbx.toBitVec <<< (5 : Nat)) + 0x403000#64 := rfl
  rw [r12, selector]
  have address : ∀ i : Fin stockCaseArguments.length,
      (BitVec.ofNat 64 i.val <<< (5 : Nat)) + 0x403000#64 = stockCaseRecordAddress i := by
    decide
  exact address index

theorem stockHostTableEntry {file : List UInt8} {s : MachineData}
    {index : Fin stockCaseArguments.length} (host : StockHostAt file s index)
    (inRange : (stockCaseLength index).toNat < stackTableLength) :
    s.dmem.loadInt (tableEntryAddress (stockCaseLength index).toNat) 8 =
      some (stackRequired (stockCaseLength index).toNat : Int) :=
  stockTableLoadOfMappedFile file s.dmem host.tableFile host.tableMapped _ inRange

theorem stockRejectionPc (s : MachineData) (index : Fin stockCaseArguments.length) :
    (stockRejection s index).pc = if (stockCaseLength index).toNat ≤ 96 then 0x4003f3
      else if (stockCaseLength index).toNat < 98 then 0x4004fa else 0x400501 :=
  provisionalAdmissionSuccessorPc _

theorem stockFixtureEntryAbi (s : MachineData) (index : Fin stockCaseArguments.length) :
    (stockFixtureEntry s index).pc = 0x400120 ∧
    (stockFixtureEntry s index).data.regs.rdi = 0x405008 ∧
    (stockFixtureEntry s index).data.regs.rsi = stockCasePointer index ∧
    (stockFixtureEntry s index).data.regs.rdx = stockCaseLength index ∧
    (stockFixtureEntry s index).data.regs.rsp = 0x10010ff8 ∧
    (stockFixtureEntry s index).data.dmem.loadInt 0x10010ff8#64 8 = some 0x400449 := by
  refine ⟨rfl, rfl, UInt64.ofBitVec_toBitVec _, ?_, rfl, callSetupReturnSlot _ _⟩
  exact provisionalAdmissionSuccessorRdx (stockSelectedData s index)

theorem stockAdmissionRunEventually (e : Executable) (window : StockStackWindowAt e)
    (selection : StockCaseSelectionAt e) {readCode : Int64 → Nat → Option (List UInt8)}
    (admission : StockAdmissionPlacement e readCode) (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) (host : StockHostAt file s index)
    (post : MachineState → Prop)
    (admitted : (stockCaseLength index).toNat ≤ 96 →
      Eventually (step1 e) post (stockFixtureEntry s index))
    (rejected : 96 < (stockCaseLength index).toNat →
      Eventually (step1 e) post (stockRejection s index)) :
    Eventually (step1 e) post ⟨s, 0x400393⟩ := by
  obtain ⟨rangeCmpAt, jaeAt, rangeRejectAt, leaAt, tableCmpAt, jaAt, budgetRejectAt⟩ :=
    stockAdmissionGuardPlacements admission
  apply stockStackWindowThenSelection e window selection file s index host.selector host.caseFile
    host.caseMapped post
  change Eventually (step1 e) post ⟨stockSelectedData s index, 0x4003d1⟩
  have tableLoad := fun inRange => stockHostTableEntry host inRange
  by_cases admit : (stockCaseLength index).toNat ≤ 96
  · obtain ⟨savedCase, selectedMapped⟩ := host.selectedSlot
    obtain ⟨ra, retMapped⟩ := host.returnSlot
    exact admissionThenCall e rangeCmpAt jaeAt rangeRejectAt leaAt tableCmpAt jaAt budgetRejectAt
      (stockAdmissionCallSetupAt admission) (stockSelectedData s index) admit tableLoad
      (stockCasePointer index).toBitVec (stockStackWindowSelectionStackTop s index)
      (stockCaseInputOfMappedFile file (stockSelectedData s index) index host.caseFile
        host.caseMapped (stockSelectedRecord s index host.selector))
      savedCase ra selectedMapped retMapped post (admitted admit)
  · exact provisionalAdmissionEventually e rangeCmpAt jaeAt rangeRejectAt leaAt tableCmpAt jaAt
      budgetRejectAt (stockSelectedData s index) tableLoad post (rejected (by omega))

theorem stockAdmissionRunOutcome (e : Executable) (window : StockStackWindowAt e)
    (selection : StockCaseSelectionAt e) {readCode : Int64 → Nat → Option (List UInt8)}
    (admission : StockAdmissionPlacement e readCode) (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) (host : StockHostAt file s index) :
    Eventually (step1 e) (fun t =>
      ((stockCaseLength index).toNat ≤ 96 ∧ t = stockFixtureEntry s index) ∨
      ((stockCaseLength index).toNat = 97 ∧ t = stockRejection s index ∧ t.pc = 0x4004fa) ∨
      (98 ≤ (stockCaseLength index).toNat ∧ t = stockRejection s index ∧ t.pc = 0x400501))
      ⟨s, 0x400393⟩ := by
  apply stockAdmissionRunEventually e window selection admission file s index host
  · intro admit
    exact .done _ (.inl ⟨admit, rfl⟩)
  · intro reject
    apply Eventually.done
    have pc := stockRejectionPc s index
    have notAdmitted : ¬ (stockCaseLength index).toNat ≤ 96 := by omega
    by_cases budget : (stockCaseLength index).toNat < 98
    · simp only [notAdmitted, budget, ↓reduceIte] at pc
      exact .inr (.inl ⟨by omega, rfl, pc⟩)
    · simp only [notAdmitted, budget, ↓reduceIte] at pc
      exact .inr (.inr ⟨by omega, rfl, pc⟩)

theorem stockCaseAdmitted (index : Fin stockCaseArguments.length) :
    ((stockCaseLength index).toNat ≤ 96 ↔ index.val ∉ [5, 6, 7]) ∧
    ((stockCaseLength index).toNat = 97 ↔ index.val = 5) := by
  revert index
  decide

def stockHostFile : List UInt8 :=
  List.replicate 0x3d1 0 ++ stockAdmissionBytes ++ List.replicate (0x3000 - 0x449) 0 ++
    (List.finRange stockCaseArguments.length).flatMap
      (fun index => stockCaseArgumentBytes index ++ List.replicate 16 0) ++
    List.replicate (0x49f8 - 0x3160) 0 ++ stockTableBytes ++ List.replicate (0x5030 - 0x4d08) 0

theorem stockHostFileLength : stockHostFile.length = 0x5030 := by
  decide +kernel

theorem stockHostFileAdmission : (stockHostFile.drop 0x3d1).take 120 = stockAdmissionBytes := by
  decide +kernel

theorem stockHostFileCases (index : Fin stockCaseArguments.length) :
    stockCaseFileArguments stockHostFile index = stockCaseArgumentBytes index := by
  revert index
  decide +kernel

theorem stockHostFileTable : (stockHostFile.drop 0x49f8).take 784 = stockTableBytes := by
  decide +kernel

def stockHostMem : Mem 64 :=
  Mem.storeInt (stockHostFile.At 0x400000#64) 0x10010ff8#64 8 0

def stockHostState (index : Fin stockCaseArguments.length) : MachineData :=
  { regs := { rbx := UInt64.ofNat index.val }, dmem := stockHostMem }

private theorem storedFileGet (file : List UInt8) (fileSize : file.length = 0x5030) (k : Nat)
    (inFile : k < 0x5030) :
    (Mem.storeInt (file.At 0x400000#64) 0x10010ff8#64 8 0).get?
      (BitVec.ofNat 64 (0x400000 + k)) = file[k]? := by
  have far : 8 ≤ (BitVec.ofNat 64 (0x400000 + k) - 0x10010ff8#64).toNat := by
    simp only [BitVec.toNat_sub, BitVec.toNat_ofNat]
    omega
  have offset : (BitVec.ofNat 64 (0x400000 + k) - 0x400000#64).toNat = k := by
    simp only [BitVec.toNat_sub, BitVec.toNat_ofNat]
    omega
  change (file.At 0x400000#64 ∪ (Int.toBytes 8 0).At 0x10010ff8#64)[
    BitVec.ofNat 64 (0x400000 + k)]? = _
  rw [Std.ExtHashMap.getElem?_union, get?_At _ _ _ (by simp [Int.toBytes_length]),
    List.getElem?_eq_none (by simpa [Int.toBytes_length] using far)]
  change (file.At 0x400000#64)[BitVec.ofNat 64 (0x400000 + k)]? = _
  rw [get?_At _ _ _ (by rw [fileSize]; decide), offset]

private theorem storedFileSlot (file : List UInt8) (i : Nat) (inWord : i < 8) :
    (Mem.storeInt (file.At 0x400000#64) 0x10010ff8#64 8 0).get?
      (0x10010ff8#64 + BitVec.ofNat 64 i) = (Int.toBytes 8 0)[i]? := by
  change (file.At 0x400000#64 ∪ (Int.toBytes 8 0).At 0x10010ff8#64)[
    0x10010ff8#64 + BitVec.ofNat 64 i]? = _
  rw [Std.ExtHashMap.getElem?_union]
  have written := get?_At_idx (Int.toBytes 8 0) 0x10010ff8#64 i (by omega)
    (by simp [Int.toBytes_length])
  simp only [Std.ExtHashMap.get?_eq_getElem?] at written
  rw [written, List.getElem?_eq_getElem (by simpa [Int.toBytes_length] using inWord)]
  rfl

private theorem hostMemFile (k : Nat) (inFile : k < 0x5030) :
    stockHostMem.get? (BitVec.ofNat 64 (0x400000 + k)) = stockHostFile[k]? :=
  storedFileGet stockHostFile stockHostFileLength k inFile

private theorem loadBytesOfLookups (m : Mem 64) (addr : BitVec 64) (bs : List UInt8)
    (read : ∀ i : Nat, i < bs.length → m.get? (addr + BitVec.ofNat 64 i) = bs[i]?) :
    m.loadBytes addr bs.length = some bs := by
  have lookups : ((List.range bs.length).map fun i => m.get? (addr + BitVec.ofNat 64 i)) =
      bs.map some := by
    apply List.ext_getElem?
    intro i
    by_cases inRange : i < bs.length
    · rw [List.getElem?_map, List.getElem?_range inRange, Option.map_some, read i inRange]
      simp [List.getElem?_eq_getElem inRange]
    · have outLeft : bs.length ≤ i := Nat.le_of_not_gt inRange
      have outRange : (List.range bs.length)[i]? = none :=
        List.getElem?_eq_none (by simp [outLeft])
      rw [List.getElem?_map, outRange, List.getElem?_map, List.getElem?_eq_none outLeft]
      rfl
  rw [Mem.loadBytes, lookups]
  simpa using (List.mapM_pure (m := Option) (f := id) (l := bs))

private theorem hostFileWord (start : Nat) (fits : start + 8 ≤ 0x5030) :
    stockHostMem.loadBytes (BitVec.ofNat 64 (0x400000 + start)) 8 =
      some ((stockHostFile.drop start).take 8) := by
  have size : ((stockHostFile.drop start).take 8).length = 8 := by
    simp [stockHostFileLength]
    omega
  have load := loadBytesOfLookups stockHostMem (BitVec.ofNat 64 (0x400000 + start))
    ((stockHostFile.drop start).take 8) (by
      intro i inWord
      rw [size] at inWord
      rw [← BitVec.ofNat_add, Nat.add_assoc, hostMemFile _ (by omega),
        List.getElem?_take_of_lt inWord, List.getElem?_drop])
  rwa [size] at load

theorem stockHostAtSatisfiable (index : Fin stockCaseArguments.length) :
    StockHostAt stockHostFile (stockHostState index) index := by
  have bound : index.val < 11 := index.isLt
  have record : stockCaseRecordAddress index =
      BitVec.ofNat 64 (0x400000 + (0x3000 + 32 * index.val)) := by
    unfold stockCaseRecordAddress
    congr 1
    omega
  refine ⟨?_, stockHostFileCases index, ⟨?_, ?_⟩, stockHostFileTable, ?_, ?_, ?_⟩
  · change (UInt64.ofNat index.val).toBitVec = _
    simp [UInt64.toBitVec_ofNat']
  · change stockHostMem.loadBytes _ 8 = _
    rw [record, hostFileWord _ (by omega)]
    simp [stockCaseFileArguments, stockCaseRecordOffset, List.take_take]
  · change stockHostMem.loadBytes _ 8 = _
    rw [record, ← BitVec.ofNat_add, show 0x400000 + (0x3000 + 32 * index.val) + 8 =
      0x400000 + (0x3000 + 32 * index.val + 8) by omega, hostFileWord _ (by omega)]
    simp [stockCaseFileArguments, stockCaseRecordOffset, List.drop_take, List.drop_drop]
  · intro i inTable
    change stockHostMem.get? _ = _
    rw [show 0x4049f8 + i = 0x400000 + (0x49f8 + i) by omega, hostMemFile _ (by omega)]
  · refine ⟨Int.ofBytes ((stockHostFile.drop 0x5028).take 8), ?_⟩
    change Option.map Int.ofBytes
      (stockHostMem.loadBytes (BitVec.ofNat 64 (0x400000 + 0x5028)) 8) = _
    rw [hostFileWord _ (by omega)]
    rfl
  · refine ⟨Int.ofBytes (Int.toBytes 8 0), ?_⟩
    change Option.map Int.ofBytes
      (stockHostMem.loadBytes 0x10010ff8#64 (Int.toBytes 8 0).length) = _
    rw [loadBytesOfLookups]
    · rfl
    intro i inWord
    exact storedFileSlot stockHostFile i (by simpa [Int.toBytes_length] using inWord)

theorem stockStubTextAdmissionRun (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) (host : StockHostAt file s index)
    (post : MachineState → Prop)
    (admitted : (stockCaseLength index).toNat ≤ 96 →
      Eventually (step1 stockStubText) post (stockFixtureEntry s index))
    (rejected : 96 < (stockCaseLength index).toNat →
      Eventually (step1 stockStubText) post (stockRejection s index)) :
    Eventually (step1 stockStubText) post ⟨s, 0x400393⟩ :=
  stockAdmissionRunEventually stockStubText stockStubTextStackWindowAt stockStubTextCaseSelectionAt
    (stockStubTextAdmissionPlacement stockHostFile stockHostFileAdmission) file s index host post
    admitted rejected

theorem stockStubTextAdmissionOutcome (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) (host : StockHostAt file s index) :
    Eventually (step1 stockStubText) (fun t =>
      ((stockCaseLength index).toNat ≤ 96 ∧ t = stockFixtureEntry s index) ∨
      ((stockCaseLength index).toNat = 97 ∧ t = stockRejection s index ∧ t.pc = 0x4004fa) ∨
      (98 ≤ (stockCaseLength index).toNat ∧ t = stockRejection s index ∧ t.pc = 0x400501))
      ⟨s, 0x400393⟩ :=
  stockAdmissionRunOutcome stockStubText stockStubTextStackWindowAt stockStubTextCaseSelectionAt
    (stockStubTextAdmissionPlacement stockHostFile stockHostFileAdmission) file s index host

private def fixtureGap : Kraken.Sized Directive :=
  ⟨.byteArray ⟨Array.replicate 0x1d0 0⟩, 0x1d0⟩

private def trappedStubText : Executable :=
  ⟨0x400120, fixtureGap :: stockStubText.program⟩

private theorem trappedWithAddresses :
    trappedStubText.withAddresses =
      { fixtureGap with addr := 0x400120 } :: stockStubText.withAddresses := by
  have start : (0x400120 : Int64) + Int64.ofNat fixtureGap.size = stockStubText.startAddr := by
    decide
  have eta : stockStubText = ⟨stockStubText.startAddr, stockStubText.program⟩ := rfl
  rw [trappedStubText, Kraken.Executable.withAddresses, start, ← eta]

private theorem trappedAt (pc : Int64) (away : pc ≠ 0x400120) :
    trappedStubText.directivesAtAddress pc = stockStubText.directivesAtAddress pc := by
  have skip : decide ((0x400120 : Int64) ≠ pc) = true := decide_eq_true (Ne.symm away)
  simp only [Kraken.Executable.directivesAtAddress, trappedWithAddresses, List.dropWhile_cons,
    skip, ↓reduceIte]

private theorem trappedLabels : trappedStubText.labels = stockStubText.labels := by
  unfold Kraken.Executable.labels
  rw [trappedWithAddresses]
  simp [fixtureGap]

private theorem trappedStep (t : MachineState) (q : MachineState → Prop) (away : t.pc ≠ 0x400120)
    (run : step1 trappedStubText t q) : step1 stockStubText t q := by
  unfold step1 Executable.step at *
  rwa [trappedAt t.pc away, trappedLabels] at run

private theorem trappedStuck (t : MachineState) (q : MachineState → Prop)
    (atFixture : t.pc = 0x400120) :
    ¬ step1 trappedStubText t q := by
  have gapFirst : ∃ rest, trappedStubText.directivesAtAddress t.pc = fixtureGap :: rest := by
    rw [atFixture]
    simp [Kraken.Executable.directivesAtAddress, trappedWithAddresses]
  obtain ⟨rest, first⟩ := gapFirst
  unfold step1 Executable.step
  rw [first]
  have filled : (⟨Array.replicate 0x1d0 0⟩ : ByteArray).isEmpty = false := by
    simp [ByteArray.isEmpty, ByteArray.size]
  simp [Directives.interp, Directive.interp, fixtureGap, filled, Effects.All]

private theorem trappedPlacements :
    StockStackWindowAt trappedStubText ∧ StockCaseSelectionAt trappedStubText ∧
    StockAdmissionPlacement trappedStubText (readStockAdmissionFile stockHostFile) := by
  have window := stockStubTextStackWindowAt
  have selection := stockStubTextCaseSelectionAt
  have admission := stockStubTextAdmissionPlacement stockHostFile stockHostFileAdmission
  have away : (stockAdmissionPlan.map (·.pc)).all (· != 0x400120) = true := by decide
  refine ⟨⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨admission.bytesAt, ?_, ?_, ?_⟩⟩
  all_goals first
    | (intro row member
       rw [trappedAt row.pc (by
         simpa using List.all_eq_true.mp away row.pc (List.mem_map_of_mem member))]
       exact admission.directiveAt row member)
    | (rw [trappedLabels]
       first | exact admission.rangeLabel | exact admission.budgetLabel)
    | (rw [trappedAt _ (by decide)]
       first
        | exact window.top | exact window.lea | exact window.baseCmp | exact window.baseJb
        | exact window.sub | exact window.budgetCmp | exact window.budgetJb
        | exact selection.lea | exact selection.shift | exact selection.add
        | exact selection.length)

theorem eventuallyAvoiding {e trap : Executable} {a : Int64} {post : MachineState → Prop}
    (agree : ∀ t q, t.pc ≠ a → step1 trap t q → step1 e t q)
    (stuck : ∀ t q, t.pc = a → ¬ step1 trap t q) {t : MachineState}
    (run : Eventually (step1 trap) post t) :
    Eventually (fun u q => u.pc ≠ a ∧ step1 e u q) post t := by
  induction run with
  | done t holds => exact .done t holds
  | step t mid first _ next =>
    by_cases atTrap : t.pc = a
    · exact absurd first (stuck t mid atTrap)
    · exact .step t mid ⟨atTrap, agree t mid atTrap first⟩ next

theorem stockStubTextAdmissionAvoidsFixture (file : List UInt8) (s : MachineData)
    (index : Fin stockCaseArguments.length) (host : StockHostAt file s index) :
    Eventually (fun t q => t.pc ≠ 0x400120 ∧ step1 stockStubText t q) (fun t =>
      ((stockCaseLength index).toNat ≤ 96 ∧ t = stockFixtureEntry s index) ∨
      ((stockCaseLength index).toNat = 97 ∧ t = stockRejection s index ∧ t.pc = 0x4004fa) ∨
      (98 ≤ (stockCaseLength index).toNat ∧ t = stockRejection s index ∧ t.pc = 0x400501))
      ⟨s, 0x400393⟩ := by
  obtain ⟨window, selection, admission⟩ := trappedPlacements
  exact eventuallyAvoiding trappedStep trappedStuck
    (stockAdmissionRunOutcome trappedStubText window selection admission file s index host)

example (index : Fin stockCaseArguments.length) :
    Eventually (step1 stockStubText) (fun t =>
      ((stockCaseLength index).toNat ≤ 96 ∧ t = stockFixtureEntry (stockHostState index) index) ∨
      ((stockCaseLength index).toNat = 97 ∧ t = stockRejection (stockHostState index) index ∧
        t.pc = 0x4004fa) ∨
      (98 ≤ (stockCaseLength index).toNat ∧ t = stockRejection (stockHostState index) index ∧
        t.pc = 0x400501))
      ⟨stockHostState index, 0x400393⟩ :=
  stockStubTextAdmissionOutcome stockHostFile _ index (stockHostAtSatisfiable index)

#print axioms stockAdmissionRunEventually
#print axioms stockAdmissionRunOutcome
#print axioms stockFixtureEntryAbi
#print axioms stockHostAtSatisfiable
#print axioms stockStubTextAdmissionRun
#print axioms stockStubTextAdmissionOutcome
#print axioms eventuallyAvoiding
#print axioms stockStubTextAdmissionAvoidsFixture

end LeanVM.Admission

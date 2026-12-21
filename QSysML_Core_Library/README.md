# QSysML core library

This directory consists of the files for the QSysML core library.

## Standard library usage

The core packages depend only on each other and on the SysML v2 and KerML standard libraries.
The table shows every standard library package each core package uses.
All uses are qualified names (for example `ScalarValues::Real`), so no package needs an `import` for them.
`ScalarValues`, `VectorValues` and `Collections` are from the Kernel Data Type Library, `SysML` is the SysML Systems Library, and the rest are from the Kernel Function Library.

| Package | Standard library packages used |
|---|---|
| `QMetadata` | `SysML` |
| `Ontology` | `NumericalFunctions`, `ScalarValues`, `SequenceFunctions` |
| `ComplexLinearAlgebra` | `Collections`, `ComplexFunctions`, `ControlFunctions`, `IntegerFunctions`, `RealFunctions`, `ScalarValues`, `SequenceFunctions`, `VectorValues` |
| `QStates` | `ComplexFunctions`, `ControlFunctions`, `IntegerFunctions`, `RealFunctions`, `ScalarValues`, `SequenceFunctions`, `TrigFunctions` |
| `Operators` | `ComplexFunctions`, `IntegerFunctions`, `RealFunctions`, `ScalarValues`, `TrigFunctions` |
| `Operations` | `ComplexFunctions`, `ControlFunctions`, `IntegerFunctions`, `ScalarValues`, `SequenceFunctions` |
| `Utility` | `ComplexFunctions`, `RealFunctions`, `ScalarValues` |

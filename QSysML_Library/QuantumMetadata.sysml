library package QuantumMetadata {
    private import QuantumSystemsBase ::*;
    private import Metaobjects::SemanticMetadata;
    metadata def <quantumSystem> QuantumSystemKeyword :> SemanticMetadata {
        :>> baseType = quantumSystems meta SysML::Usage;
    }
    metadata def <qudit> QuditKeyword :> SemanticMetadata {
        :>> baseType = qudits meta SysML::Usage;
    }
    metadata def <qubit> QubitKeyword :> SemanticMetadata {
        :>> baseType = qubits meta SysML::Usage;
    }
    metadata def <physicalQudit> PhysicalQuditKeyword :> SemanticMetadata {
        :>> baseType = physicalQudits meta SysML::Usage;
    }
    metadata def <physicalQubit> PhysicalQubit :> SemanticMetadata {
        :>> baseType = physicalQubits meta SysML::PartUsage;
    }
    metadata def <logicalQudit> LogicalQuditKeyword :> SemanticMetadata {
        :>> baseType = logicalQudits meta SysML::Usage;
    }
    metadata def <logicalQubit> LogicalQubitKeyword :> SemanticMetadata {
        :>> baseType = logicalQubits meta SysML::Usage;
    }
    metadata def <quantumState> QuantumStateKeyword :> SemanticMetadata {
        :>> baseType = quantumStates meta SysML::Usage;
    }
    metadata def <quantumOperator> QuantumOperatorKeyword :> SemanticMetadata {
        :>> baseType = quantumOperators meta SysML::Usage;
    }
    metadata def <quantumMeasurement> QuantumMeasurementKeyword :> SemanticMetadata {
        :>> baseType = quantumMeasurements meta SysML::Usage;
    }
}
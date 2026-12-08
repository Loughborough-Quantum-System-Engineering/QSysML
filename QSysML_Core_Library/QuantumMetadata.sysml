library package QuantumMetadata {
    private import QuantumUtilityCollection::*;
    private import Metaobjects::SemanticMetadata;
    metadata def <quantumSystem> QuantumSystemKeyword :> SemanticMetadata {
        :>> baseType = quantumSystems meta SysML::Usage;
    }
    metadata def <qudit> QuditKeyword :> SemanticMetadata {
        :>> baseType = qudits meta SysML::Usage;
    }
    metadata def <qubit> QubitKeyword :> SemanticMetadata {
        :>> baseType = qubit meta SysML::Usage;
    }
    metadata def <physicalQudit> PhysicalQuditKeyword :> SemanticMetadata {
        :>> baseType = physicalQudit meta SysML::Usage;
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

library package QMetadata {
    comment about QMetadata
    /* Keywords for the relations between the terms of the Ontology package.
     * Each keyword is a verb or a short relation word. The number after a
     * keyword is the entry of ISO/IEC 4879:2024 it comes from.
     * Named OntologyMetadata because the SysML library already has a
     * package named Metadata. */
    abstract metadata def Relation {
        :>> annotatedElement : SysML::Dependency;
    }
    metadata def <DeterminedBy> systemPropertiesDeterminedByQuantumPhysics :> Relation;
    metadata def <MathematicallyRepresents> MathematicallyRepresents :> Relation;
    metadata def <CombinationOf> Combines :> Relation;
    metadata def <SpansIn> SpansIn :> Relation;
    metadata def <PropertyOf> PropertyOf :> Relation;
    metadata def <ActsOn> ActOn :> Relation;
    metadata def <DeterminesEvolutionOf> DeterminesEvolutionOf :> Relation;
    metadata def <UnchangedByActionOf> LeftUnchangedByTheActionOf :> Relation;
    metadata def <ScalingFactorOf> ComplexScalingFactorOf :> Relation;
    metadata def <EncodedIn> EncodedIn :> Relation;
    metadata def <UsedToEncode> UsedToEncode :> Relation;
}

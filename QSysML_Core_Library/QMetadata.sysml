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
    metadata def <determined> systemPropertiesDeterminedByQuantumPhysics :> Relation;
    metadata def <describesStateOf> DescribesStateOf :> Relation;
    metadata def <representedIn> RepresentedIn :> Relation;
    metadata def <mathematicallyRepresents> MathematicallyRepresents :> Relation;
    metadata def <combines> Combines :> Relation;
    metadata def <memberOf> MemberOf :> Relation;
    metadata def <spans> Spans :> Relation;
    metadata def <propertyOf> PropertyOf :> Relation;
    metadata def <describedIn> stateCannotBeDescribedIndependently :> Relation;
    metadata def <actsOn> ActsOn :> Relation;
    metadata def <determinesEvolutionOf> DeterminesEvolutionOf :> Relation;
    metadata def <leftUnchangedBy> LeftUnchangedBy :> Relation;
    metadata def <correspondingTo> CorrespondingTo :> Relation;
    metadata def <spannedBy> SpannedBy :> Relation;
    metadata def <outputsPropertyOf> OutputsPropertyOf :> Relation;
    metadata def <characterises> Characterises :> Relation;
    metadata def <containedIn> ContainedIn :> Relation;
    metadata def <representsInformationIn> RepresentsInformationIn :> Relation;
    metadata def <usedToEncode> UsedToEncode :> Relation;
    metadata def <encodedIn> EncodedIn :> Relation;
    metadata def <definedRelativeTo> DefinedRelativeTo :> Relation;
}

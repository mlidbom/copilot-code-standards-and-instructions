# Re-home concepts before restructuring — truthful fnames and homes FIRST, wiring second

When untangling entangled architecture, the order of work decides whether it is possible at all. Attack the
wiring/mechanics first and you stall: the shared concepts have no truthful home to be split *into*, so every cut
re-creates the coupling somewhere else. Invert the order:

1. **Diagnose where fnames lie and concepts lack homes.** Scattered "shared" types in one party's namespace,
   asymmetric APIs (one party first-class, the other bolted on via casts), `InternalsVisibleTo` back-doors —
   these are the actual knot, not the wiring.
2. **Give shared concepts their truthful fnames and homes first**, even though it looks like "just renaming".
   Make asymmetric APIs symmetric. This step is small, mechanical, and verifiable.
3. **Then split the wiring.** After step 2 it usually stops being a design problem and becomes mechanics: the
   seam is the shape the code wants once the fnames stop lying.

This is [conceptual coherence and naming first](010-conceptual-coherence-and-naming.md) applied as an operational
*sequence*, not just a review lens.

Provenance and the full case study: see the .rationale.txt sidecar. (The "when given full delegation"
working mode that emerged from the same case lives in the collaboration rules — it is not a code standard.)

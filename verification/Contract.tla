---- MODULE Contract ----
\* sync: ff3bf6514a780e205aeec3e2ad244c8051595f36
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ff3bf65
\* anchor accepted: verification/model.k:5@ff3bf65
\* anchor post: verification/model.k:5@ff3bf65
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,5,7,8}
Observed == {4,5,7,8}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ff3bf65
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====

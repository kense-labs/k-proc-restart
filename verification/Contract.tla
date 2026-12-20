---- MODULE Contract ----
\* sync: 34e6a972f460087db0bfc35d9ed38f7eafa530b1
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@34e6a97
\* anchor accepted: verification/model.k:5@34e6a97
\* anchor post: verification/model.k:5@34e6a97
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,4,6,8,9,10,11,12,14,16,17,18,19,20,21,22,24}
Observed == {1,2,4,6,8,9,10,11,12,14,16,17,18,19,20,21,22,24}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@34e6a97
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

# Concurrency

Part of superpowers:swarm-development.

## Cap

The default cap is 3 agents at once. The hard maximum is 6. Only the user raises it above 3; `swarm-waves --cap 7` and `--cap 0` are rejected. Pass `--cap N` when the user chose a different number, and never dispatch more agents than a wave holds.

## Dispatch

Dispatch implementers in the background so several run at once. Dispatch all of a wave's implementers before waiting. Review each task as it finishes rather than after the whole wave.

## Waiting

Use SDD's "Waiting on dispatched subagents" rule: never poll with short timeouts, and never sit in one silent open-ended wait. Do local work (ledger, packaging the next review) while agents run; when idle wait in bounded stretches of five to ten minutes, and at each wait list your child agents so a silent or lost agent is noticed within minutes.

## Cost note to show the user first

Say it in plain words before starting, for example: "Swarm runs up to 3 agents at once. Each task still gets an implementer and a reviewer, so total cost is about the same as SDD or a bit more (agents × reviews, plus fix rounds), but finishes sooner. Reply to use plain SDD or change the cap."

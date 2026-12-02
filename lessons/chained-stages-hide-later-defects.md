# A chained live test hides its later stages: plant one defect at a time

**What happened:** Odyssey 9's `Part4.live` test runs six stages in a row on one player (vents briefing, two respawns,
ANVIL lost, doors after a jump, the Kie at the ending). Each stage needs the one before, so a failed stage SKIPs the
rest. Putting back the four files from before the fixes failed stage 1 and skipped the other five. That proved stage 1
can fail, and nothing about stages 2 to 6.

**Fix:** after the "old code fails" run, plant one small mutation at a time in the fixed code, each aimed at one stage:
for example `return nil` in place of a spawn point, or the line that brings the companion back removed. Run the test
once per mutation and check that the expected stage fails with a clear message. Then reload the real files and search
every script for the mutation marker (`MUTANT`) before the next test. Four mutations took about 8 minutes; each was
caught by its own stage.

**Rule:** a planted-defect check proves only the stages it reached. For chained tests, give every stage its own
mutation, run them one at a time, and write which stage caught which one in the ledger.
Related: [a-test-with-no-checks-is-a-skip](a-test-with-no-checks-is-a-skip.md), [test-place-from-files](test-place-from-files.md).

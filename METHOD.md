# Regulated Software: An Open Method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd.

A practical method for letting an AI coding assistant change real software without letting it grade its own work. It works with
whatever AI coding assistant you already use. The assistant writes code. Tests, policy checks and a separate reviewer decide
whether the code is accepted.

## The method

Work through the steps in order. A failed check sends the change back to the step that failed. The assistant never moves to
the next step on its own opinion that the work is finished.

## 1. Write the task card

Write one short request with an id, for example `TASK-22: an empty search returns an empty list, not an error`. Write the
acceptance test for it in words first: the input, the expected output and the file it lives in. Record who asked and when.

Accept when:

- the request has an id and one sentence of intent;
- the acceptance test is named and its expected output is written down;
- the files the assistant may change are listed. Anything else is out of scope.

## 2. Give the assistant the real source

Point the assistant at the files it will change and at the tests that already cover them. Tell it to read the code instead of
guessing its shape. Ask it to list the existing rules in the code it touches, with file and line, before it writes
anything new.

Accept when:

- the task card lists the files in scope;
- the assistant's first output is a list of existing rules with file:line sources, not a code change;
- a person has read that list and removed anything wrong.

## 3. Close the tools by default

The assistant starts with read access to the repository and no network. It may write only to its own working branch. Secrets
are not placed in its context. Each grant beyond that is written in a policy file with a timeout and a cap on calls per
turn. A check script fails any grant that has no limit.

Accept when:

- the policy file lists every grant, with a timeout and a call cap;
- the check script fails when a grant has no limit, and this failure has been seen once on purpose;
- the sandbox or container enforces the grants. The check script only reads the file.

## 4. Keep each change small

One logical change per run. A change larger than about 400 changed logic lines is split before review, by the author.
The author states in the change text what the assistant generated, from what input, and how it was tested.

Accept when:

- the change text names the task id, the files changed and the test that proves the change;
- the change is under the size limit, or was split and each part was tested.

## 5. Write the failing test first

Write the acceptance test and run it against the current code. It must fail, and the failure must be the fault the task
describes. Only then does the assistant write the fix.

Accept when:

- the test output from before the fix is saved in the task folder;
- the test fails for the stated reason, not for a syntax error or a missing import.

## 6. Run the checks the assistant cannot edit

Take the test definitions and the policy checks from the protected main branch, and run them against the candidate code.
The assistant may fix the code and run again. It may not edit a test or a policy check to make it pass. A change to a check is its own
task and needs its own review.

Accept when:

- every test passes, and the results are saved against the commit id;
- the test definitions and policy checks are the protected main branch versions, and the run log names the main branch commit they came from and the candidate commit they ran against;
- no test or check file changed in the same commit as the code it was meant to judge.

## 7. Independent review

A reviewer separate from the author reads the exact diff, the task card, the test results and the review criteria. If a
model wrote the code, a reviewer from a different model family is an extra safeguard, not proof of independence by
itself. The reviewer gives one verdict, SHIP or REVISE, with file:line findings. A REVISE goes back to step 4.

Accept when:

- the review file names the reviewer, the commit id and the verdict;
- every finding has a file:line and a status, FIXED or NOT FIXED, on re-review.

## 8. Human merge

A named person merges the exact reviewed commit. The merge record names the task id, the review verdict and the test
run. A chat message saying the work looks fine does not count.

## What each check proves and does not prove

- The failing-first test proves the test can catch the fault. It does not prove the test covers every case that matters.
- The passing test suite proves the code meets the tests that exist. It does not prove the tests are complete.
- The policy check proves the assistant stayed inside the grants it was given. It does not prove the grants were wise. Only
  the sandbox enforces them.
- The reviewer's SHIP proves a reader found no defect on the criteria given. It does not prove the code is safe in
  production.
- The human merge proves a named person accepted the commit. It does not prove that person read every line.

## Done means

Done means: the acceptance test was seen to fail first and now passes, every test definition and policy check, taken from the
protected branch, ran against the merged commit, an independent reviewer said SHIP on that commit, a named person merged it, and the task record links all
of these. Code that the assistant wrote quickly, and that nobody tested or reviewed, is not done.

## Files to keep in the repo

    tasks/          one task card per request id, with the failing test output saved
    policy/         the tool grants file, with timeouts and call caps
    tests/          tests, each naming its task id
    reviews/        one review file per commit, with verdict and findings
    merges/         one merge record per merged commit
    checks/         policy check scripts, covered by the code-owners rule

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the tests and reviews above. Where a part
supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those
records help you trace where inputs came from. They do not prove the code correct or the release compliant.

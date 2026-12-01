# Regulated delivery: an open method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd. No tool, vendor or subscription is needed.

A practical method for delivering software in regulated environments, written down so anyone can run it with the coding
AI assistant they already have. It is ordinary engineering discipline, kept in plain files.

## The chain

Every change carries one unbroken chain, and an auditor can walk it in either direction:

    request -> requirement -> specification section -> policy checks -> commit -> test results -> approval -> release

Every item has a stable id: REQ- (request), RQT- (requirement), SPEC § (section), POL- (policy), commit sha, TEST-, APR-
(approval) and the release version. Each record names the ids on both sides of it: a requirement names its request, a spec
section names its requirements and policies, a test names its spec section, each policy names the requirements and spec sections it
applies to, a policy or test result names the commit it ran on, an approval names the commit and the results it relied on, and a release names its approval. A small script can
walk the links both ways and fail on any gap. If a link is missing, the change does not ship.

## 1. Request

Write the change as one short business request with an id, for example `REQ-14: invoices over EUR 10,000 need two
approvers`. Record who asked for it and when.

## 2. Learn the existing rules

Before writing anything new, list the rules the current system already enforces. Read them from the code, the tests and
the written policies. Each recovered rule is a line in `rules.md` with its source (file:line or document section). A named
person accepts or rejects each recovered rule. Unaccepted rules are questions, not facts.

## 3. Specify

Write `spec.md` in numbered sections. Each section names the requirement ids (RQT-) it serves and the policy ids (POL-) it must meet. Each
section ends with acceptance criteria that a test can check. "Two approvers above EUR 10,000; the requester cannot be
either approver" is checkable. "Secure approvals" is not.

## 4. Policies as checks

Each policy is a script with an id that exits 0 (pass) or non-zero (fail), run on every build. Write down what each check
proves and what it does not; the rest needs other evidence (configuration review, runtime logs, a person's sign-off):

- data residency: no deploy target outside the allowed regions (this alone does not prove where backups, logs or
  subprocessors keep data);
- four-eyes rules from the spec, tested in code and also checked in the runtime approval logs;
- approved technologies and licences, read from a dependency list such as an SBOM (a list shows what is declared; a
  person still confirms the licence terms);
- security scan and accessibility checks.

A failing policy check stops the release. The assistant may fix the code and re-run; it may not edit the check to make it
pass. Enforce this in the platform, not by trust: the checks live in a folder covered by a code-owners rule and branch
protection, so a change to it cannot merge without approval from a named check owner, and the release pipeline runs the
checks from the protected main branch, never from the change being released. A change to a check is its own request, reviewed and approved like any other
change, by someone other than the person whose release it would unblock.

## 5. Build and test

The assistant, or a developer, builds against the spec. Every acceptance criterion has at least one test, and every test
names the spec section it proves. Write the failing test first, so you have seen it catch the fault.

## 6. Independent review

A reviewer separate from the producer reads the exact diff with the spec, the test results and written review criteria.
If a model produced the code, a person or a model from a different family can review it; a different model family is an
extra safeguard, not proof of independence by itself. The reviewer gives one verdict, SHIP or REVISE, with file:line findings.

## 7. Approval

A named person approves the exact commit, with the reason and the evidence attached. Approval is a record, not a chat
message.

## 8. Release and evidence

Release the approved commit only. Keep one evidence file per release: request and requirement ids, spec sections, policy ids, commit, check results,
review verdict, approver and time. Store it in tamper-evident, access-controlled storage with retention set to what your regulator requires (for example
object storage with a retention lock, with a hash of each file recorded in the release). A file in Git alone is not
write-once, because history can be rewritten.

## 9. Operate

Build checks prove the release, not the running system. In production, add the checks that fit it: configuration read
back from the live environment, monitoring and alerts, runtime approval logs and access reviews. A drift from policy
opens a new request, which goes through the same chain.

## Running AI assistants safely

The same discipline applies to the assistants doing the work.

- **Phase gates.** Work moves through five phases: specify; write the logic in plain steps; choose the components;
  build in small steps; finish. Each phase has a written list of the evidence it needs. For example, the logic step
  names its failure paths, its retries and the conditions that must always hold (such as "a balance never goes
  below zero"), and the components step names each part's owner, its trust boundaries and how to roll it back. A
  missing item blocks the next phase. Write the gate's result in one transaction, or to a new file that replaces the
  old one only when complete, so a failed gate leaves no partial record; test this by failing a gate on purpose.
- **Tools closed by default.** An assistant starts with no network, no shell and no file writes, enforced outside the
  assistant by its sandbox or container and the operating system's permissions. Each grant is listed in a policy file,
  with a timeout, a cap on calls per turn and an audit log. A script reads the policy and fails on grants with no
  limit (any host, any path, any command), missing timeouts, unpinned dependencies or secrets in plain text. The
  script checks the file; only the sandbox enforces it.
- **Separate verifier keys.** Test and review results are signed by a verifier whose private key lives outside the
  assistant's reach. The assistant holds only the public keys. A result without a valid signature does not count. Keep old
  public keys while past evidence still names them. A valid signature shows that the result has not changed since
  it was signed and that whoever signed held that private key. It shows who signed only as far as you trust the
  record binding the key to a person or system. It does not show the tests were right or the reviewer independent,
  which steps 5 and 6 cover.
- **Receipts.** Each step writes a receipt that includes the hash of the one before it. Anyone holding the chain can
  rewrite it and recompute every hash, so a chain alone proves nothing. It shows a change only to someone who
  compares it with a copy of the final hash kept by another system and recorded before the change; it cannot show
  whether a receipt was true when written.
- **Learning from past runs.** Store what worked and what failed, with the task it came from. The next run may
  read it. Stored lessons are hints, never evidence: every new change still passes every gate.
- **Work across organisations.** An assistant from another team starts untrusted. It proves its identity with a key
  that the other organisation has bound to its name through a channel you already trust (a signed certificate or a
  key exchanged under contract), never a shared secret. Share only what your agreement and the law allow, and also
  filter personal data from every outgoing message. Trust is earned slowly from a record of good work and withdrawn
  at once.

## Done means

A change is done when every acceptance criterion has a passing test, every policy check passes, an independent reviewer
said SHIP, a named person approved that exact commit, and the evidence file is stored as step 8 says. Code that was merely written fast is not done.

## Files to keep in the repo

    requests.md     one line per request id
    rules.md        recovered rules, source, accepted by
    spec.md         numbered sections with acceptance criteria
    requirements.md one line per RQT- id, naming its REQ-
    tests/          tests, each naming its TEST- id and spec section
    approvals/      one APR- record per approval, naming commit and results
    policies/       one check script per policy
    evidence/       one file per release, also copied to locked storage (see step 8)

## Using Pauhu with this method

AI assistants write better code when they work from the real source instead of guessing. Pauhu is a modular AI system
whose parts fit this method. Where a part supports it, an answer names the publisher's source with a citation,
its version date and the time it was retrieved, runs on your device, and comes with a receipt. Those records help
you trace where the rules in step 2, the policy inputs in step 4 and the evidence file in step 8 came from; they do
not prove the rules right or the release compliant. Developers connect over MCP with a free developer key; see the
[Pauhu docs](https://pauhu.github.io/).

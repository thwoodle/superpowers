---
name: auto-updating-skills
description: Use when finishing a task after applying one or more skills, especially if the user gave corrective feedback, a skill caused confusion, or the work revealed a repeatable workflow that should become a skill or a skill update
---

# Auto Updating Skills

Use this skill at the end of a turn when skill usage produced useful feedback, exposed a gap, or revealed a reusable workflow.

## Required outcome

Do not stop at noticing the gap. If a skill should be improved, edit it in the same turn. If a new repeatable workflow emerged, create a new skill in the same turn.

## When to use

- The user corrected how a skill was applied
- A skill led you to the wrong repo, wrong dependency, wrong verification, or wrong workflow
- You had to discover a repeatable sequence that future turns should follow
- You found an important "what not to do" rule during debugging or delivery
- A task required ad hoc process guidance that would help in future tasks

## End-of-turn checklist

1. List which skills were used or should have been used.
2. Identify concrete feedback from the user:
   - corrections
   - frustration points
   - missing instructions
   - ambiguous trigger conditions
3. Identify concrete mistakes or near-misses:
   - wrong repo
   - wrong branch/base
   - wrong dependency owner
   - wrong verification method
   - wrong push/remote assumptions
4. Convert those into skill changes:
   - improve trigger conditions
   - add required workflow steps
   - add "what not to do"
   - add validation or safety checks
5. Decide whether this belongs in:
   - an existing skill update
   - a new skill
   - both
6. Make the edit immediately when warranted.

## What to add

- Trigger conditions that would have caught the situation earlier
- Small required workflows that prevent the same mistake
- "What not to do" bullets for common bad paths
- Repo- or domain-specific ownership rules when they are stable and reusable
- Verification commands when they are necessary to prove success

## What not to do

- Do not wait for a later cleanup pass if the lesson is already clear
- Do not create a skill for a one-off fact with no reusable workflow
- Do not write a vague skill like "be careful with dependencies"
- Do not duplicate a skill when a focused update to an existing one is enough
- Do not add long narrative history; write the rule or workflow directly

## Decision rule

Update an existing skill when:
- the task fits an existing skill but that skill missed an important rule

Create a new skill when:
- the workflow is repeatable
- the lesson is not captured by existing skills
- future tasks would plausibly benefit from the same guidance

## Good outputs

- add a missing repo-selection step to a dependency skill
- add a "do not bump framework version when the owner is another repo" rule
- create a repo-specific dependency-chain skill after a cross-repo versioning task
- add a "verify origin before push" rule after a clean-clone workflow

## Final check

Before ending the turn, ask:
- Did user feedback change how this process should work next time?
- Did I learn a reusable workflow?
- Is there now a clearer skill than the one I started with?

If yes, edit or create the skill before finishing.

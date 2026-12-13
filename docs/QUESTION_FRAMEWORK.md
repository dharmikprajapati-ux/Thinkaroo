# Reusable content contracts

Each record has an ID, revision, locale, skill references, authorship, rights status, review status and reviewer. Freeze approved versions.

| Record | Required fields |
|---|---|
| Lesson | Objective, prerequisite, worked model, narration transcript, guided family, hint order, independent check, exit rule, accessible alternative |
| Family | Story slots, bounded variables, constraints, model, allowed operation, response type, distractor rules, hint IDs, explanation, print layout, tests |
| Instance | Family revision, seed, actual values, context, option order, model description, expected response and worked key |
| Blueprint | Purpose, skill quotas, formats, difficulty bounds, exclusions, item count and scoring policy |

## Example lesson and family

Objective is to find what remains. Check counting to 10. Show 6 shells, put 2 away, count 4. Narrate each action. Guide with ducks, then ask for an independent response with a different model. On success move to mixed practice. Otherwise offer another worked example.

For the duck choice family choose integer start from 3 to 10 and removed from 1 to start minus 1. Exclude equal halves so “removed” differs from “left.” Use singular forms for one. Render start counters with a separate removal action. Spoken description gives the same quantities without the result. Score by exact integer equality to start minus removed. Choices include start (possibly overlooked change) and removed (possibly answered the wrong quantity). Shuffle reproducibly. For 8 and 3 the key is 8 − 3 = 5. Allow equal halves in numeric entry.

Use only allowlisted operations and validated data. Reject executable expressions, missing labels, out-of-range values, duplicate choices and impossible quotas. Enumerate all legal pairs, check reverse addition, boundary cases and invalid inputs. Verify stable replay, audio equivalence, no answer in alternate text and identical paper/key numbering. Educator checks language, representations, plausible errors and fairness before publication. AI may draft batches from fictional material. Cache approved outputs and never generate during practice.

## Implemented number substitution

Use lib/questions.dart for reviewed wording and arithmetic constraints. Six draft templates share addition and subtraction rules. Each supports 40 ordered pairs within 10. Generate three stories per mode per round. Reuse a template for numerical fluency. Add a new one only when the language, representation or mathematical reasoning changes. A different number pair alone is insufficient evidence of transfer.

Try again advances one mode. After 40 rounds label repeats as review. Store only actual session snapshots with family revision and option order. No prewritten bank or model calls. The templates remain pending educator review.

## Star Sprint facts within 10
Enumerate ordered operands from 0 through 10. Allow addition when the sum is at most 10 and subtraction when the first operand is at least the second. Compute the result, then hide one term. This yields 66 pairs per operation and 396 prompts across three blank positions. Draw without replacement within each operation using a seeded shuffle. Each five facts hide the first operand once, second once and result three times. Mixed sets draw five of each operation. Filter nearby values and visible terms for two distinct wrong choices within range. Never award points for an expired or wrong response.

# program.md: autoresearch for the Apeiron skills

Same loop as the agency lab: fixed scenarios, tasks and rubrics; only `skills/apeiron-*` change between runs. The first run is the unmodified baseline; each experiment is one change, committed, re-run on its stage, and kept only if the score improves, or holds (within one check) while output length or run time drops by 20 percent or more. Discarded experiments are reverted with `git revert`: this repo has other uncommitted work, so never use `git reset --hard` or `git checkout .` here.

Scenarios use the real `subscription-instance` schema (v1) with an invented feature, scheduled tier changes. The rubrics follow the powervetra conventions and the Apeiron rules (every field traceable to a consumer).

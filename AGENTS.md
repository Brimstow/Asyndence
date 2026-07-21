# AGENTS.md

## Project: Asyndence (Ultradian Focus Timer)

Cross-platform Flutter focus timer with biometric HRV tracking, adaptive breathing exercises, and ambient soundscapes. MIT-licensed client app with an open-core model (hosted backend is separate).

---

## Core Principles

1. **Dependencies point inward.** Domain logic never imports infrastructure, UI, or framework code.
2. **Favor composition over inheritance.** Prefer interfaces + implementations over deep class hierarchies.
3. **Optimize for change, not for reuse.** Code that's easy to delete is better than code that's easy to reuse.
4. **Name things by what they do, not how they're implemented.** `BiometricProvider`, not `SynheartWearWrapper`.
5. **One module, one reason to change.** If a module has two reasons to change, it's two modules.
6. **No machine co-author attribution.** Do not add `Co-authored-by` bot lines to git commits.

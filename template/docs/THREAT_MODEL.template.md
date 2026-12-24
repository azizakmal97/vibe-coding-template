# What [project] must protect

> One page. Read before touching logins, money, personal data, uploads or anything public. It stops two mistakes:
> missing a real danger, and piling on protection nobody needs. Copy to `docs/THREAT_MODEL.md`, fill it from the
> code, and mark a guess "(guess)". Never write a secret, or an open hole that is not fixed yet, in a public repo.

**What is worth protecting:** [the data, money, accounts or keys, worst loss first]

**Who can reach it:** [only this computer / signed-in family / anyone on the internet]

**What we defend against:**

| Danger | What stops it today | Where |
|---|---|---|
| [e.g. one user reads another's data] | [the check] | [file] |

**What we accept, on purpose:** [risks not worth the work at this size, and what would change that]

**Never weaken without the owner's yes:** [the few checks that hold everything up]

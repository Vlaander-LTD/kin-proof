# Security policy

This is Vlaander's vulnerability disclosure policy, the same one published at
https://www.vlaander.com/trust/#disclosure.

Contact: [sales@vlaander.com](mailto:sales@vlaander.com)

### Scope

- The website www.vlaander.com and the API at api.vlaander.com.
- The public files of Vlaander's proof repositories (tests, benchmark harness, workflows), once they are published.
- The source code of an engine, if you are a licensee or have found an issue in a published evaluation build.

### How to report

- Email the contact above with the subject line "Security", or, once a proof repository is public, use GitHub's private vulnerability reporting on that repository (Security tab, "Report a vulnerability").
- Include what you found, where, how to reproduce it, and the impact you expect. Do not include anyone else's personal data.
- Please do not open a public issue or pull request for a vulnerability.

### What we do

- We acknowledge a report within one business day.
- We tell you whether we can reproduce it, and agree a fix and a disclosure date with you before anything is published.
- Fixed and open findings are listed in the engine's open findings, with the date.

### Recognition

Recognition only: with your permission we credit you by name in the open findings and the release notes. Vlaander does not pay bounties.

### Please

- Test only against your own accounts and data, or a local copy.
- Do not degrade the service for others (no denial-of-service or load testing against vlaander.com).
- Stop and report as soon as you reach data that is not yours.

The engine's known, open findings are in [`OPEN-FINDINGS.md`](OPEN-FINDINGS.md).

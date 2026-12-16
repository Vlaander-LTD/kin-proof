# Evaluation image

`ghcr.io/vlaander-ltd/kin-eval:<version>` is built by
`.github/workflows/release.yml` from the sealed source, inside CI, and pushed with a provenance
attestation and an SPDX SBOM attestation. Only the image is published, never the source or the build log.

Limits of every evaluation build:

- **Expiry:** it stops working 30 days after it was built (label `com.vlaander.eval.expires`, Unix time).
- **Cap:** Not yet set for KIN; it is defined, with the 30-day expiry, before the first release (decision D4).
- **Symbols:** stripped.
- **Use:** evaluation only. It is not licensed for production; a licence is at https://www.vlaander.com/products/kin/.

```bash
gh attestation verify oci://ghcr.io/vlaander-ltd/kin-eval:<version> -R Vlaander-LTD/kin-proof
docker run --rm ghcr.io/vlaander-ltd/kin-eval:<version> ./acceptance/run.sh
```

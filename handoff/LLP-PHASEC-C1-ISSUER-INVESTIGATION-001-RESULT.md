# LLP-PHASEC-C1-ISSUER-INVESTIGATION-001-RESULT

**Status:** PARTIAL  
**Decision:** C1-B remains BLOCKED. No candidate has yet met the full PROVEN standard.  
**Research mode:** Public-source inspection only. No local execution, image pull, install, service/API/token request, or environment change.

## Summary for Lucas

PowerSync Service v1.32.2 does not expose a general expected-issuer setting in its self-hosted client-auth schema, and its generic JWT verifier does not enforce an expected issuer.  
The issuer-related behavior found is Supabase-specific diagnostic logic, not exact issuer equality for the approved RS256/JWKS setup.  
The local image's exact digest has not been mapped to an immutable source commit, so the finding is not yet a complete provenance-backed conclusion about that exact image.  
Keep C1-B blocked; do not weaken issuer validation or substitute API-side validation.

## 1. Exact running image provenance

C1-A recorded the running PowerSync image as:

- Image tag: \`journeyapps/powersync-service:1.32.2-next\`
- Image ID / repository digest: \`sha256:bcbc01cd44edf7ad431a0b765266d4f664fe8140034a7254f8a58c085e9f2141\`

The official PowerSync v1.32.2 release page says the release is published to Docker Hub and that new versions are released through the \`next\` channel before promotion to \`stable\`:
- https://releases.powersync.com/announcements/powersync-service

The GitHub release for source tag \`v1.32.2\` identifies release commit:
- \`236d5215de1ceab73ef97af33c0d051b6df40010\`
- https://github.com/powersync-ja/powersync-service/commit/236d5215de1ceab73ef97af33c0d051b6df40010

**Provenance classification: UNRESOLVED.** The release/tag and local image tag are semantically consistent with v1.32.2, but no public OCI provenance/attestation or registry record was found that directly binds the exact local digest above to that source commit. Do not claim an exact digest-to-commit match.

## 2. Candidate versions/configurations investigated

### Candidate A — PowerSync Service v1.32.2

- Immutable source tag: \`v1.32.2\`
- Release commit: \`236d5215de1ceab73ef97af33c0d051b6df40010\`
- Source repository: https://github.com/powersync-ja/powersync-service

This is the closest version-pinned candidate corresponding to the deployed semantic version. The source tag was inspected directly.

### Current official self-hosted documentation

The current self-hosted configuration reference lists client-auth fields for \`jwks_uri\`, \`jwks\`, and \`audience\`; it does not document a general issuer field:
- https://docs.powersync.com/configuration/powersync-service/self-hosted-instances

The current authentication overview describes JWT client authentication but does not provide a generic issuer setting:
- https://docs.powersync.com/configuration/auth/overview

Current-main source snapshot \`934685d69037b0233620a1c1897692a94daa6006\` was also inspected for the config schema and remains consistent with the absence of a general issuer field. This moving/current snapshot is supporting evidence only, not a substitute for release-pinned evidence.

## 3. Exact issuer-validation behavior and code path

### v1.32.2 generic verifier

In \`packages/service-core/src/auth/KeyStore.ts\`, \`verifyJwt()\` calls the internal verifier with:

- 60-second clock tolerance;
- the service's supported-algorithm list;
- required claims \`sub\`, \`iat\`, and \`exp\`.

It then checks the configured/default audience and enforces the maximum token lifetime. \`verifyInternal()\` calls \`jose.jwtVerify()\` with those options. It does **not** pass an expected issuer or perform an exact \`iss\` comparison.

Version-pinned source:
- https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/src/auth/KeyStore.ts#L69-L144

### v1.32.2 self-hosted config schema

The \`client_auth\` schema includes:

- \`jwks_uri\`;
- \`jwks\`;
- \`supabase\`;
- \`supabase_jwt_secret\`;
- \`audience\`.

There is no generic \`issuer\` field in this schema.

Version-pinned source:
- https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/types/src/config/PowerSyncConfig.ts#L317-L352

### Supabase-specific issuer-related behavior

The Supabase diagnostic path derives a Supabase project ID and checks whether the token issuer string includes that project ID. This is a provider-specific substring/project-ID check, not exact issuer equality against an independently configured arbitrary issuer.

The relevant implementation is in \`debugKeyNotFound\`:
- https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/src/auth/utils.ts#L162-L218

The version-pinned test is named \`Supabase project ID mismatch\` and is inside the \`debugKeyNotFound\` test suite:
- https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/test/src/auth.test.ts#L778-L807

This test does not prove a generic expected-issuer policy for arbitrary RS256/JWKS keys.

## 4. Exact supported configuration/schema field

**None found** for a general expected issuer in v1.32.2.

The schema supports remote/static JWKS and audience configuration. The current official self-hosted documentation describes those same mechanisms. An unrecognized extra YAML field or a generic JOSE library capability is not evidence that PowerSync consumes or enforces that field.

## 5. Version-pinned tests and wrong-issuer rejection

The v1.32.2 generic \`KeyStore basics\` test creates a token with issuer \`tester\`, accepts it when its signature and audience are valid, and tests audience mismatch, missing subject, maximum lifetime, and expiration:
- https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/test/src/auth.test.ts#L104-L175

There is no corresponding generic test proving that a correctly signed, correctly keyed, correctly audience-scoped token is rejected solely because its \`iss\` is wrong.

The Supabase project-ID mismatch test covers a separate diagnostic path and does not meet the approved exact-issuer test requirement.

**Result:** no version-pinned wrong-issuer rejection test found for the generic self-hosted RS256/JWKS configuration.

## 6. RS256/JWKS/audience/expiry compatibility

v1.32.2 supports the required building blocks other than issuer enforcement:

- RSA JWKs explicitly allow \`RS256\`.
- The generic supported-algorithm list includes \`RS256\`.
- The verifier selects a key from the configured key collector and verifies the JWT signature.
- The verifier requires \`sub\`, \`iat\`, and \`exp\`.
- The verifier checks the configured audience and maximum token lifetime.
- The verifier delegates standard JWT temporal verification to \`jose.jwtVerify()\`, with 60 seconds of clock tolerance.

Version-pinned sources:
- RSA/JWK algorithm definitions: https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/src/auth/KeySpec.ts#L1-L20
- Key selection and algorithm matching: https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/src/auth/KeySpec.ts#L57-L84
- JWT verification and audience/lifetime checks: https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/service-core/src/auth/KeyStore.ts#L69-L144
- Configured JWKS and audience schema: https://github.com/powersync-ja/powersync-service/blob/v1.32.2/packages/types/src/config/PowerSyncConfig.ts#L317-L352

These controls do not compensate for the missing expected-issuer check.

## 7. Vendor support/documentation status

- The official self-hosted config reference documents JWKS and audience, not a general issuer field.
- The official auth overview does not document a generic issuer setting.
- The examined release's schema has no general issuer field.
- No vendor-supported exact-issuer configuration or generic wrong-issuer rejection test was identified in the examined evidence.

This is a bounded research finding, not a claim that PowerSync can never add the feature. Vendor confirmation remains a possible next research step.

## 8. Compatibility and operational risks (analysis only)

- Adding an undocumented \`issuer\` key to the YAML would not be a valid solution: the examined schema does not define it, and the verifier does not consume it.
- Enabling Supabase mode is not an acceptable substitute. The approved issuer is \`https://llp-eval.local/issuer\`, not a Supabase project issuer, and the project-ID diagnostic check is not exact arbitrary issuer validation.
- API-side issuer validation alone remains insufficient because the PowerSync Service itself must reject wrong-issuer client tokens.
- Changing PowerSync versions without a version-pinned schema, implementation, and wrong-issuer test would be speculative.
- The local image digest is not yet tied to the inspected source commit. An upgrade/downgrade proposal must first establish exact image provenance and verify compatibility with the existing PostgreSQL source, storage DB, and Sync Streams setup.

No version change, image pull, install, or configuration change is proposed or authorized.

## 9. Recommendation / no-go

**NO-GO for C1-B on the currently evidenced PowerSync v1.32.2 behavior.**

Do not implement the API/JWKS/token portion on the assumption that the PowerSync-side issuer requirement can be satisfied later. Do not weaken the issuer requirement, accept arbitrary issuers, or replace PowerSync-side enforcement with API-only validation.

Continue only with public-source/vendor investigation for a supported PowerSync release/configuration that has:
1. an explicit expected issuer setting accepted by its self-hosted schema;
2. exact issuer validation in the client JWT verification path;
3. a version-pinned test rejecting a wrong-issuer token with otherwise valid signature, key, and audience;
4. retained RS256/JWKS/audience/expiry validation;
5. immutable image/source provenance.

If no such supported version exists, return to Lucas for an architecture decision. No workaround is approved.

## 10. Evidence identifiers

- PowerSync v1.32.2 release commit: \`236d5215de1ceab73ef97af33c0d051b6df40010\`
- \`PowerSyncConfig.ts\` blob: \`abe3b29bd924819c28089672e69a07f09f49ebe6\`
- \`KeyStore.ts\` blob: \`68167334f3abbe17c31f792610357efb2a931960\`
- \`KeySpec.ts\` blob: \`84ce6ee1035fa4eb634764faa5ec020768e63ac9\`
- \`auth.test.ts\` blob: \`b60c11b9b1beeaf285fd448917663424cfd6919d\`
- \`utils.ts\` blob: \`7f9b66162f7c0c74f2d1fea7320b89c23e60474c\`
- Current source snapshot previously observed: \`934685d69037b0233620a1c1897692a94daa6006\`
- Official release page: https://releases.powersync.com/announcements/powersync-service
- Official self-hosted config: https://docs.powersync.com/configuration/powersync-service/self-hosted-instances
- Official auth overview: https://docs.powersync.com/configuration/auth/overview

## 11. Safety / execution confirmation

- Public documentation and GitHub source only.
- No local execution.
- No Docker image pull, build, or container operation.
- No package install or download to the local environment.
- No request to the running API, JWKS endpoint, token endpoint, or PowerSync service.
- No token minted and no SDK \`connect()\`.
- No repository implementation, config, key, database, or environment changes.
- No Claude task is required for this investigation.

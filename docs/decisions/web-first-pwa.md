# Web-First PWA as the Initial Target Platform

Decision ID: LLP-DEC-010
Status: Approved
Date: 22/12/2026
Resolves: OQ-004

## Decision

The initial product target is a web-first, installable Progressive Web App (PWA).

Native application distribution is deferred until a concrete product requirement justifies it. The architecture should avoid unnecessary barriers to a later native client, but must not build or maintain a native wrapper pre-emptively.

## Scope and boundaries

- The initial client is delivered through supported desktop and mobile browsers as a responsive web application/PWA.
- Offline study remains a core requirement under [LLP-DEC-003](local-first-synchronization.md) and the [offline-first requirements](../architecture/offline-first-requirements.md).
- This decision selects the initial platform category only. It does not select React, TypeScript, Vite, a UI library, a database, a sync provider, an identity provider, hosting provider or deployment service.
- Native app distribution, Capacitor, React Native, Flutter and native-only capabilities are deferred unless a concrete requirement is identified and approved.
- Browser support, accessibility conformance, offline storage durability and target-device compatibility must be specified and tested during subsequent design.
- The decision does not authorize implementation, deployment, CI, PR or merge.

## Rationale

A web-first PWA provides one initial delivery surface across desktop and mobile browsers, avoids app-store release and signing work before it is justified, and provides a conventional semantic web platform for accessibility. It is consistent with the approved local-first learning direction, subject to explicit validation of browser storage and service-worker constraints.

## Consequences

- OQ-004 is resolved.
- OQ-002 technology selection proceeds on a web/PWA-first assumption.
- The technology evaluation must include offline persistence, storage quotas/eviction, service-worker lifecycle, reconnect behavior and browser compatibility.
- V0-002B must preserve a clean domain boundary so a future native client remains possible without making native support part of V0.

## Alternatives considered

- Native mobile first: deferred because no concrete V0 requirement currently justifies app-store distribution and native build/release overhead.
- Web plus a native wrapper from the start: deferred because it adds platform/plugin maintenance before a native capability or distribution need is established.
- Separate native and web clients: deferred due to duplicated UI and release surface without an established requirement.

## Approval

Approved by Lucas on 22/12/2026. Native app distribution is explicitly deferred until a concrete requirement justifies it.

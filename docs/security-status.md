# Security status

Action needed: 13 High or Critical finding(s) with a fix available against the current release.

Release `12.0.2-2`, published as `ghcr.io/jaturu/glpi:12.0.2-2` and `ghcr.io/jaturu/glpi:latest`.
Manifest list `sha256:1dd05705529e6e3861d8feb4531fd1b7d7b36cb713f0322fe34b9f6f9384605c`.
Re-scanned 2026-12-07 21:57 UTC against a vulnerability database built 2026-12-07 06:29 UTC.

This page is regenerated on a schedule from the CycloneDX SBOM attached to the published image, so it reflects what the scanners know now rather than what they knew at build time. It is generated output and is not signed. The per-release pages under Releases are the build-time snapshots and do not change. Counts are of distinct vulnerabilities: one reported by both scanners, or on several platforms, is counted once, at the higher severity either scanner gives.

## linux-amd64

Image digest: `sha256:47d66bffe24ce6d3cc4cae2b8cfdf5eb0364075d70f75711b9eace7afa8657df`

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-107493 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.9-r2 |
| CVE-2026-107494 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-11979 | High | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-121482 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-124709 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.9-r2 |
| CVE-2026-133761 | High | symfony/serializer v7.4.23 | 5.4.0, 5.4.57, 6.1.0, 6.4.51, 7.3.0, 8.1.12, 5.2.0, 6.2.0, 6.3.0, 7.1.0, 3.0.0, 4.0.0, 5.0.0, 5.1.0, 5.3.0, 7.2.0, 7.4.0, 7.4.24, 6.4.0, 8.1.0 |
| CVE-2026-140044 | High | busybox 1.37.0-r31, busybox-binsh 1.37.0-r31, ssl_client 1.37.0-r31 | 1.37.0-r32 |
| CVE-2026-84786 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-86138 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86139 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86140 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86142 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86143 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2025-60876 | Medium | busybox 1.37.0-r31, busybox-binsh 1.37.0-r31, ssl_client 1.37.0-r31 | No fix available |
| CVE-2026-0990 | Medium | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-133752 | Medium | symfony/serializer v7.4.23 | 6.3.0, 6.4.51, 7.1.0, 7.4.0, 8.1.12, 5.4.0, 5.4.57, 6.2.0, 6.4.0, 7.2.0, 7.3.0, 5.2.0, 5.3.0, 8.1.0, 6.1.0, 7.4.24 |
| CVE-2026-1757 | Medium | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-35190 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | No fix available |
| CVE-2026-84785 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-86137 | Medium | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-95690 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | No fix available |
| CVE-2026-0989 | Low | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-0992 | Low | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86141 | Low | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-120666 | Unknown | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-133743 | Unknown | symfony/http-kernel v7.4.23 | 5.3.0, 5.4.0, 6.4.0, 6.4.51, 7.4.24, 5.4.57, 6.2.0, 7.2.0, 7.3.0, 8.1.0, 4.0.0, 6.1.0, 6.3.0, 3.0.0, 5.0.0, 7.1.0, 7.4.0, 8.1.12, 5.1.0, 5.2.0 |
| CVE-2026-133745 | Unknown | symfony/framework-bundle v7.4.23 | 6.4.51, 7.2.0, 7.3.0, 7.4.0, 7.4.24, 8.1.0, 8.1.12, 5.4.57 |
| CVE-2026-133746 | Unknown | symfony/routing v7.4.23 | 4.0.0, 5.0.0, 5.1.0, 5.2.0, 7.4.24, 8.1.0, 5.4.0, 6.2.0, 6.4.0, 7.4.0, 5.3.0, 6.1.0, 6.3.0, 6.4.51, 3.0.0, 5.4.57, 7.1.0, 7.2.0, 7.3.0, 8.1.12 |
| CVE-2026-133747 | Unknown | symfony/framework-bundle v7.4.23 | 8.1.0, 8.1.12, 7.4.24 |
| CVE-2026-133750 | Unknown | symfony/http-client v7.4.23 | 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133751 | Unknown | symfony/mailer v7.4.22 | 8.1.0, 8.1.12, 7.4.0, 7.4.24 |
| CVE-2026-133754 | Unknown | symfony/routing v7.4.23 | 4.0.0, 5.0.0, 5.2.0, 5.4.57, 6.3.0, 7.3.0, 7.4.24, 5.4.0, 6.1.0, 7.1.0, 7.4.0, 3.0.0, 5.3.0, 6.4.0, 7.2.0, 8.1.0, 8.1.12, 5.1.0, 6.2.0, 6.4.51 |
| CVE-2026-133755 | Unknown | symfony/mailer v7.4.22 | 7.4.24, 8.1.0, 8.1.12, 7.4.0 |
| CVE-2026-133756 | Unknown | symfony/html-sanitizer v7.4.23 | 7.1.0, 7.4.0, 7.4.24, 8.1.0, 6.2.0, 7.2.0, 7.3.0, 8.1.12, 6.3.0, 6.4.0, 6.4.51 |
| CVE-2026-133757 | Unknown | symfony/http-client v7.4.23 | 5.4.57, 6.4.51, 7.2.0, 7.3.0, 7.4.0, 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133758 | Unknown | symfony/http-client v7.4.23 | 7.4.24, 8.1.0, 8.1.12, 5.4.57, 6.4.51, 7.2.0, 7.3.0, 7.4.0 |
| CVE-2026-133762 | Unknown | symfony/framework-bundle v7.4.23 | 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133763 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133764 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133765 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133766 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133767 | Unknown | twig/twig v3.30.0 | 3.0.0, 3.31.1, 2.0.0 |
| CVE-2026-133768 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133770 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133771 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.0 |
| CVE-2026-133772 | Unknown | twig/twig v3.30.0 | 3.31.0 |
| CVE-2026-133773 | Unknown | twig/markdown-extra v3.28.0 | 3.0.0, 3.31.1 |
| CVE-2026-134792 | Unknown | symfony/http-client v7.4.23 | 5.1.0, 5.3.0, 5.4.0, 6.2.0, 6.4.0, 6.1.0, 6.3.0, 7.2.0, 7.4.0, 5.4.57, 7.3.0, 7.4.24, 8.1.12, 5.0.0, 5.2.0, 6.4.51, 7.1.0, 8.1.0 |

## linux-arm64

Image digest: `sha256:205f2f301c6c000f3f9e65b53c11f3789231c08c9245d957a64e8ed79e96b4e4`

| CVE | Severity | Packages | Fixed in |
|---|---|---|---|
| CVE-2026-107493 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.9-r2 |
| CVE-2026-107494 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-11979 | High | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-121482 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-124709 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.9-r2 |
| CVE-2026-133761 | High | symfony/serializer v7.4.23 | 5.4.0, 5.4.57, 6.1.0, 6.4.51, 7.3.0, 8.1.12, 5.2.0, 6.2.0, 6.3.0, 7.1.0, 3.0.0, 4.0.0, 5.0.0, 5.1.0, 5.3.0, 7.2.0, 7.4.0, 7.4.24, 6.4.0, 8.1.0 |
| CVE-2026-140044 | High | busybox 1.37.0-r31, busybox-binsh 1.37.0-r31, ssl_client 1.37.0-r31 | 1.37.0-r32 |
| CVE-2026-84786 | High | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-86138 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86139 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86140 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86142 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86143 | High | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2025-60876 | Medium | busybox 1.37.0-r31, busybox-binsh 1.37.0-r31, ssl_client 1.37.0-r31 | No fix available |
| CVE-2026-0990 | Medium | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-133752 | Medium | symfony/serializer v7.4.23 | 6.3.0, 6.4.51, 7.1.0, 7.4.0, 8.1.12, 5.4.0, 5.4.57, 6.2.0, 6.4.0, 7.2.0, 7.3.0, 5.2.0, 5.3.0, 8.1.0, 6.1.0, 7.4.24 |
| CVE-2026-1757 | Medium | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-35190 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | No fix available |
| CVE-2026-84785 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-86137 | Medium | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-95690 | Medium | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | No fix available |
| CVE-2026-0989 | Low | libxml2 2.13.9-r3 | 2.13.9-r5 |
| CVE-2026-0992 | Low | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-86141 | Low | libxml2 2.13.9-r3 | 2.13.9-r4 |
| CVE-2026-120666 | Unknown | libcrypto3 3.5.9-r1, libssl3 3.5.9-r1 | 3.5.10-r0 |
| CVE-2026-133743 | Unknown | symfony/http-kernel v7.4.23 | 5.3.0, 5.4.0, 6.4.0, 6.4.51, 7.4.24, 5.4.57, 6.2.0, 7.2.0, 7.3.0, 8.1.0, 4.0.0, 6.1.0, 6.3.0, 3.0.0, 5.0.0, 7.1.0, 7.4.0, 8.1.12, 5.1.0, 5.2.0 |
| CVE-2026-133745 | Unknown | symfony/framework-bundle v7.4.23 | 6.4.51, 7.2.0, 7.3.0, 7.4.0, 7.4.24, 8.1.0, 8.1.12, 5.4.57 |
| CVE-2026-133746 | Unknown | symfony/routing v7.4.23 | 4.0.0, 5.0.0, 5.1.0, 5.2.0, 7.4.24, 8.1.0, 5.4.0, 6.2.0, 6.4.0, 7.4.0, 5.3.0, 6.1.0, 6.3.0, 6.4.51, 3.0.0, 5.4.57, 7.1.0, 7.2.0, 7.3.0, 8.1.12 |
| CVE-2026-133747 | Unknown | symfony/framework-bundle v7.4.23 | 8.1.0, 8.1.12, 7.4.24 |
| CVE-2026-133750 | Unknown | symfony/http-client v7.4.23 | 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133751 | Unknown | symfony/mailer v7.4.22 | 8.1.0, 8.1.12, 7.4.0, 7.4.24 |
| CVE-2026-133754 | Unknown | symfony/routing v7.4.23 | 4.0.0, 5.0.0, 5.2.0, 5.4.57, 6.3.0, 7.3.0, 7.4.24, 5.4.0, 6.1.0, 7.1.0, 7.4.0, 3.0.0, 5.3.0, 6.4.0, 7.2.0, 8.1.0, 8.1.12, 5.1.0, 6.2.0, 6.4.51 |
| CVE-2026-133755 | Unknown | symfony/mailer v7.4.22 | 7.4.24, 8.1.0, 8.1.12, 7.4.0 |
| CVE-2026-133756 | Unknown | symfony/html-sanitizer v7.4.23 | 7.1.0, 7.4.0, 7.4.24, 8.1.0, 6.2.0, 7.2.0, 7.3.0, 8.1.12, 6.3.0, 6.4.0, 6.4.51 |
| CVE-2026-133757 | Unknown | symfony/http-client v7.4.23 | 5.4.57, 6.4.51, 7.2.0, 7.3.0, 7.4.0, 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133758 | Unknown | symfony/http-client v7.4.23 | 7.4.24, 8.1.0, 8.1.12, 5.4.57, 6.4.51, 7.2.0, 7.3.0, 7.4.0 |
| CVE-2026-133762 | Unknown | symfony/framework-bundle v7.4.23 | 7.4.24, 8.1.0, 8.1.12 |
| CVE-2026-133763 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133764 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133765 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133766 | Unknown | twig/twig v3.30.0 | 3.31.1 |
| CVE-2026-133767 | Unknown | twig/twig v3.30.0 | 3.0.0, 3.31.1, 2.0.0 |
| CVE-2026-133768 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133770 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.1 |
| CVE-2026-133771 | Unknown | twig/twig v3.30.0 | 2.0.0, 3.0.0, 3.31.0 |
| CVE-2026-133772 | Unknown | twig/twig v3.30.0 | 3.31.0 |
| CVE-2026-133773 | Unknown | twig/markdown-extra v3.28.0 | 3.0.0, 3.31.1 |
| CVE-2026-134792 | Unknown | symfony/http-client v7.4.23 | 5.1.0, 5.3.0, 5.4.0, 6.2.0, 6.4.0, 6.1.0, 6.3.0, 7.2.0, 7.4.0, 5.4.57, 7.3.0, 7.4.24, 8.1.12, 5.0.0, 5.2.0, 6.4.51, 7.1.0, 8.1.0 |

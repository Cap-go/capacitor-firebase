<a href="https://capgo.app/?ref=plugin_firebase"><img src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-firebase" alt="Capgo - Instant updates for Capacitor" /></a>

<div align="center">
  <p><b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and roll back in one click.</p>
  <h2><a href="https://capgo.app/register/?ref=plugin_firebase">➡️ Get started for free</a></h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

<br />
<div align="center">
  <h1>
    <img src="https://user-images.githubusercontent.com/13857929/161965231-b2c7f586-2ee8-4342-a71a-0532bb8b4c1f.png" alt="Capacitor Firebase" width="720" />
  </h1>
</div>
<br />
<p align="center">
  <a href="https://github.com/Cap-go/capacitor-firebase"><img src="https://img.shields.io/maintenance/yes/2025?style=flat-square" /></a>
  <a href="https://github.com/Cap-go/capacitor-firebase/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/Cap-go/capacitor-firebase/test.yml?branch=main&style=flat-square" /></a>
  <a href="https://github.com/Cap-go/capacitor-firebase"><img src="https://img.shields.io/github/license/Cap-go/capacitor-firebase?style=flat-square" /></a>
  <a href="https://github.com/Cap-go"><img src="https://img.shields.io/badge/part%20of-capgo-%234f46e5?style=flat-square" /></a>
  <a href="https://turborepo.org/"><img src="https://img.shields.io/badge/maintained%20with-turborepo-%237f6ab2?style=flat-square" /></a>
</p>

> **Note:** This is a fork of the excellent [capacitor-firebase](https://github.com/cap-go/capacitor-firebase) by [Robin Genz](https://github.com/robingenz). 
We are deeply grateful for Robin's pioneering work on these plugins. 

> This fork is maintained by the Capgo team and requested by our clients with a focus on automatically releasing new versions whenever Firebase SDKs are updated, ensuring users always have access to the latest Firebase features and fixes through automated releases via Renovate.

> Capawesome bump Firebase SDK usually on major update once a year as stated [here](https://github.com/capawesome-team/capacitor-firebase/issues/899#issuecomment-3138948137), we always bump and recommend you to use fix version when you use our fork, to not get breaking Native SDK changes without wanting it</p>

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human validates and merges.
- A human, Martin, reviews and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Features

Capacitor Firebase is a collection of Capacitor plugins that make it easier for you to use [Firebase](https://firebase.google.com/) in your Capacitor project.[^1]

- 🔋 Supports **Android, iOS and the Web**
- ⚡️ **Capacitor 8** support
- 🔥 **Firebase Web SDK** (modular) support
- 🦋 Consistent versioning (no more SDK versions conflicts)
- 👁 Unified Typescript definitions
- 📄 Full documentation
- 🤖 **Automated releases with latest Firebase SDKs** via Renovate
- ⚙️ Under active development, more plugins coming soon

## What's Different in This Fork?

This fork differs from the original [cap-go/capacitor-firebase](https://github.com/cap-go/capacitor-firebase) in its release philosophy:

### Release Cadence
- **Original (Capgo)**: Releases approximately once per year, typically aligned with major Capacitor version updates
- **This Fork (Capgo)**: Automatically releases new versions whenever Firebase releases updates to their iOS, Android, or Web SDKs

### Key Benefits
- **Always Latest Firebase SDKs**: Powered by Renovate, which monitors Firebase SDK releases and automatically creates new plugin versions
- **Faster Access to Features**: Get the latest Firebase features and bug fixes without waiting months for the next major release
- **Continuous Updates**: No need to wait for Capacitor major versions to get Firebase SDK updates

We maintain full compatibility with the original plugins while ensuring you're always on the cutting edge of Firebase technology. This means more frequent releases focused on keeping Firebase SDKs up-to-date, rather than the annual release cycle of the original.

## Maintainers

| Maintainer | GitHub | Organization |
| ---------- | ------ | ------------ |
| Capgo Team | [Cap-go](https://github.com/Cap-go) | [Capgo](https://capgo.app) |

**Original Author**: [Robin Genz](https://github.com/robingenz) ([@robin_genz](https://twitter.com/robin_genz))

## Compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v8.\*.\*       | v8.\*.\*                | ✅          |
| v7.\*.\*       | v7.\*.\*                | On demand   |
| v6.\*.\*       | v6.\*.\*                | ❌          |
| v5.\*.\*       | v5.\*.\*                | ❌          |

> **Note:** The major version of this plugin follows the major version of Capacitor. Use the version that matches your Capacitor installation (e.g., plugin v8 for Capacitor 8). Only the latest major version is actively maintained.

## Installation

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-firebase` plugin in my project.
```

If you prefer Manual Setup, install the plugin by running the following commands and follow the platform-specific instructions below:

Each plugin has its own installation instructions.
Click on the name of the desired plugin under the [`Plugins`](#plugins) section to get to the installation guide.

## Plugins

| Name                                             | Package                              | Version                                                                                                                                                             | Downloads                                                                                                                                                                |
| ------------------------------------------------ | ------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [Analytics](./packages/analytics)                | `@capgo/capacitor-firebase-analytics`      | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-analytics?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-analytics)           | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-analytics?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-analytics)           |
| [App](./packages/app)                            | `@capgo/capacitor-firebase-app`            | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-app?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-app)                       | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-app?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-app)                       |
| [App Check](./packages/appcheck)                | `@capgo/capacitor-firebase-app-check`      | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-app-check?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-app-check)           | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-app-check?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-app-check)           |
| [Authentication](./packages/authentication)      | `@capgo/capacitor-firebase-authentication` | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-authentication?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-authentication) | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-authentication?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-authentication) |
| [Crashlytics](./packages/crashlytics)            | `@capgo/capacitor-firebase-crashlytics`    | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-crashlytics?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-crashlytics)       | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-crashlytics?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-crashlytics)       |
| [Cloud Firestore](./packages/firestore)          | `@capgo/capacitor-firebase-firestore`      | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-firestore?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-firestore)           | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-firestore?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-firestore)           |
| [Cloud Functions](./packages/functions)          | `@capgo/capacitor-firebase-functions`      | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-functions?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-functions)           | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-functions?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-functions)           |
| [Cloud Messaging](./packages/messaging)          | `@capgo/capacitor-firebase-messaging`      | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-messaging?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-messaging)           | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-messaging?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-messaging)           |
| [Cloud Storage](./packages/storage)              | `@capgo/capacitor-firebase-storage`        | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-storage?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-storage)               | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-storage?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-storage)               |
| [Performance Monitoring](./packages/performance) | `@capgo/capacitor-firebase-performance`    | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-performance?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-performance)       | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-performance?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-performance)       |
| [Remote Config](./packages/remote-config)        | `@capgo/capacitor-firebase-remote-config`  | [![npm badge](https://img.shields.io/npm/v/@capgo/capacitor-firebase-remote-config?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-remote-config)   | [![npm downloads](https://img.shields.io/npm/dw/@capgo/capacitor-firebase-remote-config?style=flat-square)](https://www.npmjs.com/package/@capgo/capacitor-firebase-remote-config)   |

## Changelogs

Each plugin has its own `CHANGELOG.md` file which contains information about version changes.
Click on the name of the desired plugin under the [`Plugins`](#plugins) section to get to the plugin folder.

## Breaking Changes

Each plugin has its own `BREAKING.md` file which contains information about breaking changes.
Click on the name of the desired plugin under the [`Plugins`](#plugins) section to get to the plugin folder.

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md).

## License

See [LICENSE](./LICENSE).

[^1]: This project is not affiliated with, endorsed by, sponsored by, or approved by Google LLC or any of their affiliates or subsidiaries.

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Related & complementary Capgo plugins

- [`@capgo/capacitor-social-login`](https://github.com/Cap-go/capacitor-social-login) ([docs](https://capgo.app/docs/plugins/social-login/)) — Social & OAuth2 login without Firebase Auth (`@capgo/capacitor-firebase-authentication`). Use when you want native Google/Apple/Facebook/OAuth2 login against your own backend without Firebase.
- [`@capgo/capacitor-oauth`](https://github.com/Cap-go/capacitor-oauth) ([docs](https://capgo.app/docs/plugins/oauth/)) — Generic OAuth 2.0 / OIDC PKCE login without Firebase Auth. Use for Okta/Auth0/Entra ID/Keycloak/Cognito without Firebase.
- [`@capgo/capacitor-app-attest`](https://github.com/Cap-go/capacitor-app-attest) ([docs](https://capgo.app/docs/plugins/app-attest/)) — Direct Apple App Attest & Google Play Integrity attestation without Firebase App Check (`@capgo/capacitor-firebase-app-check`). Use when verifying attestation tokens directly on your own backend.
- [`@capgo/capacitor-device-integrity`](https://github.com/Cap-go/capacitor-device-integrity) ([docs](https://capgo.app/docs/plugins/device-integrity/)) — Direct Play Integrity, Widevine, App Attest & DeviceCheck fraud signals without Firebase App Check. Use when collecting device integrity signals without Firebase.
- [`@capgo/capacitor-rich-notifications`](https://github.com/Cap-go/capacitor-rich-notifications) ([docs](https://capgo.app/docs/plugins/rich-notifications/)) — Rich local notifications, channels, progress bars, and scheduling complementing remote push in `@capgo/capacitor-firebase-messaging`. Often paired with Firebase Cloud Messaging to render rich local notifications from data-only push payloads.

<!-- capgo-related-plugins:end -->

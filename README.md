# Transformers UI

The UI of transformers: the packages in `lib` and the apps built on them.

```text
├── lib/
│   ├── ui/           @origin-corps-team/transformers-ui: design tokens, fonts, surfaces and components
│   ├── voice/        @origin-corps-team/transformers-voice: microphone capture, transcription and dictation
│   ├── harness/      @origin-corps-team/transformers-harness: the agentic loop, headless
│   ├── demo/         @origin-corps-team/transformers-demo: scripted demo videos for PRs and docs
│   └── huggingface/  @origin-corps-team/transformers-huggingface: a Hugging Face account, and sharing to it
└── apps/
    └── chat/       Transformers UI, the chat app that transformers-server serves
```

- [`lib/ui`](lib/ui/README.md) draws the parts and handles interaction, with no business logic. It is built with
  `@sveltejs/package` and published to npm as `@origin-corps-team/transformers-ui`. Apps in this repo skip the package: they compile
  its sources as part of their own build, so they hold no copy of a component, a token or a font.
- [`lib/voice`](lib/voice/README.md) records the microphone and turns speech into text through transformers-server, with no
  UI: Transformers UI draws the voice parts. It is plain TypeScript built with `tsc`, plus a Svelte entry
  (`@origin-corps-team/transformers-voice/svelte`). Apps in this repo compile its sources too. It is not published to npm yet.
- [`lib/harness`](lib/harness/README.md) is the agentic loop: plain TypeScript with no UI and no dependencies. An app
  gives it an inference client and tools, and reads its events.
- [`lib/demo`](lib/demo/README.md) records scripted demo videos of the apps for PRs and docs, and renders them on the
  Transformers brand. It is Node TypeScript that an app adds as a local `file:` dependency and imports by name, with the app's own
  Playwright; it is private, not published to npm.
- [`lib/huggingface`](lib/huggingface/README.md) gives an app a Hugging Face account: signing in from the browser,
  and sharing a conversation to a dataset as an agent trace, with the components for both. It knows no app; apps in
  this repo compile its sources too. It is not published yet.
- [`apps/chat`](apps/chat/README.md) talks to transformers-server, stores conversations and runs the agentic loop through the
  harness. CMake builds it into transformers-server (see `scripts/ui-assets.cmake`), and it is published to npm as
  `@origin-corps-team/transformers-ui-app` (with `@origin-corps-team/transformers-ui-cli` as its short `transformers-ui` command), so `npx transformers-ui` runs it against any transformers-server.

Each folder is its own npm package with its own `package-lock.json`: run `npm ci` in the one you work on. Building,
checking and testing `apps/chat` needs no install in `lib/ui`, `lib/voice`, `lib/harness` or `lib/demo`.

The split between library and app is not finished. The app takes its tokens, fonts, surfaces and base components
from `lib/ui`, but still has its own versions of what the library holds above those (ActionIcon, SearchInput, Logo,
SyntaxHighlightedCode and the Model UI), and `DESIGN.md`, `BRAND.md` and the full Storybook still sit beside the app.

## Releases

The npm packages are versioned by hand, with semver, and published by CI:

| Package | Version in | Published by |
| --- | --- | --- |
| `@origin-corps-team/transformers-ui` | `lib/ui/package.json` | `ui-lib-publish.yml` (upstream CI; not yet present in this repo) |
| `@origin-corps-team/transformers-ui-app` and `@origin-corps-team/transformers-ui-cli` | `apps/chat/package.json` and `apps/chat/alias/package.json`, always the same | `ui-chat-publish.yml` (upstream CI; not yet present in this repo) |

To release, bump the version in the PR that should ship the change: a patch for fixes, a minor for new or changed
features or API while the version is 0.x. When that PR reaches `master` with a version npm does not have yet, the
workflow builds the package and publishes it; any other commit publishes nothing. A version lower than the one on npm
fails the run.

The app as bundled in transformers-server is not versioned this way: it ships in every transformers release, as `b<build>`.

## Provenance

This repository vendors the chat UI (MIT) under `LICENSE` files in each package
(`apps/chat/LICENSE`, `lib/ui/LICENSE`, etc., kept verbatim). Branding, package
names and identifiers have been renamed to Transformers. The vendored brand
colours in `lib/ui/src/lib/styles/colors.css` are MIT (`colors.LICENSE` beside
them); fonts are OFL (`lib/ui/src/lib/assets/fonts/OFL.txt`); the app icon and
favicons in `lib/ui/src/lib/assets/brand/` are original to this repository.

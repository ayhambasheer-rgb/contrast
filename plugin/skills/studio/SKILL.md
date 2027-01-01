---
name: studio
description: Open Contrast Studio, a local wizard that shows the Contrast design system in the user's own brand, then generate it — themes, logo, fonts, tokens, a Flutter preview app and tests — on a GitHub test branch with a draft pull request. Use when someone wants to brand, preview, extract or generate their design system.
argument-hint: "[app-directory]"
disable-model-invocation: true
allowed-tools:
  - Bash(dart run contrast:studio *)
  - Bash(dart run contrast:check *)
  - Bash(flutter pub get)
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart format *)
  - Bash(git status *)
  - Bash(git branch *)
  - Bash(git log *)
  - Bash(git remote *)
  - Bash(gh auth status)
---

# /contrast:studio

Show the user the Contrast design system in their brand, on their own computer, and build what they choose in `$ARGUMENTS` (default: the current folder). The tool does the exact work (colour maths, contrast, fonts, files). You do the rest: the project, git, GitHub and fixing what comes up.

Speak plainly. The person may be a designer or a founder: say "your project" and "a test branch", not "the remote" or "HEAD".

## 1. A project to work in

- **A Flutter app** (a `pubspec.yaml` with `sdk: flutter`): use it. If `contrast` is not a dependency, add it and `flutter_localizations` as in `${CLAUDE_PLUGIN_ROOT}/skills/setup/SKILL.md` step 1. Leave the app's screens alone.
- **An empty folder, or no app:** create one from the starter, as in step 0 of that file, with the folder's name.
- Run `flutter pub get`, then `dart run contrast:studio --help`. If the command is unknown, the project has an older Contrast: raise `ref:` to the one in the setup file.
- In a cloud or remote session the wizard would open on the wrong computer. Say so, and offer to continue in this chat: ask for the name, colour, font and logo, write them to `design/brand.json` (format below), and go to step 4.

## 2. Open the wizard

1. Run `dart run contrast:studio` **in the background**. It opens the browser. Give the user the address it prints, in case it did not open; the address holds a private key for this session, so do not put it anywhere else.
2. Run `dart run contrast:studio wait` **in the background** too. It ends when they press *Generate with Claude* and prints the brand and the plan.
3. Tell them it is open and that you will carry on when they press Generate. Then end your turn; do not poll.

While it is open they can also ask you for changes here ("make it warmer", "use our website example.com"). Change the wizard with `dart run contrast:studio set '<json>'`; they see it at once. Keys: `name`, `accent` and `accentDark` (`#RRGGBB` or null), `accentUse` (`moments`, `action`), `neutral` (`pure`, `warm`, `cool`), `font`, `arabicFont` (Google Fonts names or ""), `logoOnDark` (`same`, `tint`, `tile`), `github`.

## 3. The test branch

The plan is in `brand.github`: `target` (`existing`, `new`, `local`), `repo`, `visibility`, `branch`, `pullRequest`, `checks`. They chose it in the wizard, so do not ask again; say in one line what you are about to do. Anything not in the plan, ask first.

Report each step as you start and finish it, with the same words both times:
`dart run contrast:studio progress doing "Create the test branch"`, then `done` or `failed`. Add a link as a third argument when there is one.

1. **Look first:** `git status --short`, the current branch, `gh auth status`. Uncommitted changes that are not yours stay out of your commit: stage only the files you wrote, by name.
2. **No git yet:** `git init`, check that `.gitignore` covers `.dart_tool/`, `build/` and `.env`, and commit the app as it is on `main`.
3. **The branch:** create `branch` from the current one and switch to it. If it exists, switch to it and continue there; never reset it.
4. **`new`:** after the first commit, `gh repo create <repo> --private|--public --source . --remote origin`, exactly the visibility in the plan. Push the main branch first, so the pull request has something to compare with. If the name is taken, ask for another.
5. **`existing`:** use the repository that is there. **`local`:** upload nothing.

If `gh` is missing or signed out, do everything else, keep the branch on this computer, and tell them the one command to run (`gh auth login`) before you continue.

Never push to the main branch of an existing project, force-push, merge, or change a repository's visibility.

## 4. Generate

1. `dart run contrast:studio generate`. It writes `design/brand.json`, `design/tokens.json`, `design/DESIGN_SYSTEM.md`, `lib/design_system/`, `test/design_system_test.dart`, fonts, the logo and, if chosen, `.github/workflows/design-system.yml`, and prints `files`, `todo` and `notes`.
2. Do every `todo`. For the themes: `theme: Brand.lightTheme, darkTheme: Brand.darkTheme` in the `MaterialApp`, and `BrandLogo()` as the `mark:` of `ContrastTopBar.home` if the app has one. Do not edit the generated files: change `design/brand.json` and generate again.
3. Pass on `notes` in plain words (a colour that had to change, a font that could not be fetched).
4. Check, and fix what fails: `flutter pub get`, `dart format` on the files you touched, `flutter analyze`, `dart run contrast:check lib`, `flutter test`.

## 5. Show it

1. Commit only the files of this work: `Add the <name> design system`.
2. `existing` or `new`: push the branch. If `pullRequest`, open a **draft** pull request: what the brand is, where its colour appears, what was adjusted for readability, how to run the preview. Pushing the workflow file needs the `workflow` scope; if it is refused, run nothing around it: tell them `gh auth refresh -s workflow`, or leave the file out.
3. `dart run contrast:studio progress done "Open the pull request" <url>`, then `dart run contrast:studio finish`.
4. Offer to run the real app: `flutter run -t lib/design_system/preview.dart` (add `-d chrome` without a phone or simulator). If the project has no `web/` folder, `flutter create --platforms=web .` adds one; it is part of the commit only if they want the web version.
5. Leave the wizard open and run `dart run contrast:studio wait` in the background again: *Change something* and Generate bring you back to step 4, on the same branch. When they are finished, `dart run contrast:studio stop`.

End with the branch, the pull request link, what was adjusted, and how to see it. Nothing is merged until they say so.

## `design/brand.json`

```json
{
  "version": 1,
  "name": "Nour Market",
  "accent": "#0A7C66",
  "accentDark": null,
  "accentUse": "moments",
  "neutral": "pure",
  "font": "Inter",
  "arabicFont": "Cairo",
  "logo": "",
  "logoOnDark": "same",
  "github": { "target": "local", "branch": "design-system/nour-market" }
}
```

`accentUse: "moments"` keeps the brand colour to the logo, one hero and illustrations; `"action"` also gives it to the main button. Status, selection and focus stay black and white in both: that is how the system stays readable for people who cannot see the colour. Do not change that by hand.

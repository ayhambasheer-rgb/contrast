# Contrast starter

A minimal Flutter app on the [Contrast design system](https://github.com/ayhambasheer-rgb/contrast): Contrast light and dark themes, English and Arabic (RTL), a floating island shell with three tabs built from the skill's screen templates (Home, Orders with loading/empty/error/offline states, Account with a confirmed sign-out), and a widget test that pumps every tab in LTR/RTL × text scale 1/2 × light/dark.

## Start

With the Contrast Claude Code plugin, run `/contrast:setup` in an empty folder. By hand:

```sh
git clone --depth 1 https://github.com/ayhambasheer-rgb/contrast.git /tmp/contrast
cp -R /tmp/contrast/plugin/templates/starter_app my_app && cd my_app
# rename the package (pubspec name + test imports)
sed -i.bak 's/contrast_starter/my_app/' pubspec.yaml test/widget_test.dart && rm -f *.bak test/*.bak
flutter create --platforms=android,ios .   # adds platform folders, keeps lib/ and test/
flutter pub get
flutter test
dart run contrast:check lib
flutter run
```

## Next

- Add screens with `/contrast:screen <type> <Name>` (home, list, detail, form, settings, checkout, sign-in, onboarding, search, profile, chat, empty).
- Replace `DemoOrdersRepository` in `lib/data/` with your API; the Orders screen already handles every state.
- Pin `ref:` in `pubspec.yaml` to a Contrast tag or commit before release.
- Keep `dart run contrast:check lib` in CI next to `flutter analyze` and `flutter test`.

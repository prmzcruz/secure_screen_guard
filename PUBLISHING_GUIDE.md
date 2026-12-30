# Publishing `secure_screen_guard` to pub.dev

1. **Verify package name availability**
   - Visit https://pub.dev/packages/secure_screen_guard to confirm the name is free.
   - If taken, rename it in `pubspec.yaml`, `lib/`, `ios/secure_screen_guard.podspec`, and Android package (`com.example.secure_screen_guard`).

2. **Update metadata placeholders**
   - Replace `YOUR_GITHUB_USERNAME` in `pubspec.yaml` and `ios/secure_screen_guard.podspec`.
   - Replace `[Your Name or Organization]` in `LICENSE`.

3. **Push to GitHub**
   ```bash
   git init
   git add .
   git commit -m "Initial release v1.0.0"
   git branch -M main
   git remote add origin https://github.com/YOUR_GITHUB_USERNAME/secure_screen_guard.git
   git push -u origin main
   ```

4. **Verify formatting, lints, and tests**
   ```bash
   flutter pub get
   dart format .
   dart analyze
   flutter test
   ```

5. **Run the example app on a physical device**
   - Screenshots and screen recording blocking should be tested on a real Android/iOS device (simulators do not always enforce secure layers identically).
   ```bash
   cd example
   flutter pub get
   flutter run
   cd ..
   ```

6. **Dry-run and publish**
   ```bash
   dart pub publish --dry-run
   dart pub publish
   ```

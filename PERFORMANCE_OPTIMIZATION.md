# Performance Optimization Guide

## APK Size Optimization

### Current APK Size Analysis
- **Release APK**: Available at `build/app/outputs/flutter-apk/app-release.apk`
- **Tree-shaking**: Material icons reduced by 99.6% (1,645,184 bytes → 7,308 bytes)
- **Code shrinking**: Enabled via `minifyEnabled = true` in `android/app/build.gradle.kts`
- **Proguard/R8**: Enabled for release builds

### Further Optimization Opportunities

#### 1. Dependency Optimization
```yaml
# Check for unused dependencies
flutter pub deps
flutter pub remove [unused_package]
```

#### 2. Asset Optimization
- Compress PNG images using tools like `pngquant` or `ImageOptim`
- Use WebP format for images where possible (30% smaller than PNG)
- Remove unused assets from `pubspec.yaml`

#### 3. Code Optimization
- Run `flutter analyze` regularly to catch performance issues
- Use `const` constructors where possible
- Avoid unnecessary rebuilds with `const` widgets
- Implement `ListView.builder` for long lists
- Use `AutomaticKeepAliveClientMixin` for state preservation

#### 4. Build Configuration
```kotlin
// android/app/build.gradle.kts
buildTypes {
    release {
        // Already configured:
        minifyEnabled = true
        proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        shrinkResources = true  // Consider enabling
    }
}
```

#### 5. Font Optimization
- Only include necessary font weights and styles
- Consider using system fonts where appropriate

## Performance Monitoring

### 1. DevTools Performance Tab
```bash
flutter run --profile
# Then open DevTools and use Performance tab
```

### 2. Memory Profiling
```bash
flutter run --profile
# Use DevTools Memory tab to track memory usage
```

### 3. Frame Rate Monitoring
- Target 60fps for smooth animations
- Use `PerformanceOverlay` widget during development

## Testing Recommendations

### 1. Real Device Testing
- Test on low-end, mid-range, and high-end Android devices
- Test on different Android versions (API 21+)
- Monitor battery consumption during extended use

### 2. Network Testing
- Test with poor network conditions (2G/3G)
- Implement proper loading states and timeouts
- Cache frequently used data

### 3. Stress Testing
- Run the app for extended periods (1+ hours)
- Test memory leaks with repeated screen navigation
- Test with multiple background/foreground transitions

## Google Play Store Requirements

### 1. APK Size Limits
- Maximum APK size: 150MB (Google Play limit)
- Recommended target: < 100MB for better download rates
- Use App Bundle (.aab) for automatic device optimization

### 2. Performance Metrics
- Cold start time: < 5 seconds
- Warm start time: < 2 seconds
- Memory usage: < 200MB for most devices
- Battery impact: Minimal during idle

### 3. Quality Guidelines
- No ANRs (Application Not Responding)
- Crash-free rate: > 99.5%
- Responsive UI with no jank

## Next Steps

1. **Create App Bundle**: `flutter build appbundle --release`
2. **Test on Firebase Test Lab**: Upload APK for automated testing
3. **Monitor in Production**: Use Firebase Performance Monitoring
4. **Regular Optimization**: Schedule monthly performance reviews

## Useful Commands

```bash
# Analyze APK size
flutter build apk --release --analyze-size --target-platform=android-arm64

# Build App Bundle for Play Store
flutter build appbundle --release

# Check for unused code
flutter pub deps --style=compact

# Run performance tests
flutter drive --target=test_driver/app.dart --profile
```

## Contact
For performance issues, check the Flutter DevTools documentation and Google Play Console performance reports.
# Real Device Testing Guide

## Testing Checklist

### 1. Device Compatibility Testing
- [ ] **Android Devices**:
  - Low-end device (2-3GB RAM, Android 8+)
  - Mid-range device (4-6GB RAM, Android 10+)
  - High-end device (8GB+ RAM, Android 13+)
  - Different screen sizes (phone, tablet, foldable)

- [ ] **iOS Devices** (if applicable):
  - iPhone SE (small screen)
  - iPhone 13/14 (standard)
  - iPad (tablet experience)

### 2. Functional Testing
- [ ] **App Launch**: Cold start, warm start
- [ ] **Navigation**: All screens load correctly
- [ ] **IQ Test Flow**:
  - Question generation works
  - Voice recognition functions
  - Timer counts down correctly
  - Score calculation accurate
- [ ] **Email Functionality**:
  - Email sending works
  - Attachments (if any) are correct
- [ ] **Settings & Preferences**:
  - Settings are saved properly
  - Theme changes apply immediately
- [ ] **Parental Dashboard**:
  - Parental controls work
  - Progress tracking accurate

### 3. Performance Testing
- [ ] **Memory Usage**: < 200MB during active use
- [ ] **Battery Consumption**: Minimal impact
- [ ] **Network Performance**:
  - Works on 2G/3G networks
  - Handles network timeouts gracefully
  - Offline functionality (if applicable)
- [ ] **CPU Usage**: No excessive CPU usage
- [ ] **Response Time**: UI responds within 100ms

### 4. Usability Testing
- [ ] **Touch Targets**: Minimum 48x48dp
- [ ] **Text Readability**: Proper contrast ratios
- [ ] **Navigation**: Intuitive and consistent
- [ ] **Error Messages**: Clear and helpful
- [ ] **Loading States**: Proper loading indicators

### 5. Security Testing
- [ ] **Data Storage**: Sensitive data encrypted
- [ ] **Network Security**: HTTPS for all API calls
- [ ] **Input Validation**: Sanitize all user inputs
- [ ] **Permissions**: Only request necessary permissions

### 6. Edge Cases
- [ ] **Low Memory**: App handles memory warnings
- [ ] **Network Loss**: Graceful degradation
- [ ] **Battery Saver Mode**: App functions correctly
- [ ] **Screen Rotation**: Layout adapts properly
- [ ] **Background/Foreground**: State preserved

## Testing Tools & Methods

### 1. Manual Testing
```bash
# Install on physical device
flutter install

# Run in release mode
flutter run --release

# Run with specific device
flutter run -d <device_id> --release
```

### 2. Automated Testing
```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run on multiple devices (if available)
flutter test --device-id=<id1>,<id2>
```

### 3. Firebase Test Lab
```bash
# Build for testing
flutter build apk --release

# Upload to Firebase Test Lab
gcloud firebase test android run \
  --type instrumentation \
  --app build/app/outputs/apk/release/app-release.apk \
  --test build/app/outputs/apk/androidTest/release/app-release-androidTest.apk
```

### 4. Performance Testing
```bash
# Profile mode for performance analysis
flutter run --profile

# Use DevTools for detailed analysis
flutter pub global activate devtools
flutter pub global run devtools
```

## Device Setup Instructions

### Android
1. **Enable Developer Options**:
   - Go to Settings > About Phone
   - Tap "Build Number" 7 times
   - Developer options will appear in Settings

2. **Enable USB Debugging**:
   - Settings > Developer Options > USB Debugging (ON)

3. **Install via ADB**:
   ```bash
   adb install build/app/outputs/apk/release/app-release.apk
   ```

### iOS
1. **Enable Developer Mode**:
   - Settings > Privacy & Security > Developer Mode (ON)

2. **Trust Developer Certificate**:
   - Settings > General > VPN & Device Management
   - Trust your developer certificate

## Common Issues & Solutions

### 1. App Crashes on Launch
- Check AndroidManifest.xml permissions
- Verify native dependencies are properly linked
- Check for null safety issues

### 2. Performance Issues
- Use Flutter DevTools Performance tab
- Check for expensive rebuilds
- Optimize image assets

### 3. Network Issues
- Test with airplane mode on/off
- Check API endpoint accessibility
- Verify SSL certificates

### 4. Storage Issues
- Check write permissions
- Verify storage space on device
- Test with low storage conditions

## Testing Report Template

```
Test Date: [Date]
Tester: [Name]
Device: [Model, OS Version]

### Test Results:
- [ ] All features functional
- [ ] No crashes observed
- [ ] Performance acceptable
- [ ] UI responsive
- [ ] Memory usage stable

### Issues Found:
1. [Issue description]
   - Severity: High/Medium/Low
   - Steps to reproduce
   - Expected behavior
   - Actual behavior

### Recommendations:
- [Recommendation 1]
- [Recommendation 2]
```

## Next Steps After Testing

1. **Fix Critical Issues**: Address all high-severity bugs
2. **Retest**: Verify fixes don't introduce new issues
3. **Documentation**: Update test results
4. **Prepare for Release**: Create final build after all tests pass

## Contact
For testing issues, refer to the Flutter testing documentation and Google Play Console pre-launch reports.
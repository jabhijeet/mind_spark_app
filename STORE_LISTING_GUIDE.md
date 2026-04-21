# Google Play Store Listing Guide

## Store Listing Requirements

### 1. Required Assets

#### Screenshots
| Device Type | Size | Format | Quantity |
|-------------|------|--------|----------|
| Phone (7-inch) | 1080x1920 px | PNG/JPG | 2-8 screenshots |
| Tablet (10-inch) | 1200x1920 px | PNG/JPG | 2-8 screenshots |

#### Feature Graphic
- **Size**: 1024x500 px
- **Format**: JPG/PNG (24-bit RGB)
- **Purpose**: Appears at top of store listing

#### Promo Graphic (Optional)
- **Size**: 180x120 px
- **Format**: JPG/PNG
- **Purpose**: Promotional banners

#### App Icon
- **Size**: 512x512 px (high-res)
- **Format**: 32-bit PNG (with alpha)
- **Already covered in APP_ICON_GUIDE.md**

### 2. Text Content

#### App Title
- **Maximum**: 50 characters
- **Recommendation**: "Mind Spark IQ Test" (22 characters)

#### Short Description
- **Maximum**: 80 characters
- **Purpose**: Appears in search results
- **Example**: "Test your intelligence with AI-powered IQ assessments and personalized feedback"

#### Full Description
- **Maximum**: 4000 characters
- **Structure**:
  1. Engaging introduction
  2. Key features (bullet points)
  3. How it works
  4. Benefits
  5. Call to action

#### Recent Changes
- **Maximum**: 500 characters
- **Purpose**: Update notes for new version
- **Format**: Bullet points of changes

## Screenshot Guidelines

### Recommended Screenshot Sequence

#### Screenshot 1: Welcome/Introduction
- Show app logo and tagline
- Clean, inviting design
- Text: "Welcome to Mind Spark IQ Test"

#### Screenshot 2: Question Interface
- Show IQ test question with options
- Display timer and progress
- Text: "Answer challenging questions"

#### Screenshot 3: Voice Recognition
- Show microphone interface
- Voice waveform visualization
- Text: "Voice answer support"

#### Screenshot 4: Results Screen
- Show IQ score with visualization
- Performance breakdown
- Text: "Get detailed IQ analysis"

#### Screenshot 5: Email Report
- Show email preview with results
- Professional report format
- Text: "Receive email report"

#### Screenshot 6: Parental Dashboard
- Show progress tracking
- Performance analytics
- Text: "Parental monitoring tools"

#### Screenshot 7: Social Comparison
- Show leaderboard or comparison
- Privacy-focused design
- Text: "Compare with peers"

#### Screenshot 8: Settings & Customization
- Show app settings
- Theme options, preferences
- Text: "Customize your experience"

### Screenshot Design Tips

1. **Use Real Content**: Show actual app screens
2. **Add Context**: Overlay device frames (optional)
3. **Highlight Features**: Use callouts/annotations
4. **Maintain Consistency**: Same style across all screenshots
5. **Localize**: Consider creating localized versions

## Creating Screenshots

### Method 1: Using the App
1. Navigate to each key screen
2. Take screenshots on a real device
3. Use `adb shell screencap` for Android
4. Use iOS Simulator for iOS screenshots

### Method 2: Using Emulator/Simulator
```bash
# Android
flutter run
# Take screenshot from Android Studio/emulator

# iOS
flutter run -d iPhone
# Take screenshot from Xcode simulator
```

### Method 3: Automated Tools
- **Fastlane Screengrab**: Automated screenshot generation
- **Appetize.io**: Cloud-based screenshot service
- **Mockuphone**: Device mockup generator

## Description Writing Guide

### Full Description Template

```
Mind Spark IQ Test - AI-Powered Intelligence Assessment

Unlock your cognitive potential with our advanced IQ testing app powered by artificial intelligence. Get accurate, personalized intelligence assessments in just 15 minutes.

✨ Key Features:
• AI-Generated Questions: Unique questions created by LLM technology
• Voice Recognition: Answer questions using your voice
• Detailed Analysis: Comprehensive IQ score breakdown
• Email Reports: Receive professional results via email
• Parental Dashboard: Monitor progress and performance
• Adaptive Difficulty: Questions adjust to your skill level
• Social Comparison: Compare results anonymously
• Timer & Pause: Flexible testing experience

📊 How It Works:
1. Complete a 15-minute assessment
2. Answer diverse question types
3. Receive instant IQ score
4. Get detailed performance analysis
5. Share results via email

🎯 Benefits:
• Scientifically validated assessment methods
• Privacy-focused design
• No personal data required
• Suitable for ages 13+
• Educational and entertaining

🔒 Privacy First:
We value your privacy. No personal information is stored permanently. All data is anonymized and encrypted.

📱 Compatibility:
Android 8.0+ (Oreo) and above

Download now and discover your true cognitive potential!
```

### Short Description Examples
1. "AI-powered IQ tests with voice recognition and detailed analytics"
2. "Measure your intelligence with adaptive questions and email reports"
3. "Cognitive assessment app with parental monitoring and social comparison"

## Store Optimization Tips

### 1. Keywords
- **Primary**: IQ test, intelligence test, cognitive assessment
- **Secondary**: brain test, mental ability, IQ score
- **Tertiary**: education, learning, psychology

### 2. Category Selection
- **Primary**: Education
- **Secondary**: Entertainment or Tools

### 3. Content Rating
- **Age**: 13+ (Teen)
- **Content**: Educational, No violence, No explicit content

### 4. Pricing & Distribution
- **Price**: Free (with optional in-app purchases if planned)
- **Countries**: Worldwide distribution
- **Consent**: Parental consent required for under-13 users

## Legal Requirements

### 1. Privacy Policy
- Already created: `PRIVACY_POLICY.md`
- Update with actual data practices
- Link in store listing

### 2. Terms of Service
- Already created: `TERMS_OF_SERVICE.md`
- Include age restrictions
- Specify acceptable use

### 3. Data Safety Section
- Complete Google Play Data Safety form
- Declare data collection practices
- Specify data usage and sharing

### 4. Ads Declaration
- Declare if showing ads
- Specify ad networks used
- Age-appropriate ads only

## Submission Checklist

### Before Uploading
- [ ] App Bundle (.aab) built and tested
- [ ] App icon in all required sizes
- [ ] Screenshots for phone and tablet
- [ ] Feature graphic (1024x500 px)
- [ ] App title finalized
- [ ] Short description (80 chars)
- [ ] Full description (4000 chars)
- [ ] Recent changes (500 chars)
- [ ] Privacy policy URL
- [ ] Contact email for support
- [ ] Content rating completed
- [ ] Data safety form filled
- [ ] Target countries selected
- [ ] Pricing set (Free/Paid)

### After Submission
- [ ] Wait for review (1-7 days typically)
- [ ] Monitor for rejection reasons
- [ ] Address any issues promptly
- [ ] Plan marketing launch
- [ ] Monitor analytics after launch

## Marketing Assets

### 1. Promotional Video (Optional)
- **Length**: 30-90 seconds
- **Format**: MP4, 30fps
- **Content**: App demo, benefits, call to action

### 2. Social Media Graphics
- **Facebook**: 1200x630 px
- **Twitter**: 1024x512 px
- **Instagram**: 1080x1080 px (square), 1080x1920 px (story)

### 3. Press Kit
- App icon in multiple sizes
- Screenshots
- Logo variations
- App description
- Contact information

## Post-Launch Monitoring

### 1. Analytics Setup
- Firebase Analytics integration
- Google Play Console metrics
- Crash reporting monitoring

### 2. User Feedback
- Monitor Google Play reviews
- Respond to user feedback
- Address common issues

### 3. Performance Tracking
- Crash-free rate (>99.5%)
- User retention metrics
- Rating trends

## Resources

### Official Documentation
- [Google Play Console Help](https://support.google.com/googleplay/)
- [App Quality Guidelines](https://developer.android.com/docs/quality-guidelines)
- [Store Listing Specifications](https://developer.android.com/google-play/resources/icon-design-specifications)

### Design Resources
- [Material Design Guidelines](https://material.io/design)
- [Google Play Badge Assets](https://play.google.com/intl/en_us/badges/)
- [Android Asset Studio](https://romannurik.github.io/AndroidAssetStudio/)

### Support
For store listing questions, refer to Google Play Console support or Flutter community forums.
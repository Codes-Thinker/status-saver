# Status Saver

**Status Saver** WhatsApp aur WhatsApp Business ke photos aur videos ko browse, save, share aur organize karne wala ek Flutter app hai. App mein private vault, automatic saving, storage cleanup aur custom text-status maker bhi include hain.

<p align="center">
  <img src="assets/ssss.webp" alt="Status Saver" width="240">
</p>

## Highlights

- WhatsApp aur WhatsApp Business status folders se photos aur videos browse karein
- Selected media ko app ke saved library ya device Gallery mein save karein
- Saved photos/videos ko full-screen viewer mein dekhein
- Saved Media ke three-dot action sheet se media share, Gallery mein save, favorite, Private Vault mein move ya delete karein
- Media ko WhatsApp par share karein ya system share sheet se share karein
- Favorites aur Saved Media ke liye separate sections
- 4-digit PIN protected private vault
- Encrypted PIN storage aur vault ke liye failed-attempt lockout
- Status files ko vault mein move karein, Saved Media mein wapas laayein ya vault se delete karein
- Custom text statuses ke templates aur categories
- Text, font, color aur gradient background customize karein
- Text-status ko PNG mein save/export aur WhatsApp/WhatsApp Business par share karein
- Auto Save configure karein: enable/disable, Gallery ya Private Folder destination, aur Photos/Videos/Both
- Auto Save viewed statuses ko status list kholne ya refresh karne par save karta hai
- App storage, saved media aur cache usage dekhein aur cleanup karein
- Responsive light-theme interface

## Android Requirements

- Android device aur WhatsApp / WhatsApp Business
- Android 11+ par app ko **All Files Access** permission chahiye hoti hai taake dusre app ke `.Statuses` folder ko read kiya ja sake
- Android 10 ya us se purane devices par storage permission use hoti hai
- Gallery exports ke liye media/gallery permission required ho sakti hai

App following paths ko inspect karta hai:

- WhatsApp: `WhatsApp/Media/.Statuses`
- WhatsApp Business: `WhatsApp Business/Media/.Statuses`
- Android media storage locations bhi support kiye gaye hain

Status files ko list karne se pehle WhatsApp mein status open hona zaroori hai; shared-folder se temporary WhatsApp status files read hoti hain.

## Project Structure

```text
lib/
├── main.dart                 # App setup and providers
├── models/                   # Status, template and settings models
├── providers/                # Navigation, status, vault and maker state
├── screens/                  # App screens and navigation
├── services/                 # Storage, permissions, export and vault services
├── utils/                    # Theme, colors and responsive helpers
├── widgets/                  # Reusable UI components
└── functions/                # Vault helper types

test/                         # Unit and widget tests
android/                      # Android native configuration
assets/                       # Launcher image and README assets
```

## Technologies

- Flutter + Dart
- Provider state management
- `flutter_secure_storage` aur `cryptography` secure vault PIN ke liye
- `permission_handler` aur `device_info_plus` Android permissions ke liye
- `video_player` status video preview ke liye
- `gal` Gallery export ke liye
- `share_plus` aur native WhatsApp sharing
- `path_provider` aur `shared_preferences` local data ke liye
- `get_thumbnail_video` video thumbnails ke liye

## Setup

### 1. Flutter install karein

Flutter aur Dart environment configure karein, phir verify karein:

```powershell
flutter doctor
flutter --version
dart --version
```

### 2. Repository open karein

```powershell
cd f:\watsapp_status_sever
flutter pub get
```

### 3. Android device ko run karein

```powershell
flutter devices
flutter run
```

### 4. Permissions allow karein

App first launch par:

1. WhatsApp status folder access request karega
2. Android 11+ par All Files Access settings khul sakti hai
3. Permission allow karne ke baad status list refresh ho sakti hai

## Testing

Puri test suite run karne ke liye:

```powershell
flutter test
```

Related files `test/` directory mein hain, jin mein saved media, auto save, vault, status viewer, controls aur storage cleanup coverage shamil hai.

## Build

Debug APK:

```powershell
flutter build apk --debug
```

Release APK:

```powershell
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/
```

> Release build ke liye Android signing configuration ko production ke mutabiq update karna hoga. Abhi project ki Android config debug signing use karti hai.

## Privacy and Storage

- App-saved media aur Private Vault files app ke private application support directory mein stored hote hain
- Vault se delete karne par uski private copy delete hoti hai; Gallery mein pehle se maujood alag copy delete nahi hoti
- App uninstall karne par app-private files aam tor par remove ho jaati hain; Android backup/restore settings ke mutabiq app data wapas restore ho sakta hai
- Vault ka PIN `flutter_secure_storage` mein securely stored hash/salt ke taur par rakha jata hai
- Gallery export ke liye media device gallery mein copy hoti hai
- App WhatsApp ya WhatsApp statuses ko server par upload nahi karta
- Source status files user ke device par WhatsApp dwara banayi aur manage hoti hain

## Current Android Package

- Application ID: `com.example.watsapp_status_sever`
- Android namespace: `com.example.watsapp_status_sever`
- Minimum SDK: Flutter project ka configured `minSdk`
- Target SDK: `37`

Play Store ya public release se pehle package name aur app/signing configuration production values ke saath update karna chahiye.

## Known Platform Limits

- WhatsApp status reading Android ke liye optimized hai; iOS, web aur desktop par status-folder access available nahi hai
- WhatsApp Business aur WhatsApp ko direct status post karne ke liye apps installed aur Android share targets available hona chahiye
- Android behavior device manufacturer aur OS media-scoped storage rules ke mutabiq change ho sakta hai
- Ad-free screen UI present hai, lekin is README ke current scope ke mutabiq real billing/payment integration verified nahi hoti

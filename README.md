# System Sound Player

iOS의 `AudioServicesPlaySystemSound()`를 호출해 System Sound ID를 빠르게 비교하는 iPhone 전용 SwiftUI 앱입니다. iOS 17 이상, Swift 5를 대상으로 하며 외부 라이브러리와 `AVAudioPlayer`는 사용하지 않습니다.

## 포함 기능

- Sound ID 입력·즉시 재생·±1/±10 이동·클립보드 복사
- 마지막 ID 자동 복원, 최근 재생 20개(최신순·중복 제거), 즐겨찾기 저장 및 삭제
- 시작/종료 ID와 0.5초·1초·2초 간격을 지정하는 연속 재생, 일시정지·재개·정지
- `AudioToolbox.AudioServicesPlaySystemSound(SystemSoundID(...))` 사용
- iPhone 세로 화면 전용, 라이트/다크 모드 자동 지원

> System Sound ID의 실제 동작은 iOS 버전과 기기에 따라 달라질 수 있습니다. 사운드가 들리는지 여부는 반드시 실제 iPhone에서 확인하세요.

## Xcode에서 실행

1. macOS에서 `SystemSoundPlayer/SystemSoundPlayer.xcodeproj`를 엽니다.
2. Target **SystemSoundPlayer** > **Signing & Capabilities**에서 본인의 Development Team을 고릅니다.
3. 필요하면 Bundle Identifier `com.example.SystemSoundPlayer`를 고유한 값으로 바꿉니다.
4. iOS 17 이상 iPhone을 선택하고 Run을 누릅니다. Simulator는 시스템 사운드 확인용으로 권장하지 않습니다.

프로젝트에는 Debug와 Release 구성이 포함되어 있으며 기본 구성은 Release입니다. Xcode 16 이상에서 열기를 권장합니다.

## Mac 없이 GitHub Actions로 IPA 만들기 (권장)

이 저장소에는 GitHub의 macOS 러너에서 서명되지 않은 IPA를 생성하는 워크플로가 포함되어 있습니다. 개인 SideStore 설치 목적에는 이 방법이 가장 간단하며, Apple 인증서나 Apple ID를 GitHub에 저장하지 않습니다.

1. 이 프로젝트를 본인의 GitHub 저장소에 업로드합니다.
2. GitHub 저장소의 **Actions** 탭에서 **Build unsigned IPA**를 열고 **Run workflow**를 누릅니다. 어느 브랜치든 push하면 자동으로도 실행됩니다.
3. 완료된 실행을 열고, 하단 **Artifacts**의 SystemSoundPlayer-unsigned-ipa를 다운로드합니다.
4. 압축을 풀면 SystemSoundPlayer.ipa가 있습니다. iPhone의 파일 앱으로 전달합니다.
5. SideStore를 열어 **My Apps**의 +에서 IPA를 선택해 설치합니다.

SideStore는 IPA를 가져와 설치·갱신하는 용도이며, SideStore 자체의 Apple Account 로그인과 초기 설정은 별도로 되어 있어야 합니다. 무료 Apple ID로 설치한 앱은 Apple 정책상 주기적으로 SideStore에서 새로고침해야 할 수 있습니다.

## Mac에서 Archive와 IPA 만들기

### 1. Archive 생성

1. 실제 iPhone 또는 **Any iOS Device (arm64)**를 실행 대상으로 선택합니다. Simulator 대상에서는 Archive할 수 없습니다.
2. **Product > Scheme > Edit Scheme**에서 Archive 액션의 Build Configuration이 `Release`인지 확인합니다.
3. **Product > Archive**를 실행합니다.
4. Organizer가 열리면 방금 생성된 Archive를 선택합니다.

### 2. 서명된 IPA 내보내기

1. Organizer에서 **Distribute App**을 누릅니다.
2. 개인 기기 설치 목적이면 **Development**를 선택합니다.
3. **Automatically manage signing**을 선택하고 Apple ID/Team 및 대상 기기를 확인합니다.
4. Export를 완료하면 `SystemSoundPlayer.ipa`가 생성됩니다.

무료 Apple ID의 경우 프로비저닝 프로파일은 일반적으로 7일 후 만료됩니다. 유료 Apple Developer Program 계정은 보통 더 긴 유효 기간을 제공합니다. 해당 제한은 앱 코드가 아니라 Apple 서명 정책에 따른 것입니다.

### 3. SideStore 또는 AltStore 설치

1. iPhone에 SideStore 또는 AltStore를 설치하고 Apple ID로 로그인합니다.
2. 생성한 `SystemSoundPlayer.ipa`를 iPhone의 파일 앱 또는 AirDrop으로 전달합니다.
3. SideStore/AltStore에서 **My Apps**의 `+`를 누르고 IPA를 선택합니다.
4. 설치가 끝난 후 앱을 열어 실제 기기에서 사운드를 확인합니다.
5. 무료 계정인 경우 만료 전에 SideStore/AltStore에서 앱을 새로고침합니다.

## 프로젝트 구조

```text
SystemSoundPlayer/
├── SystemSoundPlayer.xcodeproj
└── SystemSoundPlayer/
    ├── SystemSoundPlayerApp.swift
    ├── ContentView.swift
    └── SoundPlayer.swift
```

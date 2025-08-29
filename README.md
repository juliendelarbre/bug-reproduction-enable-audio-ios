# bug-reproduction-enable-audio-ios

This repository demonstrates a crash on **iOS** when using the Flutter `camera` plugin with  
`enableAudio = false` and no `NSMicrophoneUsageDescription` in `Info.plist`.

---

### Description  

In the iOS implementation of audio setup, the guard condition currently reads:

```swift
guard !mediaSettings.enableAudio || !isAudioSetup else { return }
```

This condition incorrectly passes when `enableAudio == false`, causing the audio setup code to run even though audio is disabled.  

This behavior contradicts the intended logic (and the inline comment) which is to **avoid setting up audio if it is disabled, or if it has already been set up**.

---

### Expected Behavior  

Audio setup should only proceed when:
- `enableAudio == true`, **and**
- `isAudioSetup == false`.

---

### Actual Behavior  

With the current guard:
- When `enableAudio == false`, the setup still proceeds, which may lead to unintended audio configuration.

---

### Proposed Fix  

Change the guard condition to:

```swift
guard mediaSettings.enableAudio && !isAudioSetup else { return }
```

This ensures setup runs **only if audio is enabled and not already set up**.

- 📄 **Affected file**:  
[  [`camera_avfoundation/ios/camera_avfoundation/Sources/camera_avfoundation/DefaultCamera.swift`](camera_avfoundation/ios/camera_avfoundation/Sources/camera_avfoundation/DefaultCamera.swift)](https://github.com/flutter/packages/blob/main/packages/camera/camera_avfoundation/ios/camera_avfoundation/Sources/camera_avfoundation/DefaultCamera.swift)

- 🔗 **Proposed correction (commit)**:  
  [0635db4bd429d41e74e4df759dcbb53c7f484c7e](https://github.com/juliendelarbre/packages/commit/0635db4bd429d41e74e4df759dcbb53c7f484c7e)

---

### Steps to Reproduce  

1. Clone this repository.  
2. Run the app on **iOS**.  
3. Ensure you **do not** add `NSMicrophoneUsageDescription` to `ios/Runner/Info.plist`.  
4. Tap the **Record** button.  
5. The app crashes because audio setup is incorrectly attempted despite `enableAudio = false`.

---

### Impact  

- Crashes the app.  
- Unexpected behavior when microphone permission is missing or audio is disabled.  

---

### Labels  

- `platform-ios`  
- `bug`  
- `camera_avfoundation` 

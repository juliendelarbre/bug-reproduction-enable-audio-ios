# bug-reproduction-enable-audio-ios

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

---

### Steps to Reproduce  

1. Create a Flutter project targeting iOS.  
2. Do **not** add `NSMicrophoneUsageDescription` to `Info.plist` (so microphone permission is missing).  
3. Disable audio via `mediaSettings.enableAudio = false`.  
4. Request a video recording.  

---

### Impact  

- Crashes the app.  
- Unexpected behavior when microphone permission is missing or audio is disabled.  

---

### Labels  

- `platform-ios`  
- `bug`  
- `camera_avfoundation`  

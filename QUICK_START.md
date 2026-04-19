# 🚀 Quick Start Guide - Stacker Mobile Game

## What You Have ✅
- **Stocker Game** - Fully functional stacking physics puzzle
- **Mobile Ready** - Optimized for iOS and Android
- **Touch Controls** - Tap to drop blocks
- **Portrait Mode** - 720x1280 (perfect for phones)

## 📍 Project Location
```
/Users/adam/ArcadeGame/
```

## 🎮 Test the Game (Desktop First)

1. **Open in Godot:**
   ```bash
   open /Users/adam/ArcadeGame/project.godot
   ```

2. **Run the game:**
   - Press **F6** (Play Current Scene)
   - OR click the ▶ icon in Godot

3. **Play:**
   - Click/tap to drop blocks
   - Spacebar to restart
   - Build combos!

## 📱 Export for Mobile

### For Android:

**Setup:**
1. Install Android Studio + SDK
2. In Godot: `Project` → `Export`
3. Click `Add...` → Select `Android`

**Configure:**
- Package name: `com.yourcompany.stackergame`
- Package name: `Stacker Game`

**Export:**
1. Click `Export...`
2. Save the APK
3. Install on Android:
   ```bash
   adb install your_game.apk
   ```

### For iOS:

**Requirements:**
- Apple Developer Account ($99/year)
- Xcode installed
- Mac computer

**Export:**
1. In Godot: `Project` → `Export`
2. Click `Add...` → Select `iOS`
3. Configure bundle identifier
4. Click `Export...`
5. Deploy via Xcode or TestFlight

## 🎯 Game Controls

| Input | Action |
|-------|--------|
| **Tap/Click** | Drop block |
| **Space** | Restart game |
| **R** | Restart game |

## ⚙️ Quick Customization

### Change Block Speed
Edit `/Users/adam/ArcadeGame/scenes/main.gd`:
```gdscript
var block_speed = 150.0  # Higher = faster blocks
```

### Change Game Area Size
Edit `/Users/adam/ArcadeGame/project.godot`:
```ini
window/size/viewport_width=720    # Phone width
window/size/viewport_height=1280  # Phone height
```

### Change Colors
Edit `_get_next_block_color()` in `scenes/main.gd`

## 📊 Current Features
- ✅ Score tracking
- ✅ Combo system
- ✅ Progressive difficulty
- ✅ Touch controls
- ✅ Game over screen
- ✅ Restart button
- ✅ 5 color variations
- ✅ Perfect stack indicators

## 🎨 Next Steps

1. **Test on Desktop** - Make sure it works
2. **Export to Phone** - Try Android first (easier)
3. **Add Polish** - Sound effects, animations
4. **Publish** - Submit to App Store/Play Store

---

**Need Help?**
- Check `README.md` for detailed instructions
- Godot Docs: https://docs.godotengine.org/

**Happy Stacking! 🎮**

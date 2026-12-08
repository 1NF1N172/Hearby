# 🎧 Hearby
<img width="2315" height="416" alt="logo" src="https://github.com/user-attachments/assets/4325a1d7-d1b7-48d7-ba33-2c76a56688e0" />


**Hear what is near your phone through your wireless headphones.**
For iPhone, Android and computers.

| | 🍎 iPhone | 🤖 Android |
|---|---|---|
| App you need | iSH Shell (App Store) | Termux + Termux:Widget (F-Droid) |
| Installer | `install_ios.sh` | `install_android.sh` |
| Easy use | Tap **Hearby**, press **Start** | Tap **Hearby**, press **Start** |

---

## ℹ️ About

Hearby is a small web app that plays what your device's microphone hears in your headphones, live.

- **Headphones:** made for any brand your device can connect to, wireless or wired. No AirPods needed.
- **Devices:** iPhone, Android and computers with Python 3 and a modern browser.
- **Private:** the page runs on your own device. It does not record or upload audio.
- **Simple:** one big button, a volume slider and a sound level bar.

Results differ between devices and browsers, which decide the mic and speaker used, so not every combination is guaranteed.

<p align="center">
  <img src="https://github.com/user-attachments/assets/13766cd6-21e1-45c5-a778-afc5ab4d4ab8" alt="app" width="320" />
</p>

---

## 🍎 iPhone

### Install (once, with internet)
1. In **Files**, tap `Hearby.zip` to unzip it.
2. Install **iSH Shell**.
3. Open iSH, paste this line and pick the `Hearby` folder:

       mount -t ios . /mnt; sh /mnt/install_ios.sh

4. Allow location access if asked. It keeps iSH running in the background.

### Make the one-tap icon
In **Shortcuts**, create a shortcut named **Hearby**:
1. **Open App** → iSH
2. **Wait** → 5 seconds
3. **Open URLs** → `http://localhost:8080`

Then choose **Add to Home Screen**.

---

## 🤖 Android

### Install (once, with internet)
1. Install **Termux** and **Termux:Widget** from F-Droid.
2. Unzip `Hearby.zip` in **Downloads**.
3. In Termux, run this and allow storage access:

       termux-setup-storage

4. Then run:

       sh ~/storage/downloads/Hearby/install_android.sh

### Make the one-tap icon
Add the **Termux:Widget** widget to your home screen and tap **Hearby** in it.
If the page does not open, allow **Display over other apps** for Termux.

---

## 💻 Computer (Linux)

In the unzipped `Hearby` folder, run:

    python3 extras/server.py

Open `http://localhost:8080`. Stop it with **Turn off app** or **Ctrl+C**.

---

## ▶️ Use it

1. 🎧 Connect your headphones and turn the volume low.
2. 👆 Tap **Hearby**.
3. ▶️ Press **Start** and allow the microphone.

| Control | What it does |
|---|---|
| **Start / Stop** | Turns listening on and off. **Mic on** shows while listening. |
| **Sound level** | Moves when the mic hears something. |
| **Volume** | Louder or quieter. |
| **Change microphone** | Picks another mic. |
| **Turn off app** | Shuts down the server. |

**After turning off:** on iPhone, swipe iSH closed, then tap **Hearby**. On Android, just tap **Hearby**.

---

## 🛠️ Problems

| Problem | Fix |
|---|---|
| Page does not load | Close iSH or Termux fully, then tap **Hearby** again. |
| "Could not turn off" | Open the page at `http://localhost:8080`, not as a file. |
| Whistling | Lower the volume and move the phone away from the headphones. |
| No sound | Allow the microphone for your browser, then check **Change microphone**. |
| Wrong mic | Tap near the phone's mic. If it is faint, pick another one. |

---

## ⚠️ Good to know
- Bluetooth adds a short delay and has limited range.
- This is **not** a baby monitor or a medical hearing aid.
- **Tell people when it is on.** Listening to others without their knowledge can be illegal.

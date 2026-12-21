# 🛡️ Safe Gaming Tweaks for Windows

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6)
![License](https://img.shields.io/badge/license-MIT-green)

Ek chhoti PowerShell script jo sirf **well-known, safe, reversible**
Windows gaming settings lagati hai. Koi registry "magic" nahi, koi service
band nahi, koi file delete nahi, admin rights bhi nahi chahiye.

*A tiny PowerShell script that applies only well-known, safe, reversible
Windows gaming settings — with automatic backup and one-command restore.*

## Kya change hota hai?

| Tweak | Fayda |
|---|---|
| Game Mode ON | Background updates game ke time rukte hain |
| Background recording OFF | Har frame record karna FPS khata hai |
| Power plan: High Performance | CPU clocks jaldi upar aate hain |
| Mouse acceleration OFF (optional) | Aim consistent hota hai, FPS games ke liye |

Bas. Itna hi. Jo script 500 tweaks ka dawa kare, usse bacho — aadhe
placebo hote hain, kuch system tod bhi sakte hain.

## Kaise use karein

1. Is repo ko download karo (Code → Download ZIP) aur folder kholo.
2. Folder mein **Shift + Right-click → Open PowerShell window here**
   (ya Windows Terminal kholo).
3. Pehle dekho kya hoga — kuch change nahi hoga:

   ```powershell
   .\Invoke-SafeGamingTweaks.ps1 -DryRun
   ```

4. Agar "running scripts is disabled" error aaye, to sirf is window ke
   liye permission do (system setting permanent change nahi hoti):

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

5. Tweaks lagao:

   ```powershell
   .\Invoke-SafeGamingTweaks.ps1 -Apply
   # Mouse acceleration bhi band karna hai to:
   .\Invoke-SafeGamingTweaks.ps1 -Apply -IncludeMouseFix
   ```

6. Game restart karke FPS check karo. Pasand na aaye to sab wapas:

   ```powershell
   .\Invoke-SafeGamingTweaks.ps1 -Restore
   ```

7. Abhi ki settings dekhni hain:

   ```powershell
   .\Invoke-SafeGamingTweaks.ps1 -Status
   ```

## Safety / suraksha

- Apply se pehle purani values `safe-gaming-tweaks-backup.json` mein
  save hoti hain. `-Restore` wahi values wapas lagata hai — jo setting
  pehle thi hi nahi, wo hata di jati hai (Windows default wapas).
- Sirf current-user (`HKCU`) settings change hoti hain. Admin nahi
  chahiye, doosre users par asar nahi.
- Koi service disable nahi, koi file delete nahi, koi network setting
  nahi, BIOS ko haath nahi.
- Script Windows ke alawa kisi system par chalegi to kuch change kiye
  bina error dekar ruk jayegi.
- Laptop par High Performance plan battery zyada khayega — plug in karke
  khelo, ya `-Restore` se purana plan wapas kar lo.
- Phir bhi, koi bhi tweak lagane se pehle **System Restore point** bana
  lena acchi aadat hai: `Win+R → rstrui → Create`.

## Testing note (imandari se)

Script ka syntax PowerShell parser se verify kiya gaya hai, aur
`-DryRun` mode chala kar test kiya gaya hai (wo kuch change nahi karta).
Registry/power-plan wale hisse sirf Windows par chalte hain, isliye
`-Apply` pehli baar chalane se pehle `-DryRun` zaroor dekho. Saari
settings wahi hain jo Windows Settings app mein bhi milti hain — script
bas unhe ek saath, backup ke saath lagati hai.

## FPS aur badhana hai?

Poori guide (in-game settings, DLSS/FSR, OBS):
[gaming-fps-boost-guide](https://github.com/rahulrawat0/gaming-fps-boost-guide)
· Apna 1% low measure karo:
[fps-frame-time-calculator](https://github.com/rahulrawat0/fps-frame-time-calculator)

---

Banaya gaya hai [@rahulrawat0](https://github.com/rahulrawat0) dwara.
MIT License.

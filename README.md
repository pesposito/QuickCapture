<img src="docs/images/icon.png" alt="QuickCapture" width="128">

# QuickCapture

> 🇬🇧 **English version: [click here to jump to it](#english)**, or scroll down below the French text.

**Le presse-papiers d’abord. L’enregistrement ensuite.**

QuickCapture est une petite application native pour la barre de menus de macOS. Elle capture une zone, une fenêtre ou l’écran entier, copie immédiatement l’image avec l’outil de capture d’Apple, puis l’enregistre si vous le souhaitez en arrière-plan.

**Version 0.1.7 — capture de l’écran où se trouve la souris, et accès aux mises à jour depuis le menu.** macOS 13 Ventura ou version ultérieure, code prévu pour Apple Silicon et Intel. Aucune dépendance tierce, aucune télémétrie, aucun accès réseau.

## Pourquoi QuickCapture ?

Pendant des mois, j’ai utilisé les raccourcis standards d’Apple pour mes captures d’écran. L’image s’enregistrait bien dans un dossier, mais pour la coller quelque part, je devais d’abord faire un clic droit sur la vignette en bas à droite de l’écran, puis copier l’image. À chaque fois. Très rébarbatif.

En utilisant un PC sous Windows ces derniers jours, j’ai constaté que la capture était à la fois enregistrée et copiée dans le presse-papiers. Très pratique ! J’ai donc voulu régler mon Mac de la même façon… impossible. macOS sait faire l’un ou l’autre, mais pas les deux en même temps avec un seul raccourci. Il fallait passer par un script Automator, très lent et pas adapté.

J’ai donc créé ce petit outil, presque instantané, qui permet de retrouver sur Mac ce fonctionnement bien pratique de Windows. Une fois n’est pas coutume !

<img src="docs/images/settings-fr.png" alt="Fenêtre des réglages de QuickCapture en français" width="480">

## Téléchargement

[Télécharger QuickCapture pour macOS](https://github.com/pesposito/QuickCapture/releases/latest)

Ouvrez le fichier DMG et glissez QuickCapture dans le dossier Applications.
Xcode n’est pas nécessaire.

## ☕ Soutenir le projet

QuickCapture est gratuit et le restera. S’il vous fait gagner du temps, vous pouvez soutenir le projet librement, par paiement sécurisé avec Stripe :

**[10 €](https://buy.stripe.com/00wdR2fchcOIa9R93283C06)** · **[20 €](https://buy.stripe.com/cNi4gsd494ica9R4MM83C07)** · **[Montant libre](https://buy.stripe.com/6oUbIUe8deWQa9Rcfe83C08)**

Ce soutien est facultatif et ne débloque aucune fonction. Il n’ouvre pas droit à une réduction d’impôt.

## Configuration requise

| Plateforme | État |
|---|---|
| macOS 27.0.1 Golden Gate | Fonctions de capture principales testées |
| macOS 13 Ventura et versions ultérieures | Ciblé, pas entièrement testé |
| Apple Silicon | Fonctions de capture principales testées |
| Intel | Pris en charge par la compilation universelle, non testé |

QuickCapture est un projet récent, testé pour l’instant sur un seul Mac (Apple Silicon, macOS 27.0.1). Si quelque chose ne fonctionne pas chez vous, [signalez-le ici](https://github.com/pesposito/QuickCapture/issues) en indiquant votre modèle de Mac et votre version de macOS.
Depuis la version 0.1.3, les versions publiées sont signées avec un certificat Developer ID et notarisées par Apple.
La liste complète des tests de [TESTING.md](TESTING.md) (en anglais), y compris la première installation sur un Mac vierge, n’a pas encore été entièrement validée.

## Premier lancement

QuickCapture utilise ⌘⇧3 et ⌘⇧4. Il faut donc désactiver les deux raccourcis d’Apple qui utilisent les mêmes touches, sinon macOS peut les intercepter et laisser l’ancien contenu dans le presse-papiers. Cette étape est obligatoire.

1. Cliquez sur **Ouvrir les réglages du clavier…**, puis allez dans Raccourcis clavier → Captures d’écran.
2. Désactivez les deux actions qui enregistrent l’écran entier (⌘⇧3) et une zone sélectionnée (⌘⇧4) dans un fichier. Laissez activés les raccourcis avec la touche Contrôle et la barre d’outils de capture.

   <img src="docs/images/keyboard-shortcuts-fr.png" alt="Réglages Système, Captures d’écran : ⌘⇧3 et ⌘⇧4 sont décochés" width="640">

3. Revenez dans QuickCapture. L’app lit l’état des deux raccourcis, sans rien modifier, et affiche une coche verte pour chaque raccourci désactivé.
4. Cliquez sur **Continuer**. Le bouton reste indisponible tant que macOS signale un des deux raccourcis comme actif. Si macOS ne fournit pas l’information, QuickCapture l’indique et vous laisse confirmer.
5. À la première capture, autorisez l’enregistrement de l’écran dans Réglages Système → Confidentialité et sécurité, puis quittez et relancez l’app si nécessaire.

   <img src="docs/images/screen-recording-fr.png" alt="Enregistrement de l’écran et des sons du système : QuickCapture est activé" width="560">

Si vous refusez, **Annuler l’installation** quitte l’app sans rien activer. QuickCapture ne modifie jamais les réglages du système. Pour retrouver le comportement d’Apple, quittez QuickCapture et réactivez les deux raccourcis.

Si une ancienne action de dossier Automator copie vos captures dans le presse-papiers, détachez-la d’abord de son dossier : une copie tardive pourrait remplacer un contenu plus récent.

## Langue

QuickCapture est disponible en français et en anglais. Par défaut, l’app suit la langue du système, et utilise l’anglais si cette langue n’est pas disponible. Le menu en haut de la fenêtre des réglages permet de choisir une autre langue, sans relancer l’app. Les fenêtres propres à macOS, comme le choix d’un dossier, restent dans la langue du système.

## Fonctionnalités

- Sélection native d’une zone ou d’une fenêtre, et capture en plein écran de l’écran où se trouve la souris.
- Copie prioritaire dans le presse-papiers ; l’enregistrement JPEG ou PNG se fait séparément.
- Copie seule, enregistrement seul, ou les deux.
- Format, qualité JPEG et dossier de destination configurables. Le dossier par défaut est `~/Screenshot` s’il existe, sinon `~/Pictures/QuickCapture`.
- Raccourcis globaux personnalisables (chiffres et F1 à F12), avec détection des conflits. Aucune écoute du clavier ni surveillance du presse-papiers.
- Vignette en bas à droite après chaque capture enregistrée : un clic l’ouvre dans Aperçu pour la modifier, et elle peut être glissée dans une autre app. Un clic droit propose aussi de la copier ou de l’afficher dans le Finder. Elle disparaît après 5 secondes et peut être désactivée dans les réglages. Une image modifiée dans Aperçu n’est pas recopiée automatiquement dans le presse-papiers.
- **Vérifier les mises à jour** dans le menu : ouvre la dernière version sur GitHub dans votre navigateur. L’app ne se connecte pas elle-même à Internet.
- Notifications et lancement à l’ouverture de session facultatifs.

Pendant la sélection d’une zone, la barre d’espace permet de choisir une fenêtre. Rouvrir le guide de configuration conserve vos raccourcis personnalisés.

## Questions fréquentes

### Comment enregistrer et copier une capture d’écran en même temps sur Mac ?

macOS ne le permet pas avec un seul raccourci : ⌘⇧4 enregistre un fichier, ⌃⌘⇧4 copie dans le presse-papiers. QuickCapture fait les deux d’un coup avec ⌘⇧3 et ⌘⇧4. Faites votre capture, collez-la avec ⌘V, et retrouvez aussi le fichier dans votre dossier.

### Comment avoir le même fonctionnement que sous Windows ?

Sous Windows 11, une capture faite avec Windows + Maj + S est copiée et enregistrée. QuickCapture reproduit ce fonctionnement sur Mac, en gardant les raccourcis habituels d’Apple.

### Pourquoi l’ancienne image se colle-t-elle au lieu de la nouvelle ?

C’est souvent le cas avec un script Automator, qui copie la capture trop tard, ou lorsque les raccourcis d’Apple sont restés activés. QuickCapture copie l’image en premier et l’enregistre ensuite.

### Peut-on modifier la capture ?

Oui. Une vignette apparaît en bas à droite : un clic ouvre l’image dans Aperçu, où vous pouvez l’annoter ou la recadrer.

### QuickCapture est-il gratuit ?

Oui, gratuit et open source, sous licence MIT. Aucun compte, aucune publicité, aucune donnée collectée.

## Confidentialité

QuickCapture n’établit aucune connexion réseau et ne collecte aucune donnée. Les captures passent par le presse-papiers standard de macOS : les autres apps peuvent les lire comme tout contenu copié. Si Handoff est activé, le presse-papiers universel de macOS peut aussi les rendre disponibles sur vos appareils Apple à proximité. Pour l’éviter, désactivez Handoff dans Réglages Système, ou désactivez **Copier dans le presse-papiers** dans QuickCapture et enregistrez uniquement sur le disque.

## L’enregistrement de l’écran est activé mais toujours demandé

Les compilations locales utilisent une signature ad hoc, qui change à chaque fois, tout comme l’ancienne version 0.1.2. macOS peut donc afficher QuickCapture comme autorisé alors que l’autorisation appartient à une autre version. Quittez QuickCapture, réinitialisez l’autorisation, puis rouvrez l’app et autorisez-la de nouveau :

```bash
tccutil reset ScreenCapture org.quickcapture.app
```

## Fonctionnement et limites

L’app lance `/usr/sbin/screencapture -c`, qui écrit lui-même l’image dans le presse-papiers. QuickCapture vérifie ensuite que le presse-papiers a changé, récupère l’image et l’enregistre en arrière-plan. Vous pouvez donc coller pendant l’enregistrement. Lorsque la copie est désactivée, un fichier PNG temporaire est utilisé, puis supprimé.

macOS ne permet pas de prouver que l’image du presse-papiers vient bien de la capture : si une autre app le modifie exactement au même moment, le fichier enregistré peut être incorrect ou absent. La capture en plein écran a été testée sur un Mac avec plusieurs écrans ; les autres configurations restent à vérifier.

## Compiler le projet

Avec Xcode 15 ou une version ultérieure, depuis le Terminal :

```bash
xcodebuild -project QuickCapture.xcodeproj -scheme QuickCapture -configuration Debug -derivedDataPath ./DerivedData build
open ./DerivedData/Build/Products/Debug/QuickCapture.app
```

Vous pouvez aussi ouvrir `QuickCapture.xcodeproj` dans Xcode, choisir le schéma **QuickCapture** et lancer l’app avec ⌘R. Elle apparaît dans la barre de menus, pas dans le Dock.

### Script de publication

Il faut un certificat Developer ID Application dans le trousseau et des identifiants de notarisation enregistrés sous le profil `QuickCapture` (`xcrun notarytool store-credentials "QuickCapture"`). Signez uniquement avec vos propres identifiants.

```bash
./scripts/release.sh
```

Le script compile l’app universelle, la signe, la fait notariser et la vérifie, puis crée le DMG et son empreinte SHA-256 dans `build/release`. Il ne publie rien. `./scripts/release.sh --test` crée un DMG local avec une signature ad hoc, à ne pas distribuer.

### Organisation du code

- `AppDelegate.swift` : barre de menus, cycle de vie et actions de capture.
- `CaptureService.swift` : capture native, lecture du presse-papiers et enregistrement asynchrone.
- `ImageWriter.swift` : conversion et écriture des fichiers.
- `Hotkeys.swift` : raccourcis globaux et détection des conflits.
- `Settings.swift`, `SettingsView.swift` : préférences et interface.
- `Thumbnail.swift` : vignette affichée après la capture.
- `Localization.swift`, `fr.lproj`, `en.lproj` : langues.

Pour ajouter une langue, copiez `en.lproj`, traduisez les textes, ajoutez le fichier au projet Xcode et complétez `AppLanguage`.

Licence MIT.

---

# English

> 🇫🇷 **Version française : [revenir en haut de la page](#quickcapture)**

**Clipboard first. Save second.**

A small, native macOS menu bar app that extends the usual screenshot workflow: capture an area, window or a full display, copy immediately using Apple's own capture utility, then optionally save the captured image in the background.

**Version 0.1.7 — captures the display under the pointer, and update link in the menu.** macOS 13 Ventura or later; Apple Silicon and Intel source support; Xcode 15 or later recommended. No third-party dependencies, telemetry or network access.

## Why QuickCapture?

For months, I used Apple's standard shortcuts to take screenshots. The image was saved to a folder just fine, but to paste it anywhere I first had to right-click the thumbnail in the bottom-right corner of the screen and copy the image. Every single time. Very tedious.

While using a Windows PC these past few days, I noticed that a screenshot was both saved and copied to the clipboard. So convenient! I wanted to set up my Mac the same way… impossible. macOS can do one or the other, but not both at once with a single shortcut. The workaround was an Automator script, which was very slow and not suited to the job.

So I built this handy, nearly instant little tool to bring that very practical Windows behavior to the Mac. For once, Windows got it right!

<img src="docs/images/settings-en.png" alt="QuickCapture Settings window in English" width="480">

## Download

[Download QuickCapture for macOS](https://github.com/pesposito/QuickCapture/releases/latest)

Open the DMG file and drag QuickCapture into your Applications folder.
No Xcode installation is required.

## ☕ Support the project

QuickCapture is free and will stay free. If it saves you time, you can support the project with any amount you like, through a secure Stripe payment:

**[€10](https://buy.stripe.com/00wdR2fchcOIa9R93283C06)** · **[€20](https://buy.stripe.com/cNi4gsd494ica9R4MM83C07)** · **[Choose your amount](https://buy.stripe.com/6oUbIUe8deWQa9Rcfe83C08)**

Support is optional and does not unlock any feature. It is not tax-deductible.

## System requirements

| Platform | Status |
|---|---|
| macOS 27.0.1 Golden Gate | Core capture workflow tested |
| macOS 13 Ventura and later | Targeted, not fully tested |
| Apple Silicon | Core capture workflow tested |
| Intel | Supported by universal build, not tested |

QuickCapture is a recent project, tested so far on a single Mac (Apple Silicon, macOS 27.0.1). If something does not work for you, [please report it here](https://github.com/pesposito/QuickCapture/issues) with your Mac model and macOS version.
Since version 0.1.3, published releases are signed with a Developer ID certificate and notarized by Apple.
The complete checklist in [TESTING.md](TESTING.md), including first installation on a clean Mac, has not been fully validated yet.

## FAQ

### How do I save a Mac screenshot to a file and copy it to the clipboard at the same time?

macOS cannot do both with a single shortcut: ⌘⇧4 saves a file, ⌃⌘⇧4 copies to the clipboard. QuickCapture does both at once with ⌘⇧3 and ⌘⇧4. Take your screenshot, paste it with ⌘V, and find the file in your folder too.

### How do I get Windows-style screenshots on a Mac?

On Windows 11, a screenshot taken with Windows + Shift + S is both copied and saved. QuickCapture brings that behavior to the Mac while keeping Apple's usual shortcuts.

### Why does the previous image get pasted instead of the new one?

This often happens with an Automator script, which copies the screenshot too late, or when Apple's own shortcuts are still enabled. QuickCapture copies the image first and saves it second.

### Can I edit the screenshot?

Yes. A thumbnail appears in the bottom-right corner: click it to open the image in Preview, where you can annotate or crop it.

### Is QuickCapture free?

Yes, free and open source under the MIT license. No account, no ads, no data collection.

## Privacy

QuickCapture itself makes no network connections and collects no data. Captures go to the standard macOS clipboard, so other apps can read them as they can any copied content. If Handoff is enabled, macOS Universal Clipboard may also make them available on your nearby Apple devices. To avoid this, disable Handoff in System Settings, or disable **Copy to Clipboard** in QuickCapture and only save to disk.

## Build and run

1. Unzip the project and open `QuickCapture.xcodeproj` in Xcode.
2. Select the shared **QuickCapture** scheme and the **My Mac** destination.
3. Choose Product → Run (⌘R). The app lives in the menu bar, not the Dock.
4. Accept Screen Recording permission if prompted (System Settings → Privacy & Security → Screen & System Audio Recording, wording varies by macOS). If required, quit and relaunch. The app is configured for local ad-hoc signing; if Xcode asks, choose **Sign to Run Locally** in Signing & Capabilities.
5. Complete the required shortcut setup before accessing the normal settings. Choose your output folder; the default is `~/Screenshot` if that folder exists, otherwise `~/Pictures/QuickCapture`.

From Terminal:

```bash
xcodebuild -project QuickCapture.xcodeproj -scheme QuickCapture -configuration Debug -derivedDataPath ./DerivedData build
open ./DerivedData/Build/Products/Debug/QuickCapture.app
```

### Screen Recording is enabled but still requested

Local builds use an ad-hoc signature, which changes with every build, as did the older version 0.1.2. macOS can therefore keep showing QuickCapture as allowed while the permission belongs to a previous version. Quit QuickCapture, reset the permission, then reopen the app and allow it again:

```bash
tccutil reset ScreenCapture org.quickcapture.app
```

## Restore Apple's default shortcuts before switching

If an older Automator folder action copies screenshots to Clipboard, detach it from its folder first. Otherwise, a delayed copy could overwrite newer clipboard content.

On first launch (including one-time upgrade from 0.1.0 or 0.1.1), QuickCapture requires the user to disable the two conflicting Apple file-only shortcuts. Otherwise macOS may intercept them and leave the clipboard unchanged. The setup cannot be skipped, and capture, shortcut registration and normal settings are gated until both are disabled.

1. Click **Open Keyboard Settings…**, then choose Keyboard Shortcuts → Screenshots.
2. Disable the two Apple actions that save whole-screen and selected-area screenshots as files (⌘⇧3 and ⌘⇧4). Keep the Control-key clipboard shortcuts and the Screenshot toolbar enabled.

   <img src="docs/images/keyboard-shortcuts-en.png" alt="System Settings, Screenshots: ⌘⇧3 and ⌘⇧4 are unchecked" width="640">

3. Return to QuickCapture. It reads the current state of both shortcuts (read-only) and shows a green check for each one that is disabled. No test keystroke is needed.
4. Click **Continue** to activate capture and normal settings. It stays unavailable while macOS reports either shortcut as enabled. If macOS does not provide this information, QuickCapture says so and relies on your confirmation. If you decline, click **Cancel installation**, which quits the app without completing setup. The standalone app file is not deleted. Reopening it offers the same required setup again.
5. On the first capture, allow Screen Recording in System Settings → Privacy & Security, then quit and relaunch the app if needed.

   <img src="docs/images/screen-recording-en.png" alt="Screen and System Audio Recording: QuickCapture is enabled" width="560">

No system preference domain is modified programmatically; only the user changes the corresponding Apple settings. If System Settings ignores the navigation link, use the displayed manual path. To restore Apple's behavior after cancelling or uninstalling, quit QuickCapture and re-enable the two Apple shortcuts.

After setup you can still customize modifiers and keys in Settings. Reopening the setup guide keeps your customized shortcuts. Region capture also accepts Space to select a window. An independent window shortcut is optional (off by default). Reopening the running app requests the Settings window.

## Language

QuickCapture is available in French and English. By default it follows the system language, falling back to English. The menu at the top of the Settings window selects another language without relaunching. Windows provided by macOS itself, such as the folder chooser, stay in the system language.

## Features

- Native area/window selection; full-screen capture of the display under the pointer.
- **Check for Updates** in the menu opens the latest GitHub release in your browser. The app itself never connects to the network.
- Clipboard-first mode, default enabled. JPEG/PNG writes happen on a separate serial queue.
- Copy only, save only, or both; format, JPEG quality and destination settings.
- Thumbnail in the bottom-right corner after each saved capture: click to edit it in Preview, drag it into another app, or use the secondary click to copy it or show it in Finder. It disappears after 5 seconds and can be turned off in Settings. An image edited in Preview is not copied back to the clipboard automatically.
- Global hotkeys via Carbon, with collision feedback; no event tap or clipboard monitoring.
- Editable keyboard bindings (number row and F1–F12), optional file-saved notifications, optional launch at login.
- User settings via UserDefaults. No sandbox entitlement for this local/distributed build because the system capture tool and user-selected directories are accessed directly.

## How it works

The app starts `/usr/sbin/screencapture -c` with the appropriate capture flags. The utility itself writes to the pasteboard. On exit, the app checks that the pasteboard changed and snapshots raster data, then schedules image encoding and saving with ImageIO. It never writes an image back after saving. Thus a user can paste while the file is being encoded.

When copying is disabled, the tool uses a unique temporary PNG file, then saves the requested format and removes the temporary file. Captures are serialized until bytes are obtained; saves can finish in the background. Image file names include date, time and millisecond resolution. JPEG quality applies to the saved file, not to the native clipboard image.

Limitations: the clipboard path relies on the system tool and on reading the pasteboard immediately after the child exits. macOS does not provide ownership information here that proves the image originated from our capture; if another app changes the image clipboard at exactly that time, the save may be incorrect or skipped. The file write itself does not delay clipboard publication. The full-screen mode captures one display, the one under the pointer; it was tested on one multi-display Mac, and other setups remain to be checked. The app does not reproduce HDR-specific workflows or native screenshot metadata. Global shortcuts may be unavailable to apps even after disabling conflicting system actions.

## Manual acceptance tests

See [TESTING.md](TESTING.md). The included GitHub Actions workflow builds Debug and Release on a macOS runner. It does not claim that interactive capture or TCC permissions are tested by CI.

## Distribution

The project uses the placeholder bundle identifier `org.quickcapture.app`. Choose a unique reverse-DNS identifier before publishing, and set your development team if you sign using a Developer ID. The MIT copyright line may be changed to your preferred author name.

A local/ad-hoc Debug build is not a notarized public release. For normal distribution outside the App Store, build a Release archive with a Developer ID Application certificate, enable hardened runtime (already enabled in this project), check that the signed app does not contain the `com.apple.security.get-task-allow` debugging entitlement (its injection is disabled for Release), notarize using Apple notarytool, staple the ticket, and publish the resulting signed archive or DMG. Sign with your own credentials only. Launch at login may require installing the signed app in Applications and approving the login item.

### Release script

With Xcode installed, a Developer ID Application certificate in the keychain and notarization credentials saved under the `QuickCapture` profile (`xcrun notarytool store-credentials "QuickCapture"`), run:

```bash
./scripts/release.sh
```

It builds the universal app, signs, notarizes and verifies it, then creates the DMG and its SHA-256 checksum in `build/release`. It publishes nothing. Use `./scripts/release.sh --test` for a local, ad-hoc signed DMG that must not be distributed.

## Source layout

- `AppDelegate.swift` — menu bar lifecycle and status, capture actions.
- `CaptureService.swift` — native capture subprocess and clipboard snapshot, asynchronous save.
- `ImageWriter.swift` — format conversion and output file writing.
- `Hotkeys.swift` — Carbon global hotkey manager.
- `Settings.swift`, `SettingsView.swift` — preferences and controls.
- `Thumbnail.swift` — thumbnail shown after a capture.
- `Localization.swift`, `fr.lproj`, `en.lproj` — languages.

To add a language, copy `en.lproj`, translate the texts, add the file to the Xcode project and extend `AppLanguage`.

MIT license.

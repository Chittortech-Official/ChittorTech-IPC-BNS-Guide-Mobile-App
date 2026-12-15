# Privacy Policy — ChittorTech IPC BNS Guide

**Effective date:** 15 December 2026  
**Developer:** ChittorTech  
**Application:** ChittorTech IPC BNS Guide (Android)  
**Package name:** `com.chittortech.police_legal_assistant`  
**Contact:** [contact@chittortech.in](mailto:contact@chittortech.in)

## 1. About this application

ChittorTech IPC BNS Guide is an independent, offline-first legal-reference application intended to help users browse, search, and compare provisions of the Indian Penal Code, 1860 (IPC) and the Bharatiya Nyaya Sanhita, 2023 (BNS), including section comparisons, situation-based references, and personal bookmarks. It is **not an official government, ministry, or police application** and does not provide legal advice. Some provisions may be repealed, uncommenced, or pending verification; users should always consult official Gazette publications and qualified legal professionals before relying on any legal reference.

## 2. Information and data handling

The offline release build of ChittorTech IPC BNS Guide stores its read-only legal reference database and your personal app data locally on your device using SQLite:

- **Offline legal database:** Bundled on-device for offline search, browsing, and IPC–BNS comparison.
- **Local user data:** Bookmarks (Quick Book), custom folders, personal notes, recently viewed sections, language selection (English/Hindi), and theme preferences are stored exclusively in a private local SQLite database on your device.
- **No personal data collection:** The application does not require account registration or login, and does not collect, transmit, or sell your name, phone number, email address, location, or usage data.

## 3. Internet access and third-party services

- **Offline-first operation:** All core legal browsing, search, converter, comparison, situation finder, and bookmark features operate completely offline without an internet connection.
- **No internet permission / no active backend:** The production Android release manifest does not request `INTERNET` permission, and optional remote update synchronization (Supabase) is disabled in the offline release build.
- **No ads or third-party trackers:** The application contains no advertisements, no third-party ad SDKs, and no third-party analytics or crash-reporting trackers.

## 4. Data sharing

ChittorTech does not collect, share, or sell any user personal information. Locally created bookmarks, notes, folders, and preferences remain on your device and are never transmitted to ChittorTech or third-party servers.

## 5. Data retention and deletion

Your locally saved bookmarks, folders, notes, recent history, and preferences remain on your device until you delete them within the app, clear the app's storage in Android System Settings, or uninstall the application. Uninstalling the app removes its app-private local SQLite databases, subject to standard Android device backup settings if enabled by the user.

## 6. Security

The bundled legal reference database is opened in read-only mode during normal app operation, strictly separated from your private local user database. Users should install and update the application only from official distribution channels such as Google Play.

## 7. Children's privacy

ChittorTech IPC BNS Guide is a general legal-reference tool intended for adults, students, and legal/law-enforcement researchers, and is not specifically directed at children. Because the offline release does not collect personal information, no personal data from children is knowingly collected or stored.

## 8. External sources and accuracy

Statutory references are compiled from publicly available Government of India publications (such as India Code, Gazette of India, and NCRB Sankalan references) for informational purposes only. ChittorTech is not affiliated with, endorsed by, or acting on behalf of the Government of India, any state government, or any police department.

## 9. Changes to this policy

We may update this policy as application features or legal requirements change. Any updated version will be published at the public Privacy Policy URL with a revised effective date.

## 10. Contact

For questions about privacy or data handling, contact:

**ChittorTech**  
Email: [contact@chittortech.in](mailto:contact@chittortech.in)  
Website: [https://chittortech.in](https://chittortech.in)

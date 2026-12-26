# Smart Attendance (Attendance Machine)

<img src="docs/icon.png" width="96" align="right" alt="Smart Attendance icon">

**किसी भी Android फ़ोन या टैबलेट को फेस-रिकग्निशन अटेंडेंस मशीन बनाइए, जो सीधे DA Workforce से जुड़ी है।**
Turn any Android phone or tablet into a face-recognition attendance machine connected to DA Workforce.

- डाउनलोड / Download: **[SmartAttendance-1.0.33.apk](https://github.com/datplindia/datpl-software/raw/main/attendance-machine/SmartAttendance-1.0.33.apk)** (Android 8+, ~80 MB)
- मशीन जोड़ने का कोड / pairing code: **DA Workforce → Settings → Attendance → Add machine**
- आज की अटेंडेंस / today's attendance: **DA Workforce → Dashboard → "Attendance today"**

## सुविधाएँ / Features

- **चेहरे से अटेंडेंस**, फ़ोन पर ही (ऑफ़लाइन AI): स्क्रीन पर दिखे सब लोग एक साथ, कहीं भी
- **पहली बार दिखे = IN, आख़िरी बार दिखे = OUT**; दिन भर बार-बार दिखने पर कोई नया पंच नहीं
- **रिसेप्शन मोड**: दिन भर चुप; सिर्फ़ चेक-इन और चेक-आउट पर "ting" और बड़ा ✓। ग्राहकों के चेहरों पर कोई बॉक्स नहीं; कोई न दिखे तो स्क्रीन धीमी
- **RFID / NFC कार्ड** (फ़ोन का NFC या USB 13.56 MHz रीडर) और **PIN**; कर्मचारी-स्तर पर FACE+CARD जैसे दो-तरीके
- **DA Workforce में अपने-आप**: attendance_events + attendance_days, लंच कटौती (डिफ़ॉल्ट 1 घंटा), ओवरटाइम Pending में (Payroll में Approve करने पर सैलरी में)
- **QR अटेंडेंस**: चेहरा न पहचाने तो "QR attendance" दबाएँ, अपने DA Workforce ऐप → Scan से स्कैन करें
- **अभिवादन**: पहली एंट्री पर "Good morning Babu!" (मोनिका की आवाज़); जन्मदिन/सालगिरह पर बधाई-स्क्रीन और धुन
- **ख़ुद अपडेट**: नया वर्ज़न यहाँ डालते ही मशीन पर "New update" आता है; एडमिन PIN → Update now
- **ग़लत नाम?** ✓ के साथ "Not you? Use PIN" — 10 सेकंड में एंट्री रद्द, फिर PIN से सही एंट्री
- **Battery alert**: battery कम हो या charger बंद हो तो स्क्रीन के नीचे बड़ी पट्टी, ताकि सबको दिखे
- **इंटरनेट न हो तब भी** अटेंडेंस; नेट आते ही सिंक
- **किओस्क मोड**: मशीन पर सिर्फ़ यही ऐप; फ़ोन की ग़लत घड़ी का अपने-आप सुधार
- सिर्फ़ इंग्लिश UI

## सेटअप 5 कदम / Setup in 5 steps

1. APK फ़ोन/टैबलेट में डालें → install (Unknown apps को Allow) → कैमरा अनुमति दें।
2. DA Workforce → **Settings → Attendance → Add machine** → 6 अंकों का कोड (30 मिनट वैध)।
3. ऐप में कोड डालें → **Pair** → 6 अंकों का **एडमिन PIN** बनाएँ।
4. एडमिन (कंपनी का नाम लंबा दबाएँ) → **Employees** → नाम → **Face → Enrol** (5 फ़ोटो अपने-आप)। चाहें तो **Card** और **PIN** भी।
5. मशीन को आँख की ऊँचाई (150–160 cm) पर लगाएँ, चेहरे पर सामने से रोशनी हो। Samsung पर **Settings → Battery → Battery protection → Maximum (80%)**।

नया वर्ज़न पुराने के ऊपर ही install करें (uninstall नहीं), ताकि पेयरिंग और डेटा बना रहे।
Install new versions over the old one (do not uninstall) to keep pairing and data.

## हार्डवेयर / Hardware (लगभग ₹13,000–20,000)

8–10" Android टैबलेट (या NFC वाला फ़ोन) · 13.56 MHz USB HID कार्ड रीडर (अगर NFC नहीं) · PD पास-थ्रू USB-C हब · 20–25 W चार्जर · LED पट्टी · acrylic/ACP केस (कैमरा-छेद 12–15 mm, "TAP CARD" ज़ोन, हवा के छेद, ताला)।

## वर्ज़न / Versions

| वर्ज़न | मुख्य बदलाव |
|---|---|
| 1.0.33 | हर check-out पर ✓; 'Already marked'; 'Checking, hold still'; कई फ़्रेम से पहचान |
| 1.0.32 | Goodbye शिफ्ट अंत से 30 मिनट पहले से |
| 1.0.31 | हर कर्मचारी की अपनी शिफ्ट |
| 1.0.30 | सोई स्क्रीन फिर जागती है (1.0.29 का बग) |
| 1.0.29 | बैटरी/गर्मी बचत; बैटरी रिपोर्ट |
| 1.0.28 | तेज़ पहचान; अंधेरे में स्क्रीन लाइट |
| 1.0.27 | खाली कमरे में नकली चेहरा अनदेखा |
| 1.0.26 | IN/OUT/Break बटन हटाए; अपने-आप QR ठीक; archived छिपे |
| 1.0.25 | तेज़ फेस पहचान |
| 1.0.24 | दूरी की सीमा; एडमिन QR लॉगिन |
| 1.0.23 | First In – Last Out; बीच में 'Attendance marked' |
| 1.0.22 | स्वाभाविक आवाज़; Female/Male आवाज़ Workforce से |
| 1.0.21 | वॉइस पैकेज बटन सिर्फ़ नई लाइनों पर; Test voice हर बार अलग लाइन; अनपेयर्ड फ़ोन की चेतावनी |
| 1.0.20 | मशीन के सारे स्विच Workforce से; अपने-आप QR सिर्फ़ आने/जाने के समय |
| 1.0.19 | फ़ोन की आवाज़ डिफ़ॉल्ट बंद, Test voice में जाँच |
| 1.0.18 | मोनिका की आवाज़ ठीक, पूरा वॉइस पैकेज, अपने-आप QR |
| 1.0.17 | आवाज़ की लाइनें Workforce (Machine voice) से, वहीं सुनें और बदलें |
| 1.0.16 | Battery कम / charger बंद की चेतावनी आवाज़ में भी |
| 1.0.15 | अभिवादन में Nickname; आवाज़/जन्मदिन के स्विच Workforce से |
| 1.0.14 | ऐप वर्ज़न स्क्रीन पर और एडमिन में दिखता है |
| 1.0.13 | QR अटेंडेंस, आवाज़ में अभिवादन, जन्मदिन/सालगिरह, Workforce से Update now |
| 1.0.12 | PIN एंट्री में सिर्फ़ कर्मचारी नंबर (1 = DAT-001), बड़े नंबर बटन, PIN से पहले नाम |
| 1.0.11 | बड़ा PIN बटन, "Not you? Use PIN" (ग़लत नाम रद्द), ऐप ख़ुद अपडेट (GitHub से) |
| 1.0.10 | बड़ा battery alert: battery कम (लाल), charger बंद (पीला), चार्जिंग (हरा); एडमिन में सेटिंग |
| 1.0.9 | 10 सेकंड तक कोई न दिखे तो स्क्रीन बंद (काली), चेहरा दिखते ही चालू; बैटरी बचत |
| 1.0.8 | एक व्यक्ति = एक नाम (सख़्त मिलान); रिसेप्शन मोड: ting + बड़ा ✓ सिर्फ़ IN/OUT पर, बाकी चुप; स्क्रीन धीमी |
| 1.0.6 | पहली बार दिखे = IN, आख़िरी बार दिखे = OUT |
| 1.0.5 | स्क्रीन पर एक साथ कई लोगों की अटेंडेंस |
| 1.0.3 | पूरा ऐप इंग्लिश में |

[`version.json`](version.json) में ताज़ा वर्ज़न, डाउनलोड लिंक और SHA-256 है।

## कैसे बना है / How it is built

| हिस्सा | कहाँ |
|---|---|
| Android ऐप (Kotlin, Jetpack Compose, CameraX, ML Kit, TFLite MobileFaceNet, Room) | सोर्स कोड प्राइवेट रिपॉज़िटरी `datplindia/da-workforce`, ब्रांच `attendance-machine` |
| सर्वर | Supabase प्रोजेक्ट `da-workforce`: टेबल `bio_*`, Edge Function `bio-device`, RPC `bio_create_device` / `bio_repair_device` |
| Workforce से जोड़ | ट्रिगर `bio_bridge_punch` → `attendance_events`; `bio_recompute_attendance_day` → `attendance_days` + `overtime_entries` |

चेहरे की फ़ोटो नहीं, सिर्फ़ गणितीय वेक्टर (embedding) सर्वर पर रहता है। कर्मचारियों से लिखित सहमति लें (DPDP Act 2023)।
Only a numeric face vector (no photo) is stored. Take written consent from staff (DPDP Act 2023).

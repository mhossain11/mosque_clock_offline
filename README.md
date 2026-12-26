# Mosque Clock

## Chalano

Zip kholar por `mosque_clock` folder-er **vitore** chalan:

```bash
flutter create --org com.example --platforms android .   # baki file toiri hobe, amader file thakbe
rm test/widget_test.dart        # Windows: del test\widget_test.dart
flutter pub get
flutter test
flutter run
flutter build apk --release
```

## Device-e set kora

1. APK install kore app ekbar khulun.
2. Settings: screen long press, ba remote-er OK/Menu button. PIN `1234` (age bodlan).
3. "অটো চালুর অনুমতি দিন" chapun ebong permission din.
4. Device restart kore dekhun app nije khule kina.
5. Na khulle `AndroidManifest.xml`-er HOME intent-filter uncomment kore app-ke Home app banan.
6. TV lomba kore jhulano holeo chobi kaat thakle, Settings-er "স্ক্রিন ঘোরান" use korun.

## Age miliye nin

- Jamat time, nishiddho somoy-er minute: imam/committee.
- Mosjid-er latitude/longitude.
- Hijri date (chad dekha onujayi -2..+2 din).
- Sosta TV box-e battery na thakle current jawar por somoy vul hote pare.

Font: Hind Siliguri, Amiri (SIL Open Font License).

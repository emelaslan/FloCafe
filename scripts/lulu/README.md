# FloCafe Lulu Edition — التحديث والبناء التلقائي بدون أوامر

هذا المستودع هو نسخة خاصة (`Fork`) من `FreeOpenSourcePOS/FloCafe` مزودة بنظام تحديث وبناء تلقائي بالكامل بدون الحاجة لتشغيل أي أوامر:

## كيف يعمل التحديث التلقائي؟
1. **المزامنة اليومية (`lulu-sync-upstream.yml`):**
   - يعمل تلقائياً كل يوم الساعة **08:00 صباحاً بتوقيت إسطنبول** (أو بضغطة زر **Run workflow** من تبويب **Actions** على GitHub).
   - يسحب أحدث التحديثات من `FreeOpenSourcePOS/FloCafe` ويدمجها مع أي تعديلات خاصة بنا.
   - لو حدث تعارض نادر، يوقف الدمج بأمان ويفتح **Issue** للتنبيه بدون كسر البرنامج.
2. **البناء التلقائي لويندوز (`lulu-win-release.yml`):**
   - عند وجود تحديث جديد (أو عند الضغط على **Run workflow**)، يبني GitHub Actions ملف التثبيت:
     `flocafe-<version>-win-x64.exe` + `latest.yml` + `.blockmap`
   - ويرفعه تلقائياً إلى صفحة **Releases**:
     `https://github.com/emelaslan/FloCafe/releases`
3. **التحديث من داخل برنامج FloCafe:**
   - تم توجيه `electron-updater` عند البناء لمتابعة `emelaslan/FloCafe` بدلاً من المستودع الرسمي، لذلك سيظهر إشعار التحديث داخل البرنامج نفسه بضغطة زر.

## نقل بيانات نسخة Microsoft Store
- السكربت [`migrate-store-data.ps1`](./migrate-store-data.ps1) يأخذ نسخة احتياطية كاملة ويقوم بنسخ قاعدة البيانات (`flo.db`) وملفات الإعدادات والأمان من مجلد المتجر إلى `%APPDATA%\flo-desktop`.

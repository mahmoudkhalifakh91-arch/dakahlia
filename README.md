# الدقهلية للدواجن — نظام البوابة والمخازن

## الرفع على Vercel

**من GitHub:** ارفع محتويات هذا المجلد إلى مستودع جديد، ثم من Vercel اختر Add New > Project واستورده واضغط Deploy.

**من جهازك (يحتاج Node.js):** افتح الطرفية داخل هذا المجلد ونفّذ:

    npx vercel --prod

الإعدادات موجودة في `vercel.json`، فلا تغيّر شيئاً. أول بناء يستغرق عدة دقائق.

## إعداد Firebase (مرة واحدة) — مشروع dakahlia-werehouse

1. Authentication > Get started > Sign-in method > فعّل Email/Password.
2. Authentication > Users > Add user:
   - Email: `admin@dakahlia-werehouse.firebaseapp.com`
   - كلمة مرور قوية من اختيارك (6 أحرف على الأقل).
3. Firestore Database > Create database > Production mode (اختر موقعاً قريباً مثل europe-west).
4. Firestore > Rules: امسح الموجود والصق محتوى `firestore.rules` ثم Publish.
5. ارفع المشروع على Vercel وادخل باسم المستخدم `admin` وكلمة المرور التي اخترتها.
6. من شاشة الصلاحيات أضف حسابات الأمن والمخازن.

ملاحظة: صلاحيات الأعمدة تطبقها واجهة التطبيق؛ قواعد Firestore تسمح لأي مستخدم نشط بتعديل السجلات.

## ربط Google Sheet

1. افتح https://sheets.new وسمِّ الشيت.
2. Extensions > Apps Script، امسح الموجود والصق `google_apps_script/Code.gs` ثم Save.
3. اختر الدالة `authorize` واضغط Run ووافق على الصلاحيات.
4. Deploy > New deployment > Web app: Execute as = Me ، Who has access = Anyone.
5. انسخ اللينك المنتهي بـ /exec وضعه في التطبيق (شاشة Google Sheet) من حساب المدير.

الشيت نسخة للعرض: أي تعديل يدوي فيه يتمسح مع أول حفظ من التطبيق.

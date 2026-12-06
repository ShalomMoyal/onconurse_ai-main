# העלאה לאוויר – OncoNurse AI

## 1. הכנות (פעם אחת)
1. חשבון OpenAI עם מפתח API ואשראי טעון: https://platform.openai.com/api-keys
2. חשבון GitHub, והעלאת הפרויקט למאגר פרטי (Private).
3. חשבון ב-Render: https://render.com
4. מפתח גישה לאפליקציה: מחרוזת אקראית של 24 תווים ומעלה. אפשר ליצור עם `openssl rand -hex 16`.

## 2. השרת ב-Render
1. בתיקיית `server` הריצי `npm install` פעם אחת ועדכני את `package-lock.json`, ואז עשי commit ו-push.
2. ב-Render: New > Blueprint > בחרי את המאגר. הקובץ `render.yaml` מגדיר הכול.
3. מזינות שני סודות: `OPENAI_API_KEY` ו-`APP_ACCESS_KEY` (המפתח מסעיף 1).
4. אחרי הבנייה תקבלי כתובת כמו `https://onconurse-gateway.onrender.com`. פתחי `/health` בדפדפן, אמורה להופיע `{"status":"ok"}`.

הערה: בתוכנית החינמית השרת "נרדם" אחרי חוסר פעילות, והבקשה הראשונה יכולה לקחת כדקה.

## 3. בניית האפליקציה לאנדרואיד
```
flutter pub get
flutter build apk --release \
  --dart-define=AI_GATEWAY_URL=https://onconurse-gateway.onrender.com \
  --dart-define=APP_ACCESS_KEY=המפתח_שלך
```
הקובץ ייווצר ב-`build/app/outputs/flutter-apk/app-release.apk`. מעבירים אותו לטלפון ומתקינים (נדרש לאשר התקנה ממקור לא מוכר).

## 4. בדיקה
1. בצ'אט: שאלי שאלה כללית ובדקי שמגיעה תשובה.
2. בספרייה: הוסיפי מסמך, לחצי "חילוץ תרופות למאגר", עברי על הרשימה והוסיפי.
3. אם מופיעה "אין הרשאה לשרת": המפתח באפליקציה שונה מ-`APP_ACCESS_KEY` בשרת.

## אבטחה
- מפתח הגישה נכלל בקובץ ה-APK ואפשר לחלץ אותו. זה מתאים לשימוש אישי, ולא להפצה רחבה. להפצה נדרש אימות משתמשים.
- אל תעלי מסמכים עם פרטים מזהים של מטופלים. הקבצים נשלחים ל-OpenAI.

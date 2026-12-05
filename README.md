# সরকারি সেবা সহায়ক (Govt Service Assistant) — নতুন সেটআপ

পুরোনো প্রজেক্ট বাদ দিয়ে নতুন ডেটাবেস স্কিমা এবং প্রদত্ত সার্ভিস কনফিগারেশন নিয়ে প্রস্তুত করা হয়েছে।

## সংযুক্ত সার্ভিস কনফিগারেশন (`lib/config/app_config.dart`)
- **Supabase:** Project ID `tmqmpqkbgwileouiglpi`, URL `https://tmqmpqkbgwileouiglpi.supabase.co`, Publishable Key সংযুক্ত; PostgreSQL, Auth, Realtime ও Edge Functions সাপোর্ট।
- **Firebase Push:** Project `prism-3dad7`, Package `com.prism.intelligence`, Sender ID `1023089072652`, Edge Function `prism-send-push`, সাউন্ড `app/src/main/res/raw/prism_notify.wav`।
- **Cloudinary:** Cloud Name `awxusvtg`, Upload Preset `prism_unsigned`, Folder `prism`, Endpoint `https://api.cloudinary.com/v1_1/awxusvtg/image/upload`।
- **Notification Types:** New Message, Connection Request, Connection Accepted, New Interaction, Online Activity, Security Alert, System Notification।

## নতুন ডেটাবেস চালু করার ধাপ
1. Supabase Dashboard (`tmqmpqkbgwileouiglpi`) -> **SQL Editor**-এ গিয়ে `supabase/schema_and_seed.sql` চালান।
2. Android-এ Push Sound ও `google-services.json` ব্যবহারের জন্য `android/app/google-services.json` এবং `android/app/src/main/res/raw/prism_notify.wav` যথাস্থানে রাখুন।
3. `flutter pub get` ও `flutter run` দিয়ে অ্যাপ চালু করুন।

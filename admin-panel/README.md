# MAHARAT O NIAZ Admin Panel

پنل مدیریت وب مهارت و نیاز؛ بخشی از مخزن یکپارچه مهارت و نیاز در مسیر `admin-panel/`.

## فناوری‌ها
- React + TypeScript + Vite
- Supabase Auth با ورود ایمیل و رمز عبور
- کنترل عضویت و مجوزها از طریق `admin_members` و تابع `admin_has_permission`

## اجرای توسعه
1. فایل `.env.example` را به `.env.local` کپی کنید.
2. مقدارهای `VITE_SUPABASE_URL` و `VITE_SUPABASE_PUBLISHABLE_KEY` را تنظیم کنید.
3. `npm install` و سپس `npm run dev` را اجرا کنید.

هرگز کلید service-role یا secret سوپابیس را در فرانت‌اند قرار ندهید. کلید publishable برای استفاده مرورگر طراحی شده است.

## وضعیت فعلی
این نسخه شامل اسکلت ورود، بررسی عضویت مدیر و کنترل مجوز داشبورد است. صفحات واقعی مدیریت کاربران، استادکاران و پروژه‌ها هنوز تکمیل نشده‌اند.

## امنیت
- دسترسی مدیریتی از جدول `public.admin_members` و تابع `admin_has_permission` بررسی می‌شود.
- جدول خصوصی `public.profiles` و شماره تلفن کاربران نباید برای دسترسی عمومی باز شوند.
- تغییرات دیتابیس فقط پس از بررسی migrationهای واقعی و وضعیت زنده انجام شوند؛ هرگز روی دیتابیس production دستور reset یا replay کورکورانه اجرا نکنید.
- فقط کلید عمومی Supabase مجاز است در build مرورگر استفاده شود.

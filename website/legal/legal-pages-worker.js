const SUPABASE_URL = "https://lvadrcplahdvfwrunkce.supabase.co";
const SUPABASE_PUBLIC_KEY = "sb_publishable_q14BdoqW6BBRrfGoGoyoUw_ig9AIHoc";
async function latestRelease() {
  const response = await fetch(SUPABASE_URL + "/rest/v1/app_releases?select=version,build_number,release_notes,object_path,file_size,published_at&is_current=eq.true&limit=1", {
    headers: { "apikey": SUPABASE_PUBLIC_KEY, "authorization": "Bearer " + SUPABASE_PUBLIC_KEY }
  });
  if (!response.ok) throw new Error("release lookup failed");
  const rows = await response.json();
  return rows[0] || null;
}

// Legal page source files are maintained in this repository under website/legal/.
// Keep these embedded copies synchronized with privacy.html and terms.html.
const PAGES = {
  "/privacy": "<!doctype html>\n<html lang=\"fa\" dir=\"rtl\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><meta name=\"description\" content=\"سیاست حفظ حریم خصوصی مهارت و نیاز؛ اطلاعات دریافتی، نحوه استفاده، نگهداری و حقوق کاربران در برنامه.\"><link rel=\"canonical\" href=\"https://maharatoniaz.ir/privacy\"><meta name=\"robots\" content=\"index,follow\"><title>سیاست حفظ حریم خصوصی | مهارت و نیاز</title><style>body{font-family:Tahoma,Arial,sans-serif;line-height:2;color:#172b3a;max-width:850px;margin:32px auto;padding:0 18px}h1,h2{color:#17324d}a{color:#1769aa}.note{background:#f3f6f8;padding:14px;border-radius:10px}</style></head><body>\n<h1>سیاست حفظ حریم خصوصی مهارت و نیاز</h1><p>آخرین به‌روزرسانی: ۲۱ آذر ۱۴۰۵ | نسخه ۱.۰.۰</p>\n<p>مهارت و نیاز برای ارتباط کاربران با استادکاران و معرفی خدمات و مهارت‌ها طراحی شده است. این سند توضیح می‌دهد چه اطلاعاتی در نسخه فعلی برنامه دریافت می‌شود و چگونه از آن استفاده می‌کنیم.</p>\n<h2>۱. اطلاعاتی که دریافت می‌کنیم</h2><ul><li>شماره تلفن همراه برای ورود و تأیید هویت از طریق رمز یک‌بارمصرف.</li><li>اطلاعاتی که در پروفایل وارد می‌کنید، مانند نام نمایشی، شهر، عنوان شغلی، دسته‌بندی تخصص، سابقه و توضیحات معرفی.</li><li>تصویر پروفایل و تصاویر نمونه‌کارهایی که استادکار بارگذاری می‌کند.</li><li>اطلاعات درخواست خدمات، مانند عنوان، توضیحات، شهر، دسته‌بندی و تصاویر پیوست‌شده.</li><li>سوابق پذیرش شرایط استفاده و این سیاست، شامل شماره نسخه سند و زمان ثبت پذیرش.</li></ul>\n<h2>۲. نحوه استفاده</h2><p>اطلاعات برای ایجاد و مدیریت حساب، احراز شماره تلفن، نمایش پروفایل استادکاران، جست‌وجوی خدمات، ثبت و پیگیری درخواست‌ها، حفظ امنیت و رسیدگی به تخلفات یا مشکلات فنی استفاده می‌شود.</p>\n<h2>۳. اطلاعات عمومی و خصوصی</h2><p>نام نمایشی، شهر، اطلاعات حرفه‌ای و تصاویر نمونه‌کار استادکار ممکن است در بخش‌های عمومی برنامه به دیگر کاربران نمایش داده شود. شماره تلفن و اطلاعات حساب برای عموم نمایش داده نمی‌شود. درخواست‌های کاری و تصاویر پیوست آن‌ها برای عموم منتشر نمی‌شوند و دسترسی به آن‌ها تابع مجوزهای حساب و سامانه است. پیش از بارگذاری تصویر، از نداشتن اطلاعات حساس یا تصویر اشخاص بدون رضایت آنان اطمینان حاصل کنید.</p>\n<h2>۴. نگهداری و ارائه‌دهندگان زیرساخت</h2><p>برای احراز هویت، پایگاه داده و نگهداری فایل‌ها از خدمات زیرساختی Supabase استفاده می‌شود و صفحات عمومی اسناد ممکن است از زیرساخت Cloudflare ارائه شوند. این ارائه‌دهندگان داده را در چارچوب خدمات فنی خود پردازش می‌کنند. محل پردازش یا نگهداری داده می‌تواند خارج از محل زندگی شما باشد.</p>\n<h2>۵. اشتراک‌گذاری اطلاعات</h2><p>مهارت و نیاز اطلاعات شخصی کاربران را برای فروش یا تبلیغات به اشخاص ثالث نمی‌فروشد. اطلاعات فقط در حد لازم برای ارائه قابلیت‌های برنامه، انجام درخواست‌های کاربر، رعایت الزامات قانونی یا حفاظت از حقوق و امنیت کاربران ممکن است در اختیار اشخاص مجاز یا ارائه‌دهندگان زیرساخت قرار گیرد.</p>\n<h2>۶. امنیت و مدت نگهداری</h2><p>از کنترل‌های دسترسی و تدابیر فنی متناسب برای محافظت از اطلاعات استفاده می‌شود؛ با این حال هیچ روش انتقال یا نگهداری اطلاعات در اینترنت امنیت مطلق را تضمین نمی‌کند. اطلاعات تا زمانی که برای ارائه خدمات، مدیریت حساب، رسیدگی به اختلافات یا رعایت الزامات قانونی لازم باشد نگهداری می‌شود.</p>\n<h2>۷. انتخاب‌ها و درخواست‌های کاربر</h2><p>کاربر باید اطلاعات صحیح و مجاز ارائه کند و می‌تواند اطلاعات قابل ویرایش پروفایل خود را در برنامه اصلاح کند. درخواست دسترسی، اصلاح یا حذف اطلاعات باید از طریق راه ارتباطی رسمی مهارت و نیاز ثبت شود؛ ممکن است حذف برخی اطلاعات به دلیل تعهدات قانونی یا ضرورت رسیدگی به سوابق تراکنش‌ها و اختلافات محدود شود.</p>\n<h2>۸. تغییرات این سیاست</h2><p>ممکن است این سیاست با توسعه خدمات به‌روزرسانی شود. شماره نسخه و تاریخ آخرین تغییر در همین صفحه درج می‌شود و در صورت تغییرات اساسی، ممکن است پذیرش مجدد در برنامه درخواست شود.</p>\n<h2>۹. تماس درباره حریم خصوصی</h2><p>برای پرسش‌ها یا درخواست‌های مربوط به حریم خصوصی، از طریق ایمیل <a href=\"mailto:maharatoniaz@gmail.com\">maharatoniaz@gmail.com</a> با پشتیبانی مهارت و نیاز تماس بگیرید.</p>\n<p class=\"note\">این سند شرح رویه فعلی برنامه است و جایگزین مشاوره حقوقی نیست.</p><p><a href=\"/terms\">مشاهده شرایط و قوانین استفاده</a></p></body></html>",
  "/terms": "<!doctype html>\n<html lang=\"fa\" dir=\"rtl\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><meta name=\"description\" content=\"شرایط و قوانین استفاده از سامانه مهارت و نیاز؛ ضوابط ثبت‌نام، معرفی استادکاران، ارتباط کاربران و استفاده از خدمات.\"><link rel=\"canonical\" href=\"https://maharatoniaz.ir/terms\"><meta name=\"robots\" content=\"index,follow\"><title>شرایط و قوانین استفاده | مهارت و نیاز</title><style>body{font-family:Tahoma,Arial,sans-serif;line-height:2;color:#172b3a;max-width:850px;margin:32px auto;padding:0 18px}h1,h2{color:#17324d}a{color:#1769aa}.note{background:#f3f6f8;padding:14px;border-radius:10px}</style></head><body>\n<h1>شرایط و قوانین استفاده از مهارت و نیاز</h1><p>آخرین به‌روزرسانی: ۲۱ آذر ۱۴۰۵ | نسخه ۱.۰.۰</p>\n<p>با ایجاد حساب یا استفاده از قابلیت‌های نیازمند ورود در مهارت و نیاز، این شرایط را می‌پذیرید. اگر با آن موافق نیستید، از ثبت‌نام و استفاده از قابلیت‌های حساب‌محور خودداری کنید.</p>\n<h2>۱. ماهیت خدمات</h2><p>مهارت و نیاز بستری برای معرفی مهارت‌ها و خدمات استادکاران، جست‌وجوی متخصصان و ارتباط کاربران برای درخواست خدمات است. مهارت و نیاز در نسخه فعلی نقش بستر معرفی و ارتباط را دارد و طرف قرارداد اجرای کار میان کاربر و استادکار نیست؛ مگر آنکه در آینده قابلیت یا قرارداد جداگانه‌ای صراحتاً اعلام شود.</p>\n<h2>۲. ثبت‌نام و حساب کاربری</h2><ul><li>برای ورود، شماره تلفن همراه باید با رمز یک‌بارمصرف تأیید شود.</li><li>اطلاعات ثبت‌شده باید صحیح، به‌روز و متعلق به خودتان یا دارای مجوز استفاده باشد.</li><li>مسئولیت حفظ دسترسی به تلفن و کدهای ورود بر عهده شماست. کد یک‌بارمصرف را در اختیار دیگران قرار ندهید.</li><li>هر شخص مسئول فعالیت‌هایی است که از طریق حساب او انجام می‌شود؛ مگر آنکه استفاده غیرمجاز را به‌موقع گزارش کرده باشد.</li></ul>\n<h2>۳. تعهدات کاربران و استادکاران</h2><p>کاربران و استادکاران متعهدند با احترام و حسن‌نیت رفتار کنند، اطلاعات گمراه‌کننده ارائه ندهند، قوانین جاری را رعایت کنند و از برنامه برای کلاهبرداری، تهدید، آزار، تبعیض، ارسال محتوای غیرقانونی یا نقض حقوق دیگران استفاده نکنند.</p>\n<h2>۴. محتوای ارسالی</h2><p>مسئولیت متن‌ها، تصاویر، مدارک و سایر محتوایی که بارگذاری می‌کنید بر عهده شماست. باید حق انتشار آن را داشته باشید و از بارگذاری اطلاعات محرمانه، تصاویر اشخاص بدون رضایت یا محتوای ناقض حقوق دیگران خودداری کنید. با بارگذاری محتوا، به مهارت و نیاز اجازه می‌دهید آن را صرفاً برای نمایش و ارائه قابلیت‌های مرتبط با برنامه میزبانی و پردازش کند.</p>\n<h2>۵. ارتباط و توافق بر سر انجام کار</h2><p>کاربر و استادکار باید پیش از شروع کار درباره شرح خدمات، مبلغ، زمان، کیفیت، ضمانت و سایر جزئیات به‌صورت روشن توافق کنند. بررسی سوابق یا اطلاعات نمایشی در برنامه به‌تنهایی تضمین‌کننده صلاحیت، کیفیت کار یا نتیجه معامله نیست. هر طرف باید پیش از توافق، هویت و جزئیات کار را مستقلاً بررسی کند.</p>\n<h2>۶. هزینه‌ها و پرداخت</h2><p>در نسخه فعلی، مهارت و نیاز پرداخت آنلاین یا کیف پول فعال برای تسویه خدمات را به‌عنوان قابلیت در دسترس معرفی نمی‌کند. هرگونه تغییر در روش دریافت هزینه یا پرداخت، با اعلام شرایط جداگانه انجام خواهد شد. پرداخت مستقیم میان طرفین تابع توافق خود آن‌ها و قوانین مربوط است.</p>\n<h2>۷. محدودسازی یا تعلیق حساب</h2><p>در صورت مشاهده تخلف، گزارش معتبر، خطر برای کاربران، سوءاستفاده یا الزام قانونی، مهارت و نیاز می‌تواند دسترسی به برخی قابلیت‌ها یا حساب را بررسی، محدود یا تعلیق کند. در صورت امکان، علت اقدام و راه پیگیری به کاربر اعلام خواهد شد.</p>\n<h2>۸. دسترس‌پذیری و مسئولیت</h2><p>ممکن است خدمات به دلیل نگهداری، اختلال اینترنت، مشکلات ارائه‌دهندگان زیرساخت یا عوامل خارج از کنترل موقتاً در دسترس نباشد. مهارت و نیاز تلاش متعارف برای پایداری و امنیت خدمات انجام می‌دهد، اما دسترسی بدون وقفه یا نبود خطا را تضمین نمی‌کند. مسئولیت اجرای توافق و کیفیت خدمت میان کاربر و استادکار بر عهده طرفین همان توافق است.</p>\n<h2>۹. مالکیت فکری</h2><p>نام، نشان، طراحی و اجزای نرم‌افزاری مهارت و نیاز متعلق به صاحبان حقوق آن است. استفاده از آن‌ها بدون اجازه مجاز نیست. حقوق محتوای بارگذاری‌شده متعلق به ارسال‌کننده یا صاحب قانونی آن باقی می‌ماند.</p>\n<h2>۱۰. تغییر شرایط</h2><p>شرایط ممکن است با توسعه برنامه تغییر کند. نسخه و تاریخ آخرین به‌روزرسانی در این صفحه درج می‌شود. تغییرات اساسی ممکن است مستلزم پذیرش مجدد در برنامه باشد.</p>\n<h2>۱۱. قانون حاکم</h2><p>استفاده از مهارت و نیاز تابع قوانین و مقررات لازم‌الاجرای جمهوری اسلامی ایران است. هیچ‌یک از مفاد این سند حقوق آمره و قانونی کاربران را سلب نمی‌کند.</p>\n<h2>۱۲. ارتباط با مهارت و نیاز</h2><p>برای پیگیری مسائل مربوط به استفاده از برنامه، از طریق ایمیل <a href=\"mailto:maharatoniaz@gmail.com\">maharatoniaz@gmail.com</a> با پشتیبانی مهارت و نیاز تماس بگیرید.</p>\n<p class=\"note\">این سند برای توضیح قواعد استفاده از نسخه فعلی تهیه شده و جایگزین مشاوره حقوقی نیست.</p><p><a href=\"/privacy\">مشاهده سیاست حفظ حریم خصوصی</a></p></body></html>"
};

const HOME = `<!doctype html>
<html lang="fa" dir="rtl">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#102a43">
<meta name="description" content="مهارت و نیاز، بازارگاه آنلاین معرفی استادکاران و جست‌وجوی متخصصان خدمات فنی، تعمیرات خودرو، ساختمان، تراشکاری و لوازم یدکی در ایران؛ بستری برای بررسی مهارت‌ها و ارتباط مستقیم کاربران با متخصصان.">
<meta name="keywords" content="مهارت و نیاز, MAHARAT O NIAZ, استادکار, استادکاران, جستجوی استادکار, خدمات فنی, تعمیرکار, متخصص خدمات, خدمات ساختمانی">
<meta name="robots" content="index,follow,max-image-preview:large">
<link rel="canonical" href="https://maharatoniaz.ir/">
<meta property="og:type" content="website">
<meta property="og:locale" content="fa_IR">
<meta property="og:site_name" content="مهارت و نیاز | MAHARAT O NIAZ">
<meta property="og:title" content="مهارت و نیاز | جست‌وجو و معرفی استادکاران">
<meta property="og:description" content="بازارگاه آنلاین مهارت و نیاز برای معرفی استادکاران، جست‌وجوی متخصصان خدمات فنی و ارتباط کاربران با نیروهای ماهر در ایران.">
<meta property="og:url" content="https://maharatoniaz.ir/">
<meta name="twitter:card" content="summary">\n<meta name="twitter:title" content="مهارت و نیاز | معرفی استادکاران و خدمات فنی">\n<meta name="twitter:description" content="جست‌وجوی استادکاران و متخصصان خدمات فنی، خودرو، ساختمان، تراشکاری و لوازم یدکی در مهارت و نیاز.">
<title>مهارت و نیاز (MAHARAT O NIAZ) | جست‌وجو و معرفی استادکاران</title>
<link rel="icon" type="image/png" sizes="512x512" href="/favicon.png">
<link rel="apple-touch-icon" sizes="512x512" href="/favicon.png">
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"Organization","name":"مهارت و نیاز","alternateName":["MAHARAT O NIAZ"],"url":"https://maharatoniaz.ir/","email":"maharatoniaz@gmail.com","description":"بستری برای معرفی استادکاران و ارتباط کاربران با متخصصان خدمات مختلف در ایران.","inLanguage":"fa-IR"}
</script>
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"WebSite","name":"مهارت و نیاز","alternateName":"MAHARAT O NIAZ","url":"https://maharatoniaz.ir/","inLanguage":"fa-IR"}
</script>
<script type="application/ld+json">
{"@context":"https://schema.org","@type":"WebPage","name":"مهارت و نیاز | معرفی استادکاران و خدمات فنی","description":"بازارگاه آنلاین معرفی استادکاران و جست‌وجوی متخصصان خدمات فنی، خودرو، ساختمان، تراشکاری و لوازم یدکی در ایران.","url":"https://maharatoniaz.ir/","inLanguage":"fa-IR","isPartOf":{"@type":"WebSite","name":"مهارت و نیاز","url":"https://maharatoniaz.ir/"}}
</script>
<style>
:root{--navy:#102a43;--blue:#176b87;--teal:#20a38a;--ink:#243b53;--muted:#627d98;--paper:#f5f8fb;--line:#e3ebf2}
*{box-sizing:border-box}html{scroll-behavior:smooth}body{margin:0;font-family:Tahoma,Arial,sans-serif;color:var(--ink);line-height:2;background:#fff}
a{color:inherit;text-decoration:none}.wrap{width:min(1120px,calc(100% - 40px));margin:auto}
header{background:rgba(255,255,255,.96);border-bottom:1px solid var(--line);position:sticky;top:0;z-index:5;backdrop-filter:blur(10px)}
nav{height:76px;display:flex;align-items:center;justify-content:space-between;gap:24px}
.brand{display:flex;align-items:center;gap:11px;font-size:22px;font-weight:900;color:var(--navy)}
.logo{width:42px;height:42px;flex:0 0 42px;object-fit:contain;border-radius:12px;display:block}
.nav-menu{position:relative}
.menu-trigger{width:46px;height:46px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:5px;border:1px solid #dce6ee;background:#fff;color:var(--navy);padding:0;border-radius:12px;cursor:pointer;transition:.2s}.menu-trigger span{display:block;width:21px;height:2px;border-radius:2px;background:var(--navy);transition:transform .2s,opacity .2s}.menu-trigger[aria-expanded="true"] span:first-child{transform:translateY(7px) rotate(45deg)}.menu-trigger[aria-expanded="true"] span:nth-child(2){opacity:0}.menu-trigger[aria-expanded="true"] span:last-child{transform:translateY(-7px) rotate(-45deg)}
.menu-trigger:hover,.menu-trigger[aria-expanded="true"]{border-color:#9fcfc4;background:#f1faf7}
.menu-panel .menu-web-link{background:#102a43;color:#fff;font-weight:bold;margin:4px 0}.menu-panel .menu-web-link:hover{background:#176b87;color:#fff}
.menu-panel{position:absolute;top:calc(100% + 12px);left:0;right:auto;width:260px;padding:9px;background:#fff;border:1px solid var(--line);border-radius:16px;box-shadow:0 18px 45px #102a4322;display:none;z-index:20}
.menu-panel.open{display:grid;animation:menuIn .16s ease-out}
.menu-panel a{display:flex;align-items:center;padding:11px 13px;border-radius:10px;color:#486581;font-size:14px;transition:background .15s,color .15s}
.menu-panel a:hover,.menu-panel a:focus-visible{background:#edf7f4;color:#087e70;outline:none}
.menu-panel .menu-divider{height:1px;background:var(--line);margin:5px 8px}
@keyframes menuIn{from{opacity:0;transform:translateY(-5px)}to{opacity:1;transform:translateY(0)}}
.nav-cta{background:var(--navy);color:white;padding:9px 18px;border-radius:11px;font-size:13px;white-space:nowrap}
.hero{background:radial-gradient(circle at 12% 20%,#1a789033,transparent 30%),linear-gradient(125deg,#102a43,#174d65 65%,#176b72);color:white;padding:82px 0 76px;overflow:hidden}
.hero-grid{display:grid;grid-template-columns:1.2fr .8fr;align-items:center;gap:54px}
.eyebrow{display:inline-flex;padding:5px 13px;border:1px solid #ffffff55;border-radius:30px;color:#c8f7eb;font-size:13px}
h1{font-size:clamp(32px,5vw,54px);line-height:1.55;margin:18px 0 14px;letter-spacing:-1px}
.hero p{font-size:17px;color:#d7e8f0;max-width:640px;margin:0 0 27px}
.hero-actions{display:flex;gap:12px;flex-wrap:wrap}.btn{display:inline-block;padding:12px 21px;border-radius:12px;font-weight:bold;font-size:14px}
.btn-light{background:#fff;color:var(--navy)}.btn-outline{border:1px solid #ffffff77;color:white}
.visual{position:relative;min-height:300px;display:grid;place-items:center}
.orbit{width:280px;height:280px;border-radius:50%;border:1px solid #ffffff3b;display:grid;place-items:center;box-shadow:0 0 0 28px #ffffff08,0 0 0 58px #ffffff05}
.orbit-core{width:170px;height:170px;border-radius:40px;transform:rotate(-8deg);background:linear-gradient(145deg,#ffffff,#d9f4ed);display:grid;place-items:center;color:var(--navy);font-size:60px;box-shadow:0 25px 65px #061c2b66}
.float{position:absolute;background:white;color:var(--navy);padding:10px 15px;border-radius:13px;box-shadow:0 12px 35px #061c2b44;font-size:13px;font-weight:bold}
.f1{top:25px;right:0}.f2{bottom:35px;left:0}.f3{bottom:0;right:35px}
section{padding:72px 0}.section-head{text-align:center;max-width:700px;margin:0 auto 34px}
.kicker{color:var(--teal);font-size:13px;font-weight:bold}.section-head h2{font-size:29px;color:var(--navy);margin:7px 0}.section-head p{color:var(--muted);margin:0}
.categories{background:var(--paper)}
.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:16px}
.card{background:#fff;border:1px solid var(--line);border-radius:18px;padding:22px;display:flex;gap:15px;align-items:center;min-height:104px;box-shadow:0 5px 18px #102a4308}
.card-icon{width:48px;height:48px;flex:0 0 48px;border-radius:15px;background:#e8f6f3;display:grid;place-items:center;font-size:23px}
.card h3{margin:0;color:var(--navy);font-size:16px}.card p{margin:3px 0 0;color:var(--muted);font-size:12px}
.steps{display:grid;grid-template-columns:repeat(3,1fr);gap:22px}
.step{text-align:center;padding:24px 18px}.num{margin:auto;width:48px;height:48px;border-radius:16px;background:#e5f5f1;color:#087e70;font-size:20px;font-weight:bold;display:grid;place-items:center}
.step h3{color:var(--navy);font-size:17px;margin:12px 0 4px}.step p{font-size:13px;color:var(--muted);margin:0}
.callout{background:linear-gradient(120deg,#e9f7f4,#edf4fa);border:1px solid #dceeea;border-radius:24px;padding:34px;display:flex;justify-content:space-between;align-items:center;gap:20px}
.callout h2{color:var(--navy);margin:0 0 6px;font-size:24px}.callout p{color:var(--muted);margin:0;font-size:14px}.callout a{background:var(--teal);color:white;border-radius:12px;padding:11px 18px;white-space:nowrap;font-size:13px;font-weight:bold}
footer{background:#0d2336;color:#d4e1ea;padding:42px 0 22px}
.foot-grid{display:grid;grid-template-columns:1.3fr .7fr 1fr;gap:30px}.foot-brand{color:white;font-size:20px;font-weight:bold}.foot-grid p,.foot-grid a{font-size:13px;color:#a9bdcc}.foot-grid h3{font-size:14px;color:white;margin:0 0 10px}.foot-links{display:grid;gap:5px}.copyright{border-top:1px solid #ffffff1c;margin-top:28px;padding-top:15px;color:#8ca4b5;font-size:11px}
@media(max-width:760px){.menu-panel{position:absolute;left:0;right:auto;width:min(280px,calc(100vw - 30px))}.hero{padding:55px 0}.hero-grid{grid-template-columns:1fr;gap:15px}.visual{min-height:230px}.orbit{width:210px;height:210px}.orbit-core{width:130px;height:130px;font-size:46px}.cards{grid-template-columns:repeat(2,1fr)}.steps{grid-template-columns:1fr;gap:0}.callout{display:block}.callout a{display:inline-block;margin-top:18px}.foot-grid{grid-template-columns:1fr;gap:18px}section{padding:55px 0}}
@media(max-width:460px){.cards{grid-template-columns:1fr}.wrap{width:min(100% - 30px,1120px)}h1{font-size:31px}.hero p{font-size:15px}}
.download-section{padding:58px 0;background:#f5f8fb}.download-card{display:flex;align-items:center;gap:22px;padding:27px;border:1px solid #dfe9f0;border-radius:22px;background:#fff;box-shadow:0 12px 35px #102a4309}.download-icon{width:66px;height:66px;flex:0 0 66px;border-radius:20px;background:#e8f6f2;color:#13856f;display:grid;place-items:center;font-size:31px}.download-copy{flex:1;min-width:0}.download-copy h2{margin:4px 0;color:var(--navy);font-size:23px}.download-copy p{margin:0;color:var(--muted);font-size:13px}.release-meta{margin-top:10px;color:#365b77;font-size:12px;font-weight:bold}.release-notes{margin-top:5px;color:#718096;font-size:12px;white-space:pre-line}.download-button{display:inline-flex;align-items:center;justify-content:center;background:var(--teal);color:white;padding:13px 20px;border-radius:12px;white-space:nowrap;font-size:14px;font-weight:bold}.download-button.disabled{background:#aab7c4;pointer-events:none}.download-help{margin:12px 4px 0;color:#7a8a9b;font-size:11px}@media(max-width:600px){.download-card{display:grid;grid-template-columns:58px 1fr;gap:13px;padding:18px}.download-icon{width:58px;height:58px;flex-basis:58px}.download-copy h2{font-size:19px}.download-button{grid-column:1/-1;width:100%}}
</style>
</head>
<body>
<header><div class="wrap"><nav>
<a class="brand" href="/"><img class="logo" src="/favicon.png" alt="نشان مهارت و نیاز" width="42" height="42"><span>مهارت و نیاز</span></a>
<div class="nav-menu">
<button class="menu-trigger" id="site-menu-trigger" type="button" aria-label="باز کردن منوی سایت" aria-expanded="false" aria-controls="site-menu-panel"><span></span><span></span><span></span></button>
<div class="menu-panel" id="site-menu-panel" aria-label="منوی اصلی">
<a href="#about">صفحه اصلی و درباره ما</a>
<a href="#categories">حوزه‌های فعالیت</a>
<a href="#how">نحوه استفاده</a>
<a href="#download">دانلود اپلیکیشن اندروید</a>
<a class="menu-web-link" href="/app">ورود به نسخه تحت وب</a>
<div class="menu-divider" aria-hidden="true"></div>
<a href="/terms">شرایط و قوانین</a>
<a href="/privacy">حریم خصوصی</a>
<a href="mailto:maharatoniaz@gmail.com">ارتباط با پشتیبانی</a>
</div></div>
</nav></div></header>
<main>
<section class="hero" id="about"><div class="wrap hero-grid">
<div><span class="eyebrow">مهارت، تخصص، ارتباط</span><h1>مهارت و نیاز؛<br>استادکار ماهرت را پیدا کن.</h1>
<p>مهارت و نیاز بازارگاهی برای معرفی استادکاران و متخصصان خدمات فنی است؛ در حوزه‌هایی مانند خودرو، ساختمان، تراشکاری و لوازم یدکی جست‌وجو کنید، مهارت‌ها و نمونه‌کارها را بررسی کنید و برای انجام خدمات با متخصص موردنظر ارتباط بگیرید.</p>
<div class="hero-actions"><a class="btn btn-light" href="/app">ورود به نسخه تحت وب</a><a class="btn btn-outline" href="#categories">آشنایی با حوزه‌های فعالیت</a></div></div>
<div class="visual" aria-hidden="true"><div class="orbit"><div class="orbit-core">⚒</div></div><div class="float f1">🛠 مهارت و تخصص</div><div class="float f2">📍 جست‌وجوی استادکار</div><div class="float f3">🤝 ارتباط آسان</div></div>
</div></section>
<section class="download-section" id="download"><div class="wrap"><div class="download-card">
<div class="download-icon">⬇</div><div class="download-copy"><span class="kicker">دریافت اپلیکیشن</span><h2>دانلود مستقیم مهارت و نیاز</h2><p>آخرین نسخه رسمی برنامه اندروید را مستقیماً از وب‌سایت مهارت و نیاز دریافت و نصب کنید.</p>
<div id="release-meta" class="release-meta">در حال بررسی آخرین نسخه…</div><div id="release-notes" class="release-notes"></div></div>
<a id="download-button" class="download-button disabled" href="#" aria-disabled="true">در حال دریافت اطلاعات…</a>
</div><p class="download-help">پس از دانلود فایل APK، آن را باز کنید و مراحل نصب را انجام دهید. برای به‌روزرسانی، فایل را با امضای رسمی مهارت و نیاز نصب کنید.</p></div></section>
<section class="categories" id="categories"><div class="wrap">
<div class="section-head"><span class="kicker">حوزه‌های خدمات</span><h2>مهارت و نیاز برای چه کارهایی است؟</h2><p>از خدمات فنی و تعمیراتی تا کارهای ساختمانی؛ حوزه‌های متنوع مهارتی در یک بستر.</p></div>
<div class="cards">
<div class="card"><span class="card-icon">🚗</span><div><h3>خودرو</h3><p>تعمیر و خدمات تخصصی خودرو</p></div></div>
<div class="card"><span class="card-icon">🚜</span><div><h3>ماشین‌آلات سنگین</h3><p>خدمات و مهارت‌های ماشین‌آلات</p></div></div>
<div class="card"><span class="card-icon">⚙️</span><div><h3>تراشکاری</h3><p>خدمات تراش و قطعه‌سازی</p></div></div>
<div class="card"><span class="card-icon">🔩</span><div><h3>لوازم یدکی</h3><p>قطعات و خدمات مرتبط</p></div></div>
<div class="card"><span class="card-icon">🧰</span><div><h3>خدمات فنی</h3><p>تعمیرات و مهارت‌های کاربردی</p></div></div>
<div class="card"><span class="card-icon">🏗️</span><div><h3>ساختمانی</h3><p>خدمات اجرایی و مصالح ساختمانی</p></div></div>
</div></div></section>
<section id="how"><div class="wrap"><div class="section-head"><span class="kicker">شروع ساده</span><h2>مسیر ارتباط در مهارت و نیاز</h2><p>هدف مهارت و نیاز کوتاه‌تر کردن مسیر پیدا کردن متخصص و ارتباط با اوست.</p></div>
<div class="steps"><div class="step"><div class="num">۱</div><h3>جست‌وجو و بررسی</h3><p>استادکاران و حوزه‌های مهارتی موردنیاز را بررسی کنید.</p></div><div class="step"><div class="num">۲</div><h3>انتخاب متخصص</h3><p>اطلاعات حرفه‌ای و نمونه‌کارهای ارائه‌شده را با دقت ببینید.</p></div><div class="step"><div class="num">۳</div><h3>ارتباط و توافق</h3><p>برای جزئیات، هزینه و زمان انجام کار مستقیماً با طرف مقابل به توافق برسید.</p></div></div></div></section>
<section style="padding-top:0"><div class="wrap"><div class="callout"><div><h2>مهارتت را معرفی کن؛ فرصت‌های تازه بساز.</h2><p>مهارت و نیاز برای دیده‌شدن تخصص‌ها و آسان‌تر شدن ارتباط کاربران و استادکاران شکل گرفته است.</p></div><a href="mailto:maharatoniaz@gmail.com">ارتباط با پشتیبانی</a></div></div></section>
</main>
<footer><div class="wrap"><div class="foot-grid">
<div><div class="foot-brand">مهارت و نیاز</div><p>بستری برای ارتباط کاربران با استادکاران و متخصصان خدمات مختلف. انتخاب آگاهانه و توافق روشن، پایه یک همکاری خوب است.</p></div>
<div><h3>دسترسی سریع</h3><div class="foot-links"><a href="#about">درباره مهارت و نیاز</a><a href="#categories">حوزه‌های فعالیت</a><a href="/app">ورود به نسخه تحت وب</a><a href="/terms">شرایط و قوانین استفاده</a><a href="/privacy">سیاست حفظ حریم خصوصی</a></div></div>
<div><h3>ارتباط با ما</h3><div class="foot-links"><a href="mailto:maharatoniaz@gmail.com">maharatoniaz@gmail.com</a><span>پشتیبانی و پیگیری درخواست‌ها</span></div></div>
</div><div class="copyright">© کلیه حقوق این وب‌سایت متعلق به مهارت و نیاز است.</div></div></footer>
<script>
(async function(){
 const meta=document.getElementById('release-meta');
 const notes=document.getElementById('release-notes');
 const button=document.getElementById('download-button');
 try{
  const response=await fetch('/api/latest-release',{cache:'no-store'});
  if(!response.ok)throw new Error('not available');
  const release=await response.json();
  if(!release){meta.textContent='هنوز نسخه‌ای برای دانلود منتشر نشده است.';button.textContent='به‌زودی';return;}
  meta.textContent='نسخه '+release.version+' · ساخت '+release.build_number+' · '+(Number(release.file_size)/1024/1024).toFixed(1)+' مگابایت';
  notes.textContent=release.release_notes||'آخرین نسخه رسمی مهارت و نیاز';
  button.href='/download';button.textContent='دانلود فایل APK';button.classList.remove('disabled');button.removeAttribute('aria-disabled');
 }catch(e){meta.textContent='اطلاعات نسخه فعلاً در دسترس نیست. لطفاً کمی بعد دوباره تلاش کنید.';button.textContent='دانلود موقتاً در دسترس نیست';}
})();
</script>
<script>
(function(){
 const trigger=document.getElementById('site-menu-trigger');
 const panel=document.getElementById('site-menu-panel');
 if(!trigger||!panel)return;
 function closeMenu(){panel.classList.remove('open');trigger.setAttribute('aria-expanded','false');}
 trigger.addEventListener('click',function(){
  const opening=trigger.getAttribute('aria-expanded')!=='true';
  trigger.setAttribute('aria-expanded',String(opening));
  panel.classList.toggle('open',opening);
 });
 document.addEventListener('click',function(event){if(!event.target.closest('.nav-menu'))closeMenu();});
 document.addEventListener('keydown',function(event){if(event.key==='Escape'){closeMenu();trigger.focus();}});
 panel.querySelectorAll('a').forEach(function(link){link.addEventListener('click',closeMenu);});
})();
</script>
</body></html>`;

async function handle(request, event) {
  const url = new URL(request.url);
  const key = url.pathname.endsWith("/") ? url.pathname.slice(0, -1) : url.pathname;
  if (key === "/favicon.png") {
    const assetUrl = "https://raw.githubusercontent.com/mahmood-shabani/maharatoniaz/main/website/favicon.png";
    const asset = await fetch(assetUrl, {cf:{cacheTtl:86400,cacheEverything:true}});
    if (!asset.ok) return new Response("Favicon unavailable", {status:502});
    const headers = new Headers(asset.headers);
    headers.set("content-type","image/png");
    headers.set("cache-control","public, max-age=86400, immutable");
    headers.set("x-content-type-options","nosniff");
    return new Response(asset.body,{status:200,headers});
  }
  if (key === "/api/latest-release") {
    try {
      const release = await latestRelease();
      return new Response(JSON.stringify(release), {headers:{"content-type":"application/json; charset=utf-8","cache-control":"no-store","x-content-type-options":"nosniff"}});
    } catch (_) {
      return new Response(JSON.stringify({error:"release_unavailable"}), {status:503,headers:{"content-type":"application/json; charset=utf-8","cache-control":"no-store"}});
    }
  }
  if (key === "/download") {
    try {
      const release = await latestRelease();
      if (!release) return new Response("هنوز نسخه‌ای برای دانلود منتشر نشده است.", {status:404,headers:{"content-type":"text/plain; charset=utf-8"}});
      const objectPath = release.object_path.split("/").map(encodeURIComponent).join("/");
      return Response.redirect(SUPABASE_URL + "/storage/v1/object/public/app-releases/" + objectPath, 302);
    } catch (_) {
      return new Response("دریافت فایل در حال حاضر ممکن نیست.", {status:503,headers:{"content-type":"text/plain; charset=utf-8"}});
    }
  }
  if (key === "/robots.txt") {
    return new Response("User-agent: *\nAllow: /\nSitemap: https://maharatoniaz.ir/sitemap.xml\n", {headers:{"content-type":"text/plain; charset=utf-8","cache-control":"public, max-age=3600"}});
  }
  if (key === "/sitemap.xml") {
    const xml = '<?xml version="1.0" encoding="UTF-8"?>' +
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' +
      '<url><loc>https://maharatoniaz.ir/</loc></url>' +
      '<url><loc>https://maharatoniaz.ir/terms</loc></url>' +
      '<url><loc>https://maharatoniaz.ir/privacy</loc></url>' +
      '</urlset>';
    return new Response(xml, {headers:{"content-type":"application/xml; charset=utf-8","cache-control":"public, max-age=3600"}});
  }
  if (key === "" || key === "/") {
    return new Response(HOME, {headers:{"content-type":"text/html; charset=utf-8","cache-control":"public, max-age=300","x-content-type-options":"nosniff","referrer-policy":"strict-origin-when-cross-origin"}});
  }
  const html = PAGES[key];
  if (!html) return new Response("Not found", {status:404});
  return new Response(html, {headers:{
    "content-type":"text/html; charset=utf-8",
    "cache-control":"public, max-age=300",
    "x-content-type-options":"nosniff",
    "referrer-policy":"strict-origin-when-cross-origin"
  }});
}
addEventListener("fetch", event => {event.respondWith(handle(event.request,event));});

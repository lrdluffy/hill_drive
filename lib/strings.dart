import 'package:flutter/foundation.dart';

final english = ValueNotifier(false);

/// Persian is the source text; this returns the chosen language.
String tr(String fa) => english.value ? _en[fa] ?? fa : fa;

const _en = {
  'تپه‌نورد': 'Hill Drive', 'آفرود': 'Off-road', 'مسابقه‌ای': 'Racer', 'خرچنگی': 'Crab', 'تپه‌های خاکی': 'Dirt hills', 'مسیر یخی': 'Ice road', 'باتلاق': 'Swamp',
  'مسابقه آنلاین': 'Online race', 'آدرس سرور': 'Server address', 'نام شما': 'Your name', 'کد اتاق': 'Room code', 'ساخت اتاق': 'Create room', 'پیوستن': 'Join', 'منتظر شروع میزبان': 'Waiting for the host',
  'اتصال به سرور ممکن نشد': 'Cannot reach the server', 'ارتباط قطع شد': 'Connection lost', 'اتاق پیدا نشد': 'Room not found', 'این اتاق وجود دارد': 'Room already exists', 'اتاق پر است': 'Room is full', 'مسابقه شروع شده است': 'Race already started', 'در انتظار نتیجه‌ی دیگران': 'Waiting for others',
  'قفل': 'Locked', 'سکه': 'coins', 'سکه‌ها': 'Coins', 'سکه کافی نیست': 'Not enough coins', 'متر': 'm', 'وزن': 'Weight', 'سرعت': 'Speed', 'شتاب': 'Accel', 'چسبندگی': 'Grip',
  'رکورد این زمین': 'Best here', 'مسیر بی‌پایان': 'Endless road', 'شروع مسابقه': 'Start race', 'فروشگاه و ارتقا': 'Shop and upgrades', 'تنظیمات صدا': 'Sound settings',
  'ذخیره ناموفق بود. فضای خالی گوشی را بررسی کنید.': 'Could not save. Check free space.', 'خواندن اطلاعات ذخیره‌شده ناموفق بود': 'Could not read saved data',
  'تلاش دوباره': 'Retry', 'حذف پیشرفت و شروع از نو': 'Delete progress and start over',
  'قطع صدا': 'Mute', 'موسیقی': 'Music', 'افکت‌ها': 'Effects',
  'به خط پایان رسیدی': 'You finished', 'خودرو واژگون شد': 'Car flipped', 'سوخت تمام شد': 'Out of fuel', 'بازی متوقف است': 'Paused', 'در': 'on',
  'ادامه': 'Resume', 'اشتراک‌گذاری': 'Share', 'دوباره': 'Restart', 'خروج': 'Exit', 'توقف': 'Pause', 'ترمز': 'Brake', 'گاز': 'Gas', 'سوخت': 'Fuel', 'نیترو': 'Nitro', 'ثانیه': 's',
  'با خودروی': 'Car:', 'رفتم و': 'driven,', 'سکه گرفتم.': 'coins earned.', 'پنجرهٔ اشتراک‌گذاری باز نشد. دوباره تلاش کنید.': 'Sharing failed. Try again.',
  'فروشگاه': 'Shop:', 'موتور': 'Engine', 'لاستیک': 'Tires', 'تعلیق': 'Suspension', 'سطح': 'level', 'از ۳': 'of 3', 'کامل': 'Max', 'موجودی': 'owned',
  'هر سطح: ۱۲٪ شتاب و ۸٪ سرعت بیشتر': 'Per level: +12% acceleration, +8% speed', 'هر سطح: ۱۵٪ چسبندگی بیشتر': 'Per level: +15% grip', 'هر سطح: ضربه‌گیری و تعادل بهتر': 'Per level: better damping and balance',
  '۳ ثانیه شتاب اضافه': '3 seconds of extra thrust', 'نارنجی': 'Orange', 'آبی': 'Blue', 'بنفش': 'Purple', 'زرد': 'Yellow', 'رنگ فعلی': 'Current color', 'انتخاب رنگ': 'Use color', 'خرید با': 'Buy for',
};

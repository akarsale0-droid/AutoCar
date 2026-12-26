// New Syrian pound pricing at the official Central Bank of Syria bulletin
// buy rate: 134 SYP per USD (bulletin 26 Dec 2026; sell rate 135).
// Update manually whenever the CBS bulletin changes.
export const USD_RATE = 134;
export const LOCAL_SYMBOL = "ل.س";
export const CBS_RATE_DATE = "26 كانون الأول 2026";
export const APP_NAME_AR = "متجر السيارات";
export const APP_NAME_EN = "Store Car";
export const SUPPORT_EMAIL = "kenan.awad@gmail.com";
export const SUPPORT_WHATSAPP_DISPLAY = "00963957372006";
export const SUPPORT_WHATSAPP_LINK = "https://wa.me/963957372006";

export type PartState = "original" | "painted" | "putty" | "replaced";
export const PART_STATES: Record<PartState, { ar: string; c: string }> = {
  original: { ar: "أصلي", c: "#1FA855" },
  painted: { ar: "رشّ / صبغ", c: "#F5A623" },
  putty: { ar: "معجون", c: "#8E8EA3" },
  replaced: { ar: "مبدّل", c: "#E5484D" },
};
export const PARTS: { id: string; n: string; x: number; y: number; w: number; h: number }[] = [
  { id: "hood", n: "غطاء المحرك", x: 18, y: 96, w: 52, h: 20 },
  { id: "roof", n: "السقف", x: 88, y: 48, w: 64, h: 18 },
  { id: "trunk", n: "الصندوق الخلفي", x: 196, y: 84, w: 50, h: 20 },
  { id: "fdoor", n: "باب أمامي", x: 92, y: 70, w: 26, h: 30 },
  { id: "rdoor", n: "باب خلفي", x: 120, y: 70, w: 26, h: 30 },
  { id: "ffender", n: "رفرف أمامي", x: 62, y: 88, w: 28, h: 22 },
  { id: "rfender", n: "رفرف خلفي", x: 168, y: 84, w: 28, h: 22 },
  { id: "bumperf", n: "صدام أمامي", x: 6, y: 108, w: 34, h: 16 },
  { id: "bumperr", n: "صدام خلفي", x: 222, y: 102, w: 36, h: 16 },
  { id: "mirror", n: "مرآة جانبية", x: 84, y: 64, w: 10, h: 10 },
];
export const allOriginal = (): Record<string, PartState> =>
  Object.fromEntries(PARTS.map((p) => [p.id, "original" as PartState]));
export const bodyScore = (parts: Record<string, PartState>) =>
  Math.round((Object.values(parts).filter((s) => s === "original").length / Math.max(1, Object.values(parts).length)) * 100);

export interface Brand { n: string; en: string; i: string; models: string[] }
export const BRANDS: Brand[] = [
  { n: "تويوتا", en: "Toyota", i: "T", models: ["كامري", "كورولا", "لاندكروزر", "راف فور", "هايلوكس", "C-HR"] },
  { n: "هيونداي", en: "Hyundai", i: "H", models: ["النترا", "سوناتا", "توسان", "سانتا في", "أكسنت"] },
  { n: "كيا", en: "Kia", i: "K", models: ["سيراتو", "K5", "سبورتاج", "سورينتو", "ريو"] },
  { n: "نيسان", en: "Nissan", i: "N", models: ["باترول", "التيما", "صني", "ماكسيما", "X-Trail"] },
  { n: "مرسيدس", en: "Mercedes", i: "M", models: ["C-Class", "E-Class", "S-Class", "GLC", "AMG GT"] },
  { n: "BMW", en: "BMW", i: "B", models: ["3 Series", "5 Series", "X5", "X3", "7 Series"] },
  { n: "أودي", en: "Audi", i: "A", models: ["A4", "A6", "Q5", "Q7", "A3"] },
  { n: "تسلا", en: "Tesla", i: "T", models: ["Model 3", "Model Y", "Model S", "Model X"] },
  { n: "فورد", en: "Ford", i: "F", models: ["F-150", "موستانج", "إكسبلورر", "توروس"] },
  { n: "هوندا", en: "Honda", i: "H", models: ["أكورد", "سيفيك", "CR-V", "بايلوت"] },
  { n: "BYD", en: "BYD", i: "BY", models: ["Atto 3", "Han", "Seal", "Song Plus"] },
  { n: "شيري", en: "Chery", i: "C", models: ["تيجو 7", "تيجو 8", "أريزو 8", "تيجو 4"] },
];
export const CITIES = ["دمشق", "حلب", "حمص", "اللاذقية", "طرطوس", "حماة", "إدلب", "درعا", "السويداء", "الحسكة", "دير الزور", "الرقة"];
export const TYPES = [["🚗", "سيدان"], ["🚙", "SUV"], ["🚘", "هاتشباك"], ["🏎️", "كوبيه"], ["🛻", "بيك أب"], ["🚐", "فان"], ["🚚", "شاحنات"], ["⚡", "كهربائية"], ["🔋", "هجينة"]] as const;

const U = (id: string) => `https://images.unsplash.com/${id}?w=1200&q=80&auto=format&fit=crop`;
export const IMG = {
  camry: "/manus-storage/public/camry_fb46dcd1.jpg",
  bmw: "/manus-storage/public/bmw_36b1f990.jpg",
  merc: "/manus-storage/public/merc_3b055b45.jpg",
  tesla: "/manus-storage/public/tesla_a53fef1f.jpg",
  hyundai: "/manus-storage/public/hyundai_bcbfb75f.jpg",
  kia: "/manus-storage/public/kia_00d48265.jpg",
  nissan: "/manus-storage/public/nissan_40d9841b.jpg",
  ford: "/manus-storage/public/ford_fecb3f67.jpg",
  audi: "/manus-storage/public/audi_6610b956.jpg",
  toyota: "/manus-storage/public/toyota_cb7b0e89.jpg",
  honda: "/manus-storage/public/honda_a0d39b1d.jpg",
  byd: "/manus-storage/public/byd_0c9e8ba2.jpg",
  tucson: "/manus-storage/public/tucson_421f6b07.jpg",
};

export interface Car {
  id: number; brand: string; model: string; trim: string; year: number; price: number;
  km: number; cond: "new" | "used"; fuel: string; trans: string; city: string; color: string;
  engine: string; body: string; img: string; feat?: boolean; seller: string; verified?: boolean;
  phone: string; parts: Record<string, PartState>; desc: string; views: number; days: number;
  status?: "pending" | "published" | "rejected" | "sold"; mine?: boolean; reason?: string;
}
function P(o: Record<string, PartState>): Record<string, PartState> { return { ...allOriginal(), ...o }; }
export const SEED_CARS: Car[] = [
  { id: 1, brand: "تويوتا", model: "كامري", trim: "GLE", year: 2023, price: 15800000, km: 12000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "دمشق", color: "رمادي", engine: "2.5L", body: "سيدان", img: IMG.camry, feat: true, seller: "معرض النخبة", verified: true, phone: "+963955123456", parts: P({ hood: "painted", rfender: "putty", bumperr: "replaced" }), desc: "كامري GLE فل كامل، صيانة وكالة، إطارات جديدة، بدون حوادث جسيمة. الرش على غطاء المحرك تجميلي فقط.", views: 3421, days: 2, status: "published", mine: true },
  { id: 2, brand: "مرسيدس", model: "C-Class", trim: "C200", year: 2022, price: 28800000, km: 28000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "حلب", color: "أسود", engine: "2.0L", body: "سيدان", img: IMG.merc, feat: true, seller: "الخليج للسيارات", verified: true, phone: "+963950987654", parts: P({ rdoor: "painted", bumperf: "painted" }), desc: "مرسيدس C200 بحالة الوكالة، فتحة بانوراما، شاشة كبيرة، ضمان ساري.", views: 5102, days: 1, status: "published" },
  { id: 3, brand: "تسلا", model: "Model 3", trim: "Long Range", year: 2024, price: 22600000, km: 0, cond: "new", fuel: "كهرباء", trans: "أوتوماتيك", city: "دمشق", color: "أحمر", engine: "كهربائي", body: "سيدان", img: IMG.tesla, feat: true, seller: "تسلا سوريا", verified: true, phone: "+963955000111", parts: P({}), desc: "جديدة تماماً، مدى 602 كم، قيادة ذاتية، شحن مجاني سنة. متاحة للتجربة.", views: 8900, days: 0, status: "published" },
  { id: 4, brand: "BMW", model: "X5", trim: "xDrive40i", year: 2021, price: 35500000, km: 54000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "حمص", color: "أزرق", engine: "3.0L", body: "SUV", img: IMG.bmw, seller: "عبدالله محمد", verified: true, phone: "+963956111223", parts: P({ hood: "painted", fdoor: "putty", bumperr: "painted", mirror: "replaced" }), desc: "X5 فل أوبشن، مقاعد جلد، تعليق هوائي. صيانة دورية موثقة.", views: 2780, days: 4, status: "published", mine: true },
  { id: 5, brand: "هيونداي", model: "النترا", trim: "سمارت", year: 2022, price: 9650000, km: 45000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "اللاذقية", color: "فضي", engine: "1.6L", body: "سيدان", img: IMG.hyundai, seller: "محمد الشمري", phone: "+963953444556", parts: P({ trunk: "painted", ffender: "putty" }), desc: "النترا اقتصادية ممتازة، مالك أول، استخدام شخصي.", views: 1950, days: 3, status: "published" },
  { id: 6, brand: "نيسان", model: "باترول", trim: "بلاتينوم", year: 2023, price: 41500000, km: 8000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "دمشق", color: "أبيض", engine: "4.0L V6", body: "SUV", img: IMG.nissan, feat: true, seller: "معرض النخبة", verified: true, phone: "+963955123456", parts: P({}), desc: "باترول بلاتينوم كأنه جديد، ثلاجة، شاشات خلفية.", views: 6700, days: 1, status: "published", mine: true },
  { id: 7, brand: "أودي", model: "A6", trim: "45 TFSI", year: 2020, price: 22500000, km: 72000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "طرطوس", color: "رمادي", engine: "2.0L", body: "سيدان", img: IMG.audi, seller: "الساحل للسيارات", verified: true, phone: "+963950123456", parts: P({ roof: "painted", ffender: "replaced", bumperr: "putty" }), desc: "أودي A6 كواترو، حالة ممتازة، فحص شامل متوفر.", views: 2210, days: 6, status: "published" },
  { id: 8, brand: "فورد", model: "F-150", trim: "رابتور", year: 2022, price: 39900000, km: 31000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "حماة", color: "أبيض", engine: "3.5L V6", body: "بيك أب", img: IMG.ford, seller: "الخليج للسيارات", verified: true, phone: "+963950987654", parts: P({ ffender: "painted" }), desc: "رابتور جاهز للبر، تعليق فوكس، إضاءات LED إضافية.", views: 4100, days: 5, status: "published" },
  { id: 9, brand: "BYD", model: "Atto 3", trim: "Flagship", year: 2024, price: 14500000, km: 0, cond: "new", fuel: "كهرباء", trans: "أوتوماتيك", city: "دمشق", color: "أزرق", engine: "كهربائي", body: "SUV", img: IMG.byd, seller: "BYD سوريا", verified: true, phone: "+963955777889", parts: P({}), desc: "BYD Atto 3 جديدة، ضمان 6 سنوات على البطارية، شاحن منزلي مجاني.", views: 3300, days: 2, status: "published" },
  { id: 10, brand: "هوندا", model: "أكورد", trim: "تورينج", year: 2021, price: 12900000, km: 61000, cond: "used", fuel: "هجين", trans: "أوتوماتيك", city: "حلب", color: "أسود", engine: "2.0L هجين", body: "سيدان", img: IMG.honda, seller: "سارة العتيبي", phone: "+963954222334", parts: P({ fdoor: "painted", bumperf: "replaced" }), desc: "أكورد هجين اقتصادية وفاخرة، بطارية مفحوصة.", views: 1680, days: 7, status: "sold", mine: true },
  { id: 11, brand: "كيا", model: "K5", trim: "GT-Line", year: 2023, price: 11900000, km: 19000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "إدلب", color: "أحمر", engine: "1.6L", body: "سيدان", img: IMG.kia, seller: "معرض النخبة", verified: true, phone: "+963955123456", parts: P({}), desc: "K5 جي تي لاين، لون مميز، حالة ممتازة من الداخل والخارج.", views: 1450, days: 3, status: "pending", mine: true },
  { id: 12, brand: "تويوتا", model: "لاندكروزر", trim: "GXR", year: 2024, price: 51600000, km: 5000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "دمشق", color: "أبيض", engine: "3.5L V6", body: "SUV", img: IMG.toyota, feat: true, seller: "الخليج للسيارات", verified: true, phone: "+963950987654", parts: P({}), desc: "لاندكروزر GXR توين تيربو، شبه جديد، تحت الضمان.", views: 7200, days: 0, status: "published" },
  { id: 13, brand: "هيونداي", model: "توسان", trim: "سمارت", year: 2021, price: 11250000, km: 58000, cond: "used", fuel: "بنزين", trans: "أوتوماتيك", city: "درعا", color: "رمادي", engine: "2.0L", body: "SUV", img: IMG.tucson, seller: "عبدالله محمد", phone: "+963956111223", parts: P({ bumperf: "painted" }), desc: "توسان عائلية مريحة، صيانة منتظمة.", views: 980, days: 8, status: "rejected", mine: true, reason: "صور غير واضحة — أعد رفع صور أوضح للهيكل" },
];

export const fmt = (n: number) => Number(n).toLocaleString("en-US");
export const usd = (n: number) => Math.round(n / USD_RATE);
export const carName = (c: Car) => `${c.brand} ${c.model} ${c.trim}`;
export const GALLERY = (c: Car) => [c.img, IMG.bmw, IMG.merc, IMG.tesla];

export interface Conversation { id: number; name: string; car: string; last: string; time: string; unread: number; msgs: { from: "me" | "them"; text: string; time: string }[] }
export const SEED_CONVS: Conversation[] = [
  { id: 1, name: "معرض النخبة", car: "تويوتا كامري GLE · 2023", last: "تمام، أرسل لك الموقع...", time: "قبل 10د", unread: 2, msgs: [
    { from: "them", text: "مرحباً 👋 السيارة متاحة، هل تريد حجز موعد للمعاينة؟", time: "10:24 ص" },
    { from: "me", text: "أهلاً، نعم أرغب بالمعاينة غداً بعد العصر إن شاء الله", time: "10:26 ص" },
    { from: "them", text: "تمام، أرسل لك الموقع. السعر نهائي؟", time: "10:27 ص" },
  ]},
  { id: 2, name: "الخليج للسيارات", car: "مرسيدس C200 · 2022", last: "السعر قابل للتفاوض البسيط", time: "قبل ساعة", unread: 1, msgs: [
    { from: "them", text: "أهلاً بك! المرسيدس متاحة للمعاينة في حلب", time: "9:10 ص" },
    { from: "me", text: "هل السعر نهائي أم قابل للتفاوض؟", time: "9:15 ص" },
    { from: "them", text: "السعر قابل للتفاوض البسيط للجادين", time: "9:18 ص" },
  ]},
  { id: 3, name: "محمد الشمري", car: "هيونداي النترا · 2022", last: "السيارة موجودة، تفضل للمعاينة", time: "أمس", unread: 0, msgs: [
    { from: "them", text: "السيارة موجودة، تفضل للمعاينة في اللاذقية", time: "أمس" },
  ]},
];
export const SEED_NOTIFS = [
  { icon: "🔔", title: "سيارة مطابقة لبحثك المحفوظ", body: "تويوتا كامري 2023 بسعر 15,800,000 ل.س في دمشق — أقل من حدك!", time: "قبل 5 دقائق", unread: true },
  { icon: "💬", title: "رسالة جديدة من معرض النخبة", body: "تمام، أرسل لك الموقع لمعاينة الكامري...", time: "قبل 10 دقائق", unread: true },
  { icon: "✅", title: "تمت الموافقة على إعلانك", body: "نيسان باترول بلاتينوم 2023 أصبح منشوراً الآن", time: "قبل ساعتين", unread: false },
  { icon: "⭐", title: "انخفض سعر سيارة أعجبتك", body: "BMW X5 أصبحت بـ 35,500,000 ل.س (خصم 1,300,000 ل.س)", time: "أمس", unread: false },
];

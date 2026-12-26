import React, { useMemo, useState } from "react";
import { Link, useLocation } from "wouter";
import { Bell, Bookmark, ChevronLeft, ChevronRight, Eye, Flag, Heart, Phone, Scale, Share2, ShieldOff, SlidersHorizontal, X } from "lucide-react";
import { toast } from "sonner";
import { BRANDS, CBS_RATE_DATE, CITIES, IMG, LOCAL_SYMBOL, TYPES, bodyScore, carName, fmt, usd, GALLERY, type Car } from "@/data";
import { useStore, applyFilters, DEFAULT_FILTERS, type Filters } from "@/store";
import { BodyDiagram, CarCard, EmptySearch, SectionHead, SkeletonCard, Verified } from "@/components/widgets";
import { cn } from "@/lib/utils";

function useCarActions() {
  const s = useStore();
  const [, navigate] = useLocation();
  return { ...s, open: (id: number) => navigate(`/car/${id}`) };
}

/* ───────────────────────── HOME ───────────────────────── */
export function HomePage() {
  const { cars, favs, compare, toggleFav, toggleCmp, setFilters, blockedSellers } = useCarActions();
  const [, navigate] = useLocation();
  const published = cars.filter((c) => (c.status ?? "published") === "published" && !blockedSellers.has(c.seller));
  const hero = published.find((c) => c.feat) ?? published[0];
  const [loading] = useState(false);
  const goBrand = (b: string) => { setFilters({ ...DEFAULT_FILTERS, brand: b }); navigate("/browse"); };
  const goType = (t: string) => { setFilters({ ...DEFAULT_FILTERS, type: t }); navigate("/browse"); };
  const cardProps = { favs, compare, toggleFav, toggleCmp, open: (id: number) => navigate(`/car/${id}`) };
  return (
    <div className="container">
      {hero && (
        <button onClick={() => navigate(`/car/${hero.id}`)} className="group relative mt-4 block h-56 w-full overflow-hidden rounded-3xl text-start sm:h-72">
          <img src={hero.img} alt={carName(hero)} className="h-full w-full object-cover transition duration-700 group-hover:scale-105" />
          <span className="absolute inset-0 bg-gradient-to-t from-navy/90 via-navy/20 to-transparent" />
          <span className="absolute top-4 start-4 rounded-full bg-brand px-3 py-1 text-xs font-extrabold text-white">🔥 عرض اليوم</span>
          <span className="absolute inset-x-0 bottom-0 p-5 text-white">
            <b className="block text-xl font-black sm:text-2xl">{carName(hero)}</b>
            <span className="text-sm font-bold text-orange-200">{fmt(hero.price)} {LOCAL_SYMBOL} ≈ ${fmt(usd(hero.price))} · {hero.city} · اضغط للتفاصيل ←</span>
          </span>
        </button>
      )}

      <SectionHead title="تصفح حسب الماركة" onMore={() => navigate("/browse")} />
      <div className="grid grid-cols-4 gap-2.5 sm:grid-cols-6 lg:grid-cols-12">
        {BRANDS.map((b) => (
          <button key={b.n} onClick={() => goBrand(b.n)} className="rounded-2xl border border-border bg-card py-3.5 text-center transition hover:border-brand hover:shadow-md">
            <span className="mx-auto mb-1.5 grid h-11 w-11 place-items-center rounded-full bg-muted text-base font-black text-navy dark:text-white">{b.i}</span>
            <span className="block text-xs font-extrabold">{b.n}</span>
          </button>
        ))}
      </div>

      <SectionHead title="نوع الهيكل" />
      <div className="no-scrollbar flex gap-2.5 overflow-x-auto pb-1">
        {TYPES.map(([icon, label]) => (
          <button key={label} onClick={() => goType(label)} className="min-w-20 shrink-0 rounded-2xl border border-border bg-card px-3 py-3 text-center transition hover:border-brand hover:shadow-md">
            <span className="block text-2xl">{icon}</span>
            <span className="mt-1 block text-xs font-extrabold">{label}</span>
          </button>
        ))}
      </div>

      <SectionHead title="⭐ إعلانات مميزة" onMore={() => navigate("/browse")} />
      {loading ? (
        <div className="grid grid-cols-2 gap-3 lg:grid-cols-4"><SkeletonCard /><SkeletonCard /><SkeletonCard /><SkeletonCard /></div>
      ) : (
        <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
          {published.filter((c) => c.feat).slice(0, 4).map((c) => <CarCard key={c.id} car={c} fav={favs.has(c.id)} cmp={compare.has(c.id)} onFav={toggleFav} onCmp={toggleCmp} onOpen={cardProps.open} />)}
        </div>
      )}

      <div className="mt-8 flex flex-wrap items-center gap-3 rounded-2xl border border-orange-200 bg-gradient-to-l from-orange-50 to-orange-100 p-4 dark:border-orange-900 dark:from-orange-950 dark:to-orange-900">
        <span className="text-2xl">🔔</span>
        <div className="min-w-48 flex-1">
          <b className="text-navy dark:text-orange-100">تنبيهات البحث الذكية</b>
          <p className="text-[13px] leading-6 text-orange-900/70 dark:text-orange-200/70">احفظ بحثك وسنعلمك فور نشر سيارة مطابقة — تويوتا كامري 2023 بسعر أقل من 16,000,000 ل.س</p>
        </div>
        <button onClick={() => toast.success("تم تفعيل التنبيه لهذا البحث ✓")} className="rounded-xl bg-brand px-4 py-2 text-sm font-extrabold text-white">فعّل التنبيه</button>
      </div>

      <SectionHead title="أحدث الإعلانات" onMore={() => navigate("/browse")} />
      <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        {[...published].sort((a, b) => a.days - b.days).slice(0, 8).map((c) => <CarCard key={c.id} car={c} fav={favs.has(c.id)} cmp={compare.has(c.id)} onFav={toggleFav} onCmp={toggleCmp} onOpen={cardProps.open} />)}
      </div>

      <div className="mt-12 grid gap-4 rounded-3xl bg-navy p-6 text-white sm:grid-cols-3 sm:p-8">
        {[["🛡️", "فحص هيكل شفاف", "كل قطعة موثّقة: أصلي، رشّ، معجون، مبدّل — قبل أن تدفع ليرة واحدة"], ["⚖️", "قارن حتى 3 سيارات", "السعر والسنة والكيلومترات ونظافة الهيكل في جدول واحد واضح"], ["💬", "تواصل آمن", "اتصال وواتساب ومحادثة داخلية مع بائعين موثّقين ومعارض معتمدة"]].map(([i, t, d]) => (
          <div key={t}><div className="text-3xl">{i}</div><h3 className="mt-2 font-black">{t}</h3><p className="mt-1 text-sm leading-7 text-slate-300">{d}</p></div>
        ))}
      </div>
    </div>
  );
}

/* ───────────────────────── BROWSE ───────────────────────── */
const selCls = "w-full rounded-xl border border-border bg-card px-3 py-2.5 text-sm font-bold outline-none focus:border-brand";
function Field({ label, children }: { label: React.ReactNode; children: React.ReactNode }) {
  return <label className="block"><span className="mb-1.5 block text-[13px] font-extrabold">{label}</span>{children}</label>;
}

export function BrowsePage() {
  const { cars, favs, compare, toggleFav, toggleCmp, filters, setFilters, saveSearch, blockedSellers } = useCarActions();
  const [, navigate] = useLocation();
  const [showFilters, setShowFilters] = useState(false);
  const [offline, setOffline] = useState(false);
  const results = useMemo(() => applyFilters(cars, filters, blockedSellers), [cars, filters, blockedSellers]);
  const activeCount = [filters.brand, filters.model, filters.city, filters.fuel, filters.trans, filters.color, filters.type, filters.yearMin].filter(Boolean).length
    + (filters.priceMax < 70000000 ? 1 : 0) + (filters.kmMax < 300000 ? 1 : 0) + (filters.cond !== "all" ? 1 : 0);
  const set = (patch: Partial<Filters>) => setFilters((f) => ({ ...f, ...patch }));
  const modelOptions = BRANDS.find((b) => b.n === filters.brand)?.models ?? [];

  const filterForm = (
    <div className="space-y-3.5">
      <div className="grid grid-cols-2 gap-3">
        <Field label="الماركة"><select className={selCls} value={filters.brand} onChange={(e) => set({ brand: e.target.value, model: "" })}>
          <option value="">كل الماركات</option>{BRANDS.map((b) => <option key={b.n}>{b.n}</option>)}
        </select></Field>
        <Field label="الموديل"><select className={selCls} value={filters.model} onChange={(e) => set({ model: e.target.value })}>
          <option value="">كل الموديلات</option>{modelOptions.map((m) => <option key={m}>{m}</option>)}
        </select></Field>
      </div>
      <div className="grid grid-cols-2 gap-3">
        <Field label="من سنة"><select className={selCls} value={filters.yearMin} onChange={(e) => set({ yearMin: e.target.value })}>
          <option value="">من سنة</option>{[...Array(16)].map((_, i) => <option key={i}>{2025 - i}</option>)}
        </select></Field>
        <Field label="إلى سنة"><select className={selCls} value={filters.yearMax} onChange={(e) => set({ yearMax: e.target.value })}>
          <option value="">إلى سنة</option>{[...Array(16)].map((_, i) => <option key={i}>{2025 - i}</option>)}
        </select></Field>
      </div>
      <Field label={<>السعر حتى <span className="text-brand">{filters.priceMax >= 70000000 ? "أي سعر" : `${fmt(filters.priceMax)} ${LOCAL_SYMBOL}`}
          <span className="block text-[11px] font-semibold text-muted-foreground">السعر بالليرة السورية الجديدة وما يقابلها بالدولار حسب نشرة المصرف المركزي السوري (134 ل.س/دولار · {CBS_RATE_DATE})</span></span></>}>
        <input type="range" min={5000000} max={70000000} step={500000} value={filters.priceMax} onChange={(e) => set({ priceMax: +e.target.value })} className="w-full accent-[#FF6B1A]" />
      </Field>
      <Field label={<>الكيلومترات حتى <span className="text-brand">{filters.kmMax >= 300000 ? "أي عدد" : `${fmt(filters.kmMax)} كم`}</span></>}>
        <input type="range" min={0} max={300000} step={5000} value={filters.kmMax} onChange={(e) => set({ kmMax: +e.target.value })} className="w-full accent-[#FF6B1A]" />
      </Field>
      <div className="grid grid-cols-2 gap-3">
        <Field label="الوقود"><select className={selCls} value={filters.fuel} onChange={(e) => set({ fuel: e.target.value })}>
          <option value="">الكل</option><option>بنزين</option><option>ديزل</option><option>كهرباء</option><option>هجين</option>
        </select></Field>
        <Field label="ناقل الحركة"><select className={selCls} value={filters.trans} onChange={(e) => set({ trans: e.target.value })}>
          <option value="">الكل</option><option>أوتوماتيك</option><option>عادي</option>
        </select></Field>
      </div>
      <div className="grid grid-cols-2 gap-3">
        <Field label="المدينة"><select className={selCls} value={filters.city} onChange={(e) => set({ city: e.target.value })}>
          <option value="">كل المدن</option>{CITIES.map((c) => <option key={c}>{c}</option>)}
        </select></Field>
        <Field label="اللون"><select className={selCls} value={filters.color} onChange={(e) => set({ color: e.target.value })}>
          <option value="">كل الألوان</option><option>أبيض</option><option>أسود</option><option>فضي</option><option>أحمر</option><option>أزرق</option><option>رمادي</option>
        </select></Field>
      </div>
      <div className="flex gap-2 pt-1">
        <button onClick={() => setFilters(DEFAULT_FILTERS)} className="flex-1 rounded-xl border border-border bg-card py-2.5 text-sm font-extrabold">إعادة تعيين</button>
        <button onClick={() => setShowFilters(false)} className="flex-1 rounded-xl bg-brand py-2.5 text-sm font-extrabold text-white">عرض النتائج ({results.length})</button>
      </div>
    </div>
  );

  return (
    <div className="container pt-5">
      <div className="flex flex-wrap items-center gap-2.5">
        <h1 className="text-xl font-black">{filters.brand ? filters.brand : filters.type ? filters.type : filters.q ? `نتائج: ${filters.q}` : "كل السيارات"}</h1>
        <span className="rounded-full bg-muted px-3 py-1 text-xs font-extrabold text-muted-foreground">{results.length} سيارة</span>
        <div className="ms-auto flex items-center gap-2">
          <select value={filters.sort} onChange={(e) => set({ sort: e.target.value })} className="rounded-xl border border-border bg-card px-3 py-2.5 text-[13px] font-bold outline-none">
            <option value="new">الأحدث أولاً</option><option value="low">السعر: من الأقل</option><option value="high">السعر: من الأعلى</option><option value="km">الأقل كيلومترات</option><option value="year">الأحدث سنة</option>
          </select>
          <button onClick={saveSearch} className="flex items-center gap-1.5 rounded-xl bg-navy px-3.5 py-2.5 text-[13px] font-extrabold text-white"><Bookmark className="h-4 w-4" /> حفظ البحث</button>
          <button onClick={() => setShowFilters(true)} className="flex items-center gap-1.5 rounded-xl border border-border bg-card px-3.5 py-2.5 text-[13px] font-extrabold lg:hidden">
            <SlidersHorizontal className="h-4 w-4" /> الفلاتر {activeCount > 0 && <span className="rounded-full bg-brand px-1.5 text-[11px] text-white">{activeCount}</span>}
          </button>
        </div>
      </div>

      <div className="no-scrollbar mt-4 flex gap-2 overflow-x-auto pb-1">
        {[["all", "الكل"], ["new", "جديدة"], ["used", "مستعملة"], ["electric", "⚡ كهربائية"]].map(([v, l]) => (
          <button key={v} onClick={() => set({ cond: v })} className={cn("shrink-0 rounded-full border px-4 py-2 text-[13px] font-extrabold", filters.cond === v ? (v === "electric" ? "border-brand bg-brand text-white" : "border-navy bg-navy text-white") : "border-border bg-card")}>{l}</button>
        ))}
        {filters.type && <button onClick={() => set({ type: "" })} className="flex shrink-0 items-center gap-1 rounded-full bg-brand px-4 py-2 text-[13px] font-extrabold text-white">{filters.type} <X className="h-3.5 w-3.5" /></button>}
        {filters.brand && <button onClick={() => set({ brand: "", model: "" })} className="flex shrink-0 items-center gap-1 rounded-full bg-brand px-4 py-2 text-[13px] font-extrabold text-white">{filters.brand} <X className="h-3.5 w-3.5" /></button>}
      </div>

      <div className="mt-4 grid gap-5 lg:grid-cols-[280px_1fr]">
        <aside className="hidden h-fit rounded-3xl border border-border bg-card p-5 lg:sticky lg:top-24 lg:block">
          <h3 className="mb-3.5 font-black">⛃ فلترة متقدمة</h3>
          {filterForm}
        </aside>
        <div>
          {offline ? (
            <div className="rounded-3xl border border-border bg-card py-4">
              <EmptySearch />
              <div className="text-center"><button onClick={() => setOffline(false)} className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">إعادة المحاولة</button></div>
            </div>
          ) : results.length === 0 ? (
            <div className="rounded-3xl border border-border bg-card"><EmptySearch /></div>
          ) : (
            <div className="grid grid-cols-2 gap-3 xl:grid-cols-3">
              {results.map((c) => <CarCard key={c.id} car={c} fav={favs.has(c.id)} cmp={compare.has(c.id)} onFav={toggleFav} onCmp={toggleCmp} onOpen={(id) => navigate(`/car/${id}`)} />)}
            </div>
          )}
          <button onClick={() => setOffline(true)} className="mt-4 text-xs font-bold text-muted-foreground underline">محاكاة انقطاع الاتصال</button>
        </div>
      </div>

      {showFilters && (
        <div className="fixed inset-0 z-50 flex items-end bg-navy/60 lg:hidden" onClick={() => setShowFilters(false)}>
          <div className="max-h-[88vh] w-full overflow-y-auto rounded-t-3xl bg-background p-5" onClick={(e) => e.stopPropagation()}>
            <div className="mb-3 flex items-center justify-between"><h3 className="font-black">⛃ فلترة متقدمة</h3><button onClick={() => setShowFilters(false)}><X className="h-5 w-5" /></button></div>
            {filterForm}
          </div>
        </div>
      )}
    </div>
  );
}

/* ───────────────────────── DETAILS ───────────────────────── */
export function CarDetailsPage({ id }: { id: number }) {
  const { cars, favs, compare, toggleFav, toggleCmp, blockSeller } = useCarActions();
  const [, navigate] = useLocation();
  const car: Car | undefined = cars.find((c) => c.id === id);
  const [gi, setGi] = useState(0);
  const [reportOpen, setReportOpen] = useState(false);
  const [reason, setReason] = useState("");
  const { addReport } = useStore();
  if (!car) {
    return <div className="container pt-10"><EmptySearch />
      <div className="text-center"><Link href="/browse" className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">تصفح السيارات</Link></div></div>;
  }
  const imgs = GALLERY(car);
  const score = bodyScore(car.parts);
  const isFav = favs.has(car.id);
  const spec = (icon: string, v: string, l: string) => (
    <div className="rounded-2xl border border-border bg-card p-3 text-center"><div className="text-lg">{icon}</div><b className="block text-[13px]">{v}</b><span className="text-[11px] font-semibold text-muted-foreground">{l}</span></div>
  );
  const kv = (k: string, v: string) => (
    <div className="flex justify-between border-b border-dashed border-border py-2.5 text-sm last:border-0"><span className="text-muted-foreground">{k}</span><b>{v}</b></div>
  );
  return (
    <div className="container pt-5">
      <button onClick={() => navigate("/browse")} className="mb-3 flex items-center gap-1 text-sm font-extrabold text-muted-foreground"><ChevronRight className="h-4 w-4" /> رجوع للنتائج</button>
      <div className="grid gap-6 lg:grid-cols-[1.35fr_1fr]">
        <div>
          <div className="group relative overflow-hidden rounded-3xl bg-black">
            <img key={gi} src={imgs[gi]} alt={carName(car)} className="h-72 w-full object-cover sm:h-105" />
            <button onClick={() => setGi((gi - 1 + imgs.length) % imgs.length)} className="absolute top-1/2 start-3 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-white/90 text-navy shadow"><ChevronRight className="h-5 w-5" /></button>
            <button onClick={() => setGi((gi + 1) % imgs.length)} className="absolute top-1/2 end-3 grid h-10 w-10 -translate-y-1/2 place-items-center rounded-full bg-white/90 text-navy shadow"><ChevronLeft className="h-5 w-5" /></button>
            <span className="absolute top-3 start-3 rounded-full bg-navy/75 px-3 py-1 text-[11px] font-bold text-white">📷 {imgs.length} صور · 👁 {fmt(car.views)} مشاهدة</span>
            <div className="absolute inset-x-0 bottom-3 flex justify-center gap-1.5">
              {imgs.map((im, i) => (
                <button key={i} onClick={() => setGi(i)} className={cn("h-11 w-16 overflow-hidden rounded-lg border-2", i === gi ? "border-brand" : "border-transparent opacity-80")}><img src={im} alt="" className="h-full w-full object-cover" /></button>
              ))}
            </div>
          </div>
          <div className="mt-5 rounded-3xl border border-border bg-card p-5">
            <h3 className="mb-1 font-black">📋 الوصف من البائع</h3>
            <p className="text-sm leading-8 text-slate-600 dark:text-slate-300">{car.desc}</p>
            <div className="mt-3 grid grid-cols-2 gap-x-6 sm:grid-cols-3">
              {kv("نوع الهيكل", car.body)} {kv("الفئة", car.trim)} {kv("المحرك", car.engine)}
              {kv("الوقود", car.fuel)} {kv("ناقل الحركة", car.trans)} {kv("المدينة", car.city)} {kv("اللون", car.color)}
            </div>
          </div>
        </div>

        <div>
          <div className="flex items-start justify-between gap-3">
            <div>
              <h1 className="text-2xl font-black leading-snug">{carName(car)}</h1>
              <p className="mt-1 text-sm font-semibold text-muted-foreground">📍 {car.city} · {car.year} · نُشر {car.days === 0 ? "اليوم" : `منذ ${car.days} يوم`}</p>
            </div>
            <button onClick={() => toggleFav(car.id)} aria-label="المفضلة" className={cn("grid h-11 w-11 shrink-0 place-items-center rounded-full border border-border bg-card", isFav && "border-red-200 bg-red-50 text-red-500")}>
              <Heart className={cn("h-5 w-5", isFav && "fill-red-500")} />
            </button>
          </div>
          <div className="mt-2 text-3xl font-black text-brand">{fmt(car.price)} {LOCAL_SYMBOL}</div>
          <div className="text-sm font-bold text-muted-foreground">≈ ${fmt(usd(car.price))} دولار أمريكي · قابل للتفاوض البسيط</div>
          <div className="mt-1 text-[11px] font-semibold text-muted-foreground">السعر بالليرة السورية الجديدة وما يقابلها بالدولار حسب نشرة المصرف المركزي السوري (134 ل.س/دولار · {CBS_RATE_DATE})</div>

          <div className="mt-4 grid grid-cols-3 gap-2.5">
            {spec("📅", `${car.year}`, "السنة")}{spec("🛣️", `${fmt(car.km)} كم`, "العداد")}{spec("⛽", car.fuel, "الوقود")}
            {spec("⚙️", car.trans, "ناقل الحركة")}{spec("🎨", car.color, "اللون")}{spec("🔧", car.engine, "المحرك")}
          </div>

          <div className="mt-5 rounded-3xl border border-border bg-card p-5">
            <div className="mb-1 flex items-center justify-between">
              <h3 className="font-black">🔍 فحص الهيكل — حالة كل قطعة</h3>
              <span className={cn("rounded-full px-3 py-1 text-xs font-extrabold", score >= 80 ? "bg-emerald-100 text-emerald-700" : score >= 50 ? "bg-amber-100 text-amber-700" : "bg-red-100 text-red-700")}>نظافة الهيكل {score}%</span>
            </div>
            <p className="mb-3 text-xs font-semibold text-muted-foreground">انقر أي قطعة في الرسم لعرض حالتها كما وثّقها البائع:</p>
            <BodyDiagram parts={car.parts} />
          </div>

          <div className="mt-4 flex items-center gap-3 rounded-3xl border border-border bg-card p-4">
            <span className="grid h-12 w-12 shrink-0 place-items-center rounded-full bg-navy text-lg font-black text-white">{car.seller[0]}</span>
            <div className="min-w-0 flex-1">
              <b className="flex items-center gap-1 text-[15px]">{car.seller}{car.verified && <Verified />}</b>
              <span className="block text-xs font-semibold text-muted-foreground">{car.verified ? "معرض موثّق ✓" : "بائع فردي"} · ⭐ 4.8 · يرد خلال ساعة</span>
            </div>
            <button onClick={() => navigate("/chats")} className="rounded-xl bg-navy px-4 py-2.5 text-sm font-extrabold text-white">محادثة</button>
          </div>

          <div className="mt-4 grid grid-cols-3 gap-2.5">
            <a href={`tel:${car.phone}`} className="flex items-center justify-center gap-1.5 rounded-xl bg-navy py-3 text-sm font-extrabold text-white"><Phone className="h-4 w-4" /> اتصال</a>
            <a href={`https://wa.me/${car.phone.replace("+", "")}`} target="_blank" rel="noreferrer" className="flex items-center justify-center gap-1.5 rounded-xl bg-[#22C15E] py-3 text-sm font-extrabold text-white">💬 واتساب</a>
            <button onClick={() => navigate("/chats")} className="rounded-xl bg-brand py-3 text-sm font-extrabold text-white">محادثة داخلية</button>
          </div>
          <div className="mt-3 flex gap-2">
            <button onClick={() => toggleCmp(car.id)} className={cn("flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-border bg-card py-2.5 text-[13px] font-extrabold", compare.has(car.id) && "border-emerald-300 text-emerald-600")}><Scale className="h-4 w-4" />{compare.has(car.id) ? "✓ في المقارنة" : "أضف للمقارنة"}</button>
            <button onClick={() => { navigator.clipboard?.writeText(location.href); toast.success("تم نسخ رابط الإعلان ✓"); }} className="flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-border bg-card py-2.5 text-[13px] font-extrabold"><Share2 className="h-4 w-4" /> مشاركة</button>
            <button onClick={() => setReportOpen(true)} className="flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-border bg-card py-2.5 text-[13px] font-extrabold text-red-500"><Flag className="h-4 w-4" /> إبلاغ</button>
            <button onClick={() => { blockSeller(car.seller); navigate("/browse"); }} className="flex flex-1 items-center justify-center gap-1.5 rounded-xl border border-border bg-card py-2.5 text-[13px] font-extrabold text-red-500"><ShieldOff className="h-4 w-4" /> حظر البائع</button>
          </div>
          <p className="mt-3 flex items-center gap-1.5 text-xs font-semibold text-muted-foreground"><Eye className="h-3.5 w-3.5" /> {fmt(car.views)} مشاهدة · إعلان رقم #{car.id} · <Bell className="h-3.5 w-3.5" /> سعر الصرف الرسمي: 134 ل.س/دولار</p>
        </div>
      </div>

      {reportOpen && (
        <div className="fixed inset-0 z-50 flex items-end justify-center bg-navy/60 sm:items-center" onClick={() => setReportOpen(false)}>
          <div className="w-full max-w-md rounded-t-3xl bg-background p-6 sm:rounded-3xl" onClick={(e) => e.stopPropagation()}>
            <h3 className="mb-4 text-lg font-black">⚠️ إبلاغ عن هذا الإعلان</h3>
            <div className="space-y-2">
              {["صور مسروقة / غير حقيقية", "سعر مضلل أو احتيال", "السيارة غير متوفرة", "بيانات تواصل وهمية", "إعلان مكرر"].map((r) => (
                <button key={r} onClick={() => setReason(r)} className={cn("flex w-full items-center gap-2.5 rounded-xl border px-3.5 py-3 text-start text-sm font-bold", reason === r ? "border-brand bg-orange-50 dark:bg-orange-950" : "border-border bg-card")}>
                  <span className={cn("grid h-5 w-5 place-items-center rounded-md border text-[11px] text-white", reason === r ? "border-brand bg-brand" : "border-slate-300")}>{reason === r ? "✓" : ""}</span>{r}
                </button>
              ))}
            </div>
            <div className="mt-4 flex gap-2">
              <button onClick={() => setReportOpen(false)} className="flex-1 rounded-xl border border-border bg-card py-3 font-extrabold">إلغاء</button>
              <button onClick={() => { if (!reason) { toast.error("اختر سبب البلاغ أولاً"); return; } addReport(car.id, reason); setReportOpen(false); toast.success("شكراً! تم إرسال البلاغ لفريق المراجعة ✓"); }} className="flex-1 rounded-xl bg-brand py-3 font-extrabold text-white">إرسال البلاغ</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

export { IMG };

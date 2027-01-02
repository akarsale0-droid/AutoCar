import React, { useEffect, useMemo, useRef, useState } from "react";
import { Link, useLocation } from "wouter";
import { BarChart3, Bell, Check, ChevronLeft, Heart, ImagePlus, LayoutGrid, MessageCircle, Moon, Pencil, Phone, Scale, Search, ShieldCheck, Sun, Trash2, TrendingUp, Users, X } from "lucide-react";
import { toast } from "sonner";
import { BRANDS, CITIES, IMG, LOCAL_SYMBOL, SEED_NOTIFS, SUPPORT_EMAIL, SUPPORT_WHATSAPP_DISPLAY, SUPPORT_WHATSAPP_LINK, bodyScore, carName, fmt, usd, allOriginal, type Car, type PartState } from "@/data";
import { useStore } from "@/store";
import { deleteOwnedCar, updateOwnedCar } from "@/lib/listing-management";
import { BodyDiagram, CarCard, EmptyState, Verified } from "@/components/widgets";
import { useTheme } from "@/contexts/ThemeContext";
import { cn } from "@/lib/utils";

const inp = "w-full rounded-xl border border-border bg-card px-3.5 py-3 text-sm font-semibold outline-none focus:border-brand";
const lbl = "mb-1.5 block text-[13px] font-extrabold";

/* ───────────────────────── SELL ───────────────────────── */
export function SellPage() {
  const { cars, setCars } = useStore();
  const [, navigate] = useLocation();
  const requestedEditId = new URLSearchParams(window.location.search).get("edit");
  const editId = requestedEditId ? Number(requestedEditId) : null;
  const editingCar = editId === null ? undefined : cars.find((car) => car.id === editId && car.mine);
  const initialized = useRef(false);
  const [step, setStep] = useState(0);
  const [brand, setBrand] = useState("تويوتا");
  const [model, setModel] = useState("كامري");
  const [year, setYear] = useState("2022");
  const [cond, setCond] = useState<"new" | "used">("used");
  const [city, setCity] = useState("دمشق");
  const [price, setPrice] = useState("");
  const [km, setKm] = useState("");
  const [fuel, setFuel] = useState("بنزين");
  const [trans, setTrans] = useState("أوتوماتيك");
  const [color, setColor] = useState("أبيض");
  const [engine, setEngine] = useState("2.0L");
  const [desc, setDesc] = useState("");
  const [photos, setPhotos] = useState<string[]>([]);
  const [parts, setParts] = useState<Record<string, PartState>>(allOriginal());
  const [draftAt, setDraftAt] = useState("");
  const fileRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (initialized.current) return;
    initialized.current = true;
    if (requestedEditId) {
      if (!editingCar) {
        toast.error("هذا الإعلان غير موجود ضمن إعلاناتك");
        navigate("/profile");
        return;
      }
      setBrand(editingCar.brand);
      setModel(editingCar.model);
      setYear(String(editingCar.year));
      setCond(editingCar.cond);
      setCity(editingCar.city);
      setPrice(String(editingCar.price));
      setKm(String(editingCar.km));
      setFuel(editingCar.fuel);
      setTrans(editingCar.trans);
      setColor(editingCar.color);
      setEngine(editingCar.engine);
      setDesc(editingCar.desc);
      setPhotos(editingCar.img ? [editingCar.img] : []);
      setParts(editingCar.parts);
      return;
    }
    try {
      const d = JSON.parse(localStorage.getItem("am_draft") ?? "null");
      if (d) { setBrand(d.brand ?? brand); setModel(d.model ?? model); setPrice(d.price ?? ""); setKm(d.km ?? ""); setDesc(d.desc ?? ""); setDraftAt(d.at ?? ""); }
    } catch { /* ignore */ }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const saveDraft = () => {
    if (requestedEditId) return;
    const at = new Date().toLocaleTimeString("ar", { hour: "2-digit", minute: "2-digit" });
    localStorage.setItem("am_draft", JSON.stringify({ brand, model, price, km, desc, at }));
    setDraftAt(at);
  };
  const models = BRANDS.find((b) => b.n === brand)?.models ?? [];

  const addPhotos = (files: FileList | null) => {
    if (!files) return;
    const arr = [...files].slice(0, 15 - photos.length);
    arr.forEach((f) => {
      const r = new FileReader();
      r.onload = () => setPhotos((p) => [...p, String(r.result)].slice(0, 15));
      r.readAsDataURL(f);
    });
    toast.success("تمت إضافة الصور وضغطها تلقائياً ✓");
    saveDraft();
  };
  const addDemoPhoto = () => {
    const pool = [IMG.camry, IMG.bmw, IMG.merc, IMG.tesla, IMG.nissan, IMG.audi, IMG.hyundai, IMG.kia];
    setPhotos((p) => [...p, pool[p.length % pool.length]].slice(0, 15));
    saveDraft();
  };

  const publish = () => {
    if (!price || +price <= 0) { toast.error("أدخل سعر السيارة أولاً"); setStep(1); return; }
    if (requestedEditId) {
      if (!editingCar) { toast.error("هذا الإعلان غير موجود ضمن إعلاناتك"); navigate("/profile"); return; }
      const result = updateOwnedCar(cars, editingCar.id, {
        brand, model, year: +year, price: +price, km: +km || 0, cond, fuel, trans,
        city, color, engine, img: photos[0] ?? "", parts,
        desc: desc || "سيارة بحالة ممتازة، صيانة دورية، جاهزة للفحص.",
      });
      if (!result.updated) { toast.error("لم نتمكن من تحديث هذا الإعلان"); return; }
      setCars(result.cars);
      toast.success("تم حفظ تعديلات الإعلان ✓");
      navigate("/profile");
      return;
    }
    const nc: Car = {
      id: Date.now(), brand, model, trim: "GLX", year: +year, price: +price, km: +km || 0,
      cond, fuel, trans, city, color, engine, body: "سيدان", img: photos[0] ?? IMG.camry,
      seller: "أنت (عبدالله محمد)", verified: true, phone: "+963955123456", parts,
      desc: desc || "سيارة بحالة ممتازة، صيانة دورية، جاهزة للفحص.", views: 0, days: 0, status: "pending", mine: true,
    };
    setCars([nc, ...cars]);
    localStorage.removeItem("am_draft");
    toast.success("🎉 تم نشر إعلانك! هو الآن قيد المراجعة وسيظهر خلال ساعات");
    navigate("/profile");
  };

  const next = () => { saveDraft(); setStep((s) => Math.min(3, s + 1)); };

  return (
    <div className="container max-w-3xl pt-6">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-black">{requestedEditId ? "تعديل الإعلان" : "بيع سيارتك"}</h1>
        {!requestedEditId && draftAt && <span className="text-xs font-extrabold text-emerald-600">💾 مسودة محفوظة {draftAt}</span>}
      </div>
      <div className="mt-4 flex gap-1.5">
        {[0, 1, 2, 3].map((i) => <i key={i} className={cn("h-1.5 flex-1 rounded-full", i <= step ? "bg-brand" : "bg-border")} />)}
      </div>
      <p className="mt-2 text-xs font-bold text-muted-foreground">{["البيانات الأساسية", "المواصفات والسعر", "الصور (حتى 15)", "فحص الهيكل"][step]} — خطوة {step + 1} من 4</p>

      <div className="mt-5 rounded-3xl border border-border bg-card p-5 sm:p-6">
        {step === 0 && (
          <div className="space-y-3.5">
            <div className="grid grid-cols-2 gap-3">
              <label><span className={lbl}>الماركة *</span><select className={inp} value={brand} onChange={(e) => { setBrand(e.target.value); setModel(BRANDS.find((b) => b.n === e.target.value)?.models[0] ?? ""); }}>
                {BRANDS.map((b) => <option key={b.n}>{b.n}</option>)}
              </select></label>
              <label><span className={lbl}>الموديل *</span><select className={inp} value={model} onChange={(e) => setModel(e.target.value)}>
                {models.map((m) => <option key={m}>{m}</option>)}
              </select></label>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <label><span className={lbl}>السنة *</span><select className={inp} value={year} onChange={(e) => setYear(e.target.value)}>
                {[...Array(16)].map((_, i) => <option key={i}>{2025 - i}</option>)}
              </select></label>
              <label><span className={lbl}>الحالة</span><select className={inp} value={cond} onChange={(e) => setCond(e.target.value as "new" | "used")}>
                <option value="used">مستعملة</option><option value="new">جديدة</option>
              </select></label>
            </div>
            <label><span className={lbl}>المدينة</span><select className={inp} value={city} onChange={(e) => setCity(e.target.value)}>
              {CITIES.map((c) => <option key={c}>{c}</option>)}
            </select></label>
          </div>
        )}
        {step === 1 && (
          <div className="space-y-3.5">
            <div className="grid grid-cols-2 gap-3">
              <label><span className={lbl}>السعر (ل.س — ليرة سورية جديدة) *</span><input className={inp} type="number" inputMode="numeric" placeholder="15,800,000" value={price} onChange={(e) => setPrice(e.target.value)} /></label>
              <label><span className={lbl}>الكيلومترات</span><input className={inp} type="number" inputMode="numeric" placeholder="45,000" value={km} onChange={(e) => setKm(e.target.value)} /></label>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <label><span className={lbl}>الوقود</span><select className={inp} value={fuel} onChange={(e) => setFuel(e.target.value)}><option>بنزين</option><option>ديزل</option><option>كهرباء</option><option>هجين</option></select></label>
              <label><span className={lbl}>ناقل الحركة</span><select className={inp} value={trans} onChange={(e) => setTrans(e.target.value)}><option>أوتوماتيك</option><option>عادي</option></select></label>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <label><span className={lbl}>اللون الخارجي</span><select className={inp} value={color} onChange={(e) => setColor(e.target.value)}><option>أبيض</option><option>أسود</option><option>فضي</option><option>أحمر</option><option>أزرق</option><option>رمادي</option></select></label>
              <label><span className={lbl}>المحرك</span><select className={inp} value={engine} onChange={(e) => setEngine(e.target.value)}><option>1.5L</option><option>1.6L</option><option>2.0L</option><option>2.5L</option><option>3.5L V6</option><option>كهربائي</option></select></label>
            </div>
            <label><span className={lbl}>الوصف</span><textarea className={inp} rows={3} placeholder="اكتب حالة السيارة، الصيانة، سبب البيع..." value={desc} onChange={(e) => setDesc(e.target.value)} /></label>
          </div>
        )}
        {step === 2 && (
          <div>
            <p className="mb-3 text-[13px] font-semibold leading-6 text-muted-foreground">حتى 15 صورة · تُضغط تلقائياً قبل الرفع · الصورة الأولى هي الغلاف</p>
            <input ref={fileRef} type="file" accept="image/*" multiple hidden onChange={(e) => addPhotos(e.target.files)} />
            <div className="grid grid-cols-3 gap-2.5 sm:grid-cols-4">
              {photos.map((p, i) => (
                <div key={i} className="relative aspect-square overflow-hidden rounded-2xl">
                  <img src={p} alt="" className="h-full w-full object-cover" />
                  {i === 0 && <span className="absolute bottom-1.5 start-1.5 rounded-lg bg-brand px-2 py-0.5 text-[10px] font-extrabold text-white">غلاف</span>}
                  <button onClick={() => setPhotos(photos.filter((_, j) => j !== i))} className="absolute top-1.5 end-1.5 grid h-6 w-6 place-items-center rounded-full bg-black/60 text-white"><X className="h-3.5 w-3.5" /></button>
                </div>
              ))}
              {photos.length < 15 && (
                <button onClick={() => fileRef.current?.click()} className="flex aspect-square flex-col items-center justify-center gap-1 rounded-2xl border-2 border-dashed border-slate-300 text-xs font-extrabold text-muted-foreground">
                  <ImagePlus className="h-6 w-6 text-brand" /> إضافة صورة
                </button>
              )}
            </div>
            <div className="mt-3 flex flex-wrap items-center gap-2">
              <button onClick={addDemoPhoto} className="rounded-xl border border-border px-3.5 py-2 text-xs font-extrabold">+ صورة تجريبية</button>
              <span className="text-xs font-bold text-muted-foreground">{photos.length} / 15 صورة</span>
            </div>
          </div>
        )}
        {step === 3 && (
          <div>
            <p className="mb-3 text-[13px] font-semibold leading-6 text-muted-foreground">انقر كل قطعة لتحديد حالتها — هذا يبني ثقة المشتري ويسرّع البيع:</p>
            <BodyDiagram parts={parts} interactive onChange={(p) => { setParts(p); saveDraft(); }} />
          </div>
        )}
        <div className="mt-6 flex gap-2.5">
          {step > 0 && <button onClick={() => setStep(step - 1)} className="flex-1 rounded-xl border border-border py-3 font-extrabold">رجوع</button>}
          {step < 3
            ? <button onClick={next} className="flex-1 rounded-xl bg-brand py-3 font-extrabold text-white">التالي ←</button>
            : <button onClick={publish} className="flex-1 rounded-xl bg-brand py-3 font-extrabold text-white">{requestedEditId ? "حفظ التعديلات" : "🚀 نشر الإعلان"}</button>}
        </div>
      </div>
    </div>
  );
}

/* ───────────────────────── FAVORITES + COMPARE ───────────────────────── */
export function FavoritesPage() {
  const { cars, favs, compare, toggleFav, toggleCmp } = useStore();
  const [, navigate] = useLocation();
  const list = cars.filter((c) => favs.has(c.id));
  return (
    <div className="container pt-6">
      <h1 className="text-2xl font-black">المفضلة</h1>
      <p className="mt-1 text-sm font-semibold text-muted-foreground">حدد حتى 3 سيارات للمقارنة المباشرة</p>
      {list.length === 0 ? (
        <EmptyState icon={<Heart className="h-14 w-14" />} title="لا توجد سيارات مفضلة بعد" body="اضغط القلب على أي سيارة لحفظها هنا ومقارنتها"
          action={<Link href="/browse" className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">تصفح السيارات</Link>} />
      ) : (
        <div className="mt-5 grid grid-cols-2 gap-3 lg:grid-cols-4">
          {list.map((c) => <CarCard key={c.id} car={c} fav cmp={compare.has(c.id)} onFav={toggleFav} onCmp={toggleCmp} onOpen={(id) => navigate(`/car/${id}`)} />)}
        </div>
      )}
      {compare.size > 0 && (
        <div className="sticky bottom-24 mt-6 md:bottom-6">
          <button onClick={() => navigate("/compare")} className="flex w-full items-center justify-center gap-2 rounded-2xl bg-navy py-3.5 font-black text-white shadow-xl"><Scale className="h-5 w-5" /> قارن {compare.size} سيارة الآن</button>
        </div>
      )}
    </div>
  );
}

export function ComparePage() {
  const { cars, compare } = useStore();
  const [, navigate] = useLocation();
  const list = cars.filter((c) => compare.has(c.id));
  if (list.length < 2) {
    return <div className="container pt-6"><EmptyState icon={<Scale className="h-14 w-14" />} title="أضف سيارتين على الأقل للمقارنة" body="من بطاقة أي سيارة اضغط «قارن» — حتى 3 سيارات"
      action={<Link href="/favorites" className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">اذهب للمفضلة</Link>} /></div>;
  }
  const rows: { label: string; f: (c: Car) => string; best?: (c: Car) => number; lower?: boolean }[] = [
    { label: "السعر", f: (c) => `${fmt(c.price)} ${LOCAL_SYMBOL} (≈ $${fmt(usd(c.price))})`, best: (c) => c.price, lower: true },
    { label: "السنة", f: (c) => `${c.year}`, best: (c) => c.year },
    { label: "الكيلومترات", f: (c) => `${fmt(c.km)} كم`, best: (c) => c.km, lower: true },
    { label: "الوقود", f: (c) => c.fuel },
    { label: "ناقل الحركة", f: (c) => c.trans },
    { label: "المحرك", f: (c) => c.engine },
    { label: "المدينة", f: (c) => c.city },
    { label: "الحالة", f: (c) => c.cond === "new" ? "جديدة" : "مستعملة" },
    { label: "نظافة الهيكل", f: (c) => `${bodyScore(c.parts)}%`, best: (c) => bodyScore(c.parts) },
  ];
  return (
    <div className="container max-w-4xl pt-6">
      <h1 className="text-2xl font-black">⚖️ مقارنة السيارات</h1>
      <div className="mt-5 overflow-x-auto rounded-3xl border border-border bg-card">
        <table className="w-full min-w-130 border-collapse text-sm">
          <thead>
            <tr className="border-b border-border bg-muted/50">
              <th className="w-32 p-3" />
              {list.map((c) => (
                <th key={c.id} className="p-3 text-center">
                  <img src={c.img} alt="" className="h-20 w-full rounded-xl object-cover" />
                  <div className="mt-2 font-black">{carName(c)}</div>
                  <div className="text-xs font-bold text-brand">{fmt(c.price)} {LOCAL_SYMBOL} <span className="text-muted-foreground">≈ ${fmt(usd(c.price))}</span></div>
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {rows.map((r) => {
              let bestV: number | undefined;
              if (r.best) { const vals = list.map(r.best); bestV = r.lower ? Math.min(...vals) : Math.max(...vals); }
              return (
                <tr key={r.label} className="border-b border-border last:border-0">
                  <td className="p-3 font-bold text-muted-foreground">{r.label}</td>
                  {list.map((c) => {
                    const win = r.best && r.best(c) === bestV;
                    return <td key={c.id} className={cn("p-3 text-center font-bold", win && "font-black text-emerald-600")}>{r.f(c)}{win ? " ✓" : ""}</td>;
                  })}
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      <div className="mt-4 flex flex-wrap gap-2">
        {list.map((c) => <button key={c.id} onClick={() => navigate(`/car/${c.id}`)} className="flex-1 rounded-xl bg-navy py-3 text-sm font-extrabold text-white">عرض {c.brand} ←</button>)}
      </div>
      <p className="mt-3 text-center text-xs font-semibold text-muted-foreground">✓ تعني الأفضل في هذا البند بين السيارات المقارنة</p>
    </div>
  );
}

/* ───────────────────────── CHAT ───────────────────────── */
export function ChatsPage() {
  const { convs, setConvs } = useStore();
  const [activeId, setActiveId] = useState<number | null>(null);
  const [draft, setDraft] = useState("");
  const active = convs.find((c) => c.id === activeId) ?? null;
  const bottomRef = useRef<HTMLDivElement>(null);
  useEffect(() => { bottomRef.current?.scrollIntoView({ behavior: "smooth" }); }, [active?.msgs.length, activeId]);

  const open = (id: number) => { setActiveId(id); setConvs(convs.map((c) => c.id === id ? { ...c, unread: 0 } : c)); };
  const send = () => {
    const t = draft.trim(); if (!t || !active) return;
    const now = new Date().toLocaleTimeString("ar", { hour: "2-digit", minute: "2-digit" });
    setConvs(convs.map((c) => c.id === active.id ? { ...c, last: t, time: "الآن", msgs: [...c.msgs, { from: "me" as const, text: t, time: now }] } : c));
    setDraft("");
    setTimeout(() => {
      setConvs((prev) => prev.map((c) => c.id === active.id ? { ...c, last: "شكراً لتواصلك! سأرد عليك بالتفاصيل خلال دقائق 👍", msgs: [...c.msgs, { from: "them" as const, text: "شكراً لتواصلك! سأرد عليك بالتفاصيل خلال دقائق 👍", time: now }] } : c));
    }, 1300);
  };

  return (
    <div className="container max-w-5xl pt-6">
      <h1 className="text-2xl font-black">محادثاتي</h1>
      <div className="mt-5 grid gap-4 lg:grid-cols-[340px_1fr]">
        <div className={cn("space-y-2.5", active && "hidden lg:block")}>
          {convs.map((c) => (
            <button key={c.id} onClick={() => open(c.id)} className={cn("flex w-full items-center gap-3 rounded-2xl border bg-card p-3.5 text-start transition", activeId === c.id ? "border-brand shadow-md" : "border-border hover:border-brand/50")}>
              <span className="grid h-12 w-12 shrink-0 place-items-center rounded-full bg-navy2 font-black text-white">{c.name[0]}</span>
              <span className="min-w-0 flex-1">
                <b className="block truncate text-sm">{c.name}</b>
                <span className="block text-[11px] font-bold text-brand">{c.car}</span>
                <span className="block truncate text-xs text-muted-foreground">{c.last}</span>
              </span>
              <span className="shrink-0 text-left">
                <span className="block text-[10px] font-semibold text-muted-foreground">{c.time}</span>
                {c.unread > 0 && <span className="mt-1 inline-block rounded-full bg-brand px-2 py-0.5 text-[11px] font-extrabold text-white">{c.unread}</span>}
              </span>
            </button>
          ))}
          {convs.length === 0 && <EmptyState icon={<MessageCircle className="h-12 w-12" />} title="لا محادثات بعد" body="ابدأ محادثة مع أي بائع من صفحة تفاصيل السيارة" />}
        </div>

        <div className={cn("flex min-h-120 flex-col overflow-hidden rounded-3xl border border-border bg-card", !active && "hidden lg:flex")}>
          {active ? (
            <>
              <div className="flex items-center gap-3 border-b border-border p-4">
                <button onClick={() => setActiveId(null)} className="grid h-9 w-9 place-items-center rounded-xl bg-muted lg:hidden"><ChevronLeft className="h-5 w-5 rotate-180" /></button>
                <span className="grid h-10 w-10 place-items-center rounded-full bg-navy2 font-black text-white">{active.name[0]}</span>
                <div className="flex-1">
                  <b className="block text-sm">{active.name}</b>
                  <span className="text-[11px] font-bold text-emerald-600">● متصل الآن · {active.car}</span>
                </div>
                <a href="tel:+963955123456" className="grid h-10 w-10 place-items-center rounded-xl bg-muted"><Phone className="h-4.5 w-4.5" /></a>
              </div>
              <div className="flex-1 space-y-2.5 overflow-y-auto bg-[#EAF0F8] p-4 dark:bg-navy/40" style={{ maxHeight: 520 }}>
                {active.msgs.map((m, i) => (
                  <div key={i} className={cn("max-w-[78%] rounded-2xl px-3.5 py-2.5 text-sm leading-6 shadow-sm", m.from === "me" ? "ms-auto rounded-bl-md bg-brand text-white" : "me-auto rounded-br-md bg-card")}>
                    {m.text}
                    <span className={cn("mt-0.5 block text-[10px]", m.from === "me" ? "text-white/70" : "text-muted-foreground")}>{m.time}</span>
                  </div>
                ))}
                <div ref={bottomRef} />
              </div>
              <form onSubmit={(e) => { e.preventDefault(); send(); }} className="flex items-center gap-2 border-t border-border p-3">
                <input value={draft} onChange={(e) => setDraft(e.target.value)} placeholder="اكتب رسالتك..." className="flex-1 rounded-full bg-muted px-4 py-3 text-sm font-semibold outline-none" />
                <button className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-brand text-white shadow-lg shadow-brand/30">➤</button>
              </form>
            </>
          ) : (
            <EmptyState icon={<MessageCircle className="h-14 w-14" />} title="اختر محادثة" body="اختر محادثة من القائمة لبدء المراسلة — الرسائل تُحفظ على جهازك" />
          )}
        </div>
      </div>
    </div>
  );
}

/* ───────────────────────── PROFILE ───────────────────────── */
function profileLinks(navigate: (to: string) => void): { icon: React.ReactNode; t: string; s: string; fn: () => void }[] {
  return [
    { icon: <MessageCircle className="h-5 w-5" />, t: "محادثاتي", s: "رسائل المشترين والبائعين", fn: () => navigate("/chats") },
    { icon: <Bell className="h-5 w-5" />, t: "الإشعارات", s: "تنبيهات البحث والعروض", fn: () => navigate("/notifications") },
    { icon: <ShieldCheck className="h-5 w-5" />, t: "لوحة المدير", s: "إعلانات، مستخدمون، بلاغات، إحصائيات", fn: () => navigate("/admin") },
    { icon: <LayoutGrid className="h-5 w-5" />, t: "المفضلة والمقارنة", s: "سياراتك المحفوظة", fn: () => navigate("/favorites") },
  ];
}

const STATUS_LBL: Record<string, { ar: string; cls: string }> = {
  published: { ar: "منشور", cls: "bg-emerald-100 text-emerald-700" },
  pending: { ar: "قيد المراجعة", cls: "bg-amber-100 text-amber-700" },
  rejected: { ar: "مرفوض", cls: "bg-red-100 text-red-700" },
  sold: { ar: "مباع", cls: "bg-slate-200 text-slate-600" },
};
export function ProfilePage() {
  const { cars, setCars } = useStore();
  const [, navigate] = useLocation();
  const { theme, toggleTheme } = useTheme();
  const [tab, setTab] = useState("all");
  const mine = cars.filter((c) => c.mine);
  const list = tab === "all" ? mine : mine.filter((c) => c.status === tab);
  const markSold = (id: number) => { setCars(cars.map((c) => c.id === id && c.mine ? { ...c, status: "sold" as const } : c)); toast.success("تم تعليم الإعلان كمباع ✓"); };
  const removeListing = (id: number) => {
    const car = mine.find((item) => item.id === id);
    if (!car || !window.confirm(`هل تريد حذف إعلان ${carName(car)} نهائيًا؟`)) return;
    const result = deleteOwnedCar(cars, id);
    if (!result.deleted) { toast.error("لم نتمكن من حذف هذا الإعلان"); return; }
    setCars(result.cars);
    toast.success("تم حذف الإعلان");
  };

  return (
    <div className="container max-w-4xl pt-6">
      <div className="flex flex-wrap items-center gap-4 rounded-3xl bg-gradient-to-l from-navy to-navy2 p-6 text-white">
        <span className="grid h-16 w-16 shrink-0 place-items-center rounded-full bg-brand text-2xl font-black">ع</span>
        <div className="flex-1">
          <b className="flex items-center gap-1.5 text-xl font-black">عبدالله محمد <Verified /></b>
          <p className="text-sm text-slate-300">معرض النخبة للسيارات · دمشق</p>
          <p className="text-sm font-bold text-orange-200">عضو منذ 2021 · ⭐ 4.9 (132 تقييم)</p>
        </div>
        <button onClick={() => navigate("/sell")} className="rounded-xl bg-brand px-5 py-3 font-extrabold text-white">+ أضف إعلان</button>
      </div>

      <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-4">
        {[[String(mine.filter((c) => c.status === "published").length), "إعلانات منشورة"], [String(mine.filter((c) => c.status === "pending").length), "قيد المراجعة"], ["18", "محادثة جديدة"], ["💰 2.4M ل.س", "مبيعات هذا العام"]].map(([v, l]) => (
          <div key={l} className="rounded-2xl border border-border bg-card p-4 text-center"><b className="block text-2xl font-black">{v}</b><span className="text-xs font-bold text-muted-foreground">{l}</span></div>
        ))}
      </div>

      <h2 className="mt-8 mb-3 text-lg font-black">إعلاناتي</h2>
      <div className="no-scrollbar flex gap-2 overflow-x-auto pb-1">
        {[["all", "الكل"], ["pending", "قيد المراجعة"], ["published", "منشور"], ["rejected", "مرفوض"], ["sold", "مباع"]].map(([v, l]) => (
          <button key={v} onClick={() => setTab(v)} className={cn("shrink-0 rounded-full border px-4 py-2 text-[13px] font-extrabold", tab === v ? "border-brand bg-brand text-white" : "border-border bg-card")}>{l}</button>
        ))}
      </div>
      <div className="mt-4 space-y-3">
        {list.length === 0 && <div className="rounded-3xl border border-border bg-card"><EmptyState icon={<Search className="h-12 w-12" />} title="لا إعلانات هنا" body="إعلاناتك بهذه الحالة ستظهر هنا" action={<button onClick={() => navigate("/sell")} className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">+ أضف إعلان</button>} /></div>}
        {list.map((c) => (
          <div key={c.id} className="flex gap-3.5 rounded-3xl border border-border bg-card p-3.5">
            <img src={c.img} alt="" onClick={() => navigate(`/car/${c.id}`)} className="h-24 w-32 shrink-0 cursor-pointer rounded-2xl object-cover sm:h-28 sm:w-44" />
            <div className="min-w-0 flex-1 py-1">
              <button onClick={() => navigate(`/car/${c.id}`)} className="text-start font-black hover:text-brand">{carName(c)} · {c.year}</button>
              <div className="text-brand font-black">{fmt(c.price)} {LOCAL_SYMBOL} <small className="font-bold text-muted-foreground">≈ ${fmt(usd(c.price))} دولار</small></div>
              <span className={cn("mt-1.5 inline-block rounded-full px-2.5 py-0.5 text-[11px] font-extrabold", STATUS_LBL[c.status ?? "published"].cls)}>{STATUS_LBL[c.status ?? "published"].ar}</span>
              {c.reason && <p className="mt-1.5 text-xs font-bold text-red-500">{c.reason}</p>}
              <p className="mt-1 text-[11px] font-semibold text-muted-foreground">👁 {fmt(c.views)} مشاهدة · 🛣️ {fmt(c.km)} كم</p>
              <div className="mt-2 flex flex-wrap gap-2">
                {c.status === "published" && <button onClick={() => markSold(c.id)} className="rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-extrabold text-white">تعليم كمباع</button>}
                <button onClick={() => navigate(`/sell?edit=${c.id}`)} className="inline-flex items-center gap-1 rounded-lg bg-brand px-3 py-1.5 text-xs font-extrabold text-white"><Pencil className="h-3.5 w-3.5" /> تعديل</button>
                {c.status === "rejected" && <span className="sr-only">يمكن حفظ التعديل ثم متابعة حالة الإعلان</span>}
                <button onClick={() => removeListing(c.id)} className="inline-flex items-center gap-1 rounded-lg border border-red-200 px-3 py-1.5 text-xs font-extrabold text-red-600 hover:bg-red-50"><Trash2 className="h-3.5 w-3.5" /> حذف</button>
                <button onClick={() => navigate(`/car/${c.id}`)} className="rounded-lg border border-border px-3 py-1.5 text-xs font-extrabold">عرض الإعلان</button>
              </div>
            </div>
          </div>
        ))}
      </div>

      <div className="mt-8 space-y-2.5 pb-4">
        {profileLinks(navigate).map((r) => (
          <button key={r.t} onClick={r.fn} className="flex w-full items-center gap-3.5 rounded-2xl border border-border bg-card p-4 text-start hover:border-brand/50">
            <span className="grid h-11 w-11 place-items-center rounded-xl bg-muted text-navy dark:text-white">{r.icon}</span>
            <span className="flex-1"><b className="block text-sm">{r.t}</b><span className="text-xs text-muted-foreground">{r.s}</span></span>
            <ChevronLeft className="h-5 w-5 text-slate-300" />
          </button>
        ))}
        <div className="rounded-2xl border border-border bg-card p-4">
          <b className="block text-sm">الدعم والتواصل — متجر السيارات</b>
          <p className="mt-1 text-xs leading-6 text-muted-foreground">للدعم الفني والاستفسارات تواصل معنا مباشرة:</p>
          <div className="mt-2 flex flex-wrap gap-2">
            <a href={`mailto:${SUPPORT_EMAIL}`} className="rounded-xl bg-navy px-3.5 py-2 text-xs font-extrabold text-white" dir="ltr">{SUPPORT_EMAIL}</a>
            <a href={SUPPORT_WHATSAPP_LINK} target="_blank" rel="noreferrer" className="rounded-xl bg-[#22C15E] px-3.5 py-2 text-xs font-extrabold text-white">واتس : <span dir="ltr">{SUPPORT_WHATSAPP_DISPLAY}</span></a>
          </div>
          <p className="mt-2 text-[11px] font-semibold text-muted-foreground">السعر بالليرة السورية الجديدة وما يقابلها بالدولار حسب نشرة المصرف المركزي السوري (134 ل.س/دولار)</p>
        </div>
        <button onClick={toggleTheme} className="flex w-full items-center gap-3.5 rounded-2xl border border-border bg-card p-4 text-start">
          <span className="grid h-11 w-11 place-items-center rounded-xl bg-muted text-navy dark:text-white">{theme === "dark" ? <Sun className="h-5 w-5" /> : <Moon className="h-5 w-5" />}</span>
          <span className="flex-1"><b className="block text-sm">الوضع الداكن</b><span className="text-xs text-muted-foreground">فاتح / داكن — يُحفظ تلقائياً</span></span>
          <span className={cn("relative h-7 w-12 rounded-full transition", theme === "dark" ? "bg-brand" : "bg-slate-300")}><i className={cn("absolute top-1 h-5 w-5 rounded-full bg-white shadow transition-all", theme === "dark" ? "start-6" : "start-1")} /></span>
        </button>
        <p className="pt-3 text-center text-[11px] font-semibold text-muted-foreground">متجر السيارات — نسخة الويب الدائمة · البيانات التجريبية محفوظة على جهازك</p>
      </div>
    </div>
  );
}

/* ───────────────────────── NOTIFICATIONS ───────────────────────── */
export function NotificationsPage() {
  const [items, setItems] = useState(SEED_NOTIFS);
  return (
    <div className="container max-w-2xl pt-6">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-black">الإشعارات</h1>
        <button onClick={() => { setItems(items.map((n) => ({ ...n, unread: false }))); toast.success("تم تعليم الكل كمقروء ✓"); }} className="rounded-xl border border-border bg-card px-4 py-2 text-sm font-extrabold">تعليم الكل كمقروء</button>
      </div>
      <div className="mt-5 space-y-2.5">
        {items.map((n, i) => (
          <div key={i} className={cn("flex items-start gap-3.5 rounded-2xl border bg-card p-4", n.unread ? "border-brand/40" : "border-border")}>
            <span className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-muted text-xl">{n.icon}</span>
            <div className="flex-1">
              <b className="text-sm">{n.title}</b>
              <p className="mt-0.5 text-[13px] leading-6 text-muted-foreground">{n.body}</p>
              <span className="text-[11px] font-semibold text-muted-foreground">{n.time}</span>
            </div>
            {n.unread && <i className="mt-1.5 h-2.5 w-2.5 shrink-0 rounded-full bg-brand" />}
          </div>
        ))}
      </div>
    </div>
  );
}

/* ───────────────────────── ADMIN ───────────────────────── */
export function AdminPage() {
  const { cars, setCars, reports } = useStore();
  const [, navigate] = useLocation();
  const [tab, setTab] = useState("ads");
  const moderate = (id: number, st: "published" | "rejected") => {
    setCars(cars.map((c) => c.id === id ? { ...c, status: st, reason: st === "rejected" ? "رُفض من الإدارة — راجع بيانات الإعلان" : undefined } : c));
    toast.success(st === "published" ? "تمت الموافقة على الإعلان ✓ ونُشر الآن" : "تم رفض الإعلان");
  };
  const pending = cars.filter((c) => c.status === "pending");
  const stats: [string, string, string, React.ReactNode][] = [
    ["12,480", "إعلان نشط", "▲ 12% هذا الشهر", <LayoutGrid key="i" className="h-5 w-5" />],
    ["48,210", "مستخدم", "▲ 8%", <Users key="i" className="h-5 w-5" />],
    [String(pending.length), "بانتظار المراجعة", "تحتاج قرارك", <ShieldCheck key="i" className="h-5 w-5" />],
    [String(9 + reports.length), "بلاغات مفتوحة", "منها بلاغاتك التجريبية", <BarChart3 key="i" className="h-5 w-5" />],
  ];
  return (
    <div className="container pt-6">
      <div className="flex flex-wrap items-center gap-3">
        <h1 className="text-2xl font-black">🛡️ لوحة المدير</h1>
        <span className="rounded-full bg-emerald-100 px-3 py-1 text-xs font-extrabold text-emerald-700">صلاحية من السيرفر فقط</span>
      </div>
      <div className="mt-5 grid grid-cols-2 gap-3 lg:grid-cols-4">
        {stats.map(([v, l, d, icon]) => (
          <div key={l} className="rounded-2xl border border-border bg-card p-4">
            <div className="flex items-center justify-between"><b className="text-2xl font-black">{v}</b><span className="text-brand">{icon}</span></div>
            <span className="text-[13px] font-bold text-muted-foreground">{l}</span>
            <div className="mt-0.5 flex items-center gap-1 text-[11px] font-extrabold text-emerald-600"><TrendingUp className="h-3 w-3" />{d}</div>
          </div>
        ))}
      </div>

      <div className="mt-4 rounded-3xl border border-border bg-card p-5">
        <h3 className="font-black">📈 الإعلانات المنشورة — آخر 7 أيام</h3>
        <div className="mt-4 flex h-32 items-end gap-2 px-1 pb-6">
          {[45, 62, 88, 70, 55, 95, 78].map((v, i) => (
            <div key={i} className="group relative flex-1">
              <div className={cn("rounded-t-lg transition-all group-hover:opacity-80", v > 85 ? "bg-gradient-to-t from-brand-dark to-brand" : "bg-gradient-to-t from-navy to-navy2")} style={{ height: `${v}%`, minHeight: 24 }} />
              <span className="absolute -bottom-6 inset-x-0 text-center text-[10px] font-bold text-muted-foreground">{["السبت", "الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة"][i]}</span>
              <span className="absolute -top-6 inset-x-0 text-center text-[11px] font-black text-brand">{v * 14}</span>
            </div>
          ))}
        </div>
      </div>

      <div className="no-scrollbar mt-6 flex gap-2 overflow-x-auto pb-1">
        {[["ads", "الإعلانات"], ["users", "المستخدمون"], ["reports", `البلاغات${reports.length ? ` (${reports.length})` : ""}`], ["brands", "الماركات"]].map(([v, l]) => (
          <button key={v} onClick={() => setTab(v)} className={cn("shrink-0 rounded-full border px-4 py-2.5 text-sm font-extrabold", tab === v ? "border-brand bg-brand text-white" : "border-border bg-card")}>{l}</button>
        ))}
      </div>

      <div className="mt-4 space-y-2.5 pb-4">
        {tab === "ads" && (pending.length === 0
          ? <EmptyState icon={<Check className="h-14 w-14 text-emerald-500" />} title="لا إعلانات بانتظار المراجعة" body="كل شيء مراجَع — عمل رائع!" />
          : pending.map((c) => (
            <div key={c.id} className="flex flex-wrap items-center gap-3 rounded-2xl border border-border bg-card p-3.5">
              <img src={c.img} alt="" onClick={() => navigate(`/car/${c.id}`)} className="h-14 w-20 cursor-pointer rounded-xl object-cover" />
              <div className="min-w-40 flex-1">
                <b className="text-sm">{carName(c)} · {c.year}</b>
                <span className="block text-xs font-semibold text-muted-foreground">{c.seller} · {fmt(c.price)} {LOCAL_SYMBOL} · {c.city}</span>
              </div>
              <button onClick={() => moderate(c.id, "published")} className="rounded-xl bg-emerald-600 px-4 py-2 text-sm font-extrabold text-white">موافقة ونشر</button>
              <button onClick={() => moderate(c.id, "rejected")} className="rounded-xl border border-red-200 bg-red-50 px-4 py-2 text-sm font-extrabold text-red-600 dark:bg-red-950">رفض</button>
            </div>
          )))}
        {tab === "users" && [["عبدالله محمد", "معرض موثّق ✓ · 6 إعلانات", "ع"], ["محمد الشمري", "فردي · إعلانان", "م"], ["سارة العتيبي", "فردية · إعلان واحد", "س"], ["الخليج للسيارات", "معرض موثّق ✓ · 24 إعلاناً", "خ"]].map(([n, s, i]) => (
          <div key={n} className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3.5">
            <span className="grid h-11 w-11 place-items-center rounded-full bg-navy font-black text-white">{i}</span>
            <div className="flex-1"><b className="text-sm">{n}</b><span className="block text-xs text-muted-foreground">{s}</span></div>
            <button onClick={() => toast.success(`فتح ملف المستخدم: ${n}`)} className="rounded-xl border border-border px-4 py-2 text-sm font-extrabold">إدارة</button>
          </div>
        ))}
        {tab === "reports" && (reports.length === 0
          ? <EmptyState icon={<ShieldCheck className="h-14 w-14" />} title="لا بلاغات جديدة منك" body="البلاغات التجريبية: أبلغ عن أي إعلان من صفحة تفاصيله وستظهر هنا للمراجعة" />
          : reports.map((r, i) => {
            const c = cars.find((x) => x.id === r.carId);
            return (
              <div key={i} className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3.5">
                <span className="grid h-11 w-11 place-items-center rounded-xl bg-red-100 text-lg font-black text-red-500">!</span>
                <div className="flex-1"><b className="text-sm">بلاغ: {r.reason}</b><span className="block text-xs text-muted-foreground">على إعلان {c ? carName(c) : `#${r.carId}`} — بانتظار التحقق</span></div>
                <button onClick={() => toast.success("تم فتح البلاغ في صفحة المراجعة")} className="rounded-xl bg-navy px-4 py-2 text-sm font-extrabold text-white">فتح</button>
              </div>
            );
          }))}
        {tab === "brands" && BRANDS.slice(0, 8).map((b, i) => (
          <div key={b.n} className="flex items-center gap-3 rounded-2xl border border-border bg-card p-3.5">
            <span className="grid h-11 w-11 place-items-center rounded-full bg-muted font-black text-navy dark:text-white">{b.i}</span>
            <div className="flex-1"><b className="text-sm">{b.n} <small className="font-semibold text-muted-foreground">({b.en})</small></b><span className="block text-xs text-muted-foreground">{b.models.length} موديلات · {fmt(400 + i * 137)} إعلان</span></div>
            <button onClick={() => toast.success(`تعديل ماركة ${b.n} — تُدار الماركات والموديلات من قاعدة البيانات`)} className="rounded-xl border border-border px-4 py-2 text-sm font-extrabold">تعديل</button>
          </div>
        ))}
        {tab === "brands" && <button onClick={() => toast.success("أضف ماركة جديدة من لوحة التحكم — تظهر فوراً في الفلاتر")} className="w-full rounded-2xl bg-brand py-3.5 font-black text-white">+ إضافة ماركة</button>}
      </div>
    </div>
  );
}

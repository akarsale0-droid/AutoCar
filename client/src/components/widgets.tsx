import { useState } from "react";
import { Heart, Scale, Check, BadgeCheck, SearchX, WifiOff, CarFront } from "lucide-react";
import { toast } from "sonner";
import { LOCAL_SYMBOL, PARTS, PART_STATES, bodyScore, carName, fmt, usd, type Car, type PartState } from "@/data";
import { cn } from "@/lib/utils";

export function CarCard({ car, fav, cmp, onFav, onCmp, onOpen }: {
  car: Car; fav: boolean; cmp: boolean;
  onFav: (id: number) => void; onCmp: (id: number) => void; onOpen: (id: number) => void;
}) {
  return (
    <article onClick={() => onOpen(car.id)} className="group cursor-pointer overflow-hidden rounded-[18px] border border-border bg-card shadow-sm transition hover:shadow-md">
      <div className="relative h-40 overflow-hidden sm:h-44">
        <img src={car.img} alt={carName(car)} loading="lazy" className="h-full w-full object-cover transition duration-500 group-hover:scale-105" />
        <span className={cn("absolute top-2.5 start-2.5 rounded-full px-2.5 py-1 text-[11px] font-extrabold text-white", car.feat ? "bg-brand" : car.cond === "new" ? "bg-emerald-600" : "bg-navy")}>
          {car.feat ? "⭐ مميز" : car.cond === "new" ? "جديدة" : "مستعملة"}
        </span>
        <button onClick={(e) => { e.stopPropagation(); onFav(car.id); }} aria-label="المفضلة"
          className={cn("absolute top-2 end-2 grid h-8 w-8 place-items-center rounded-full bg-white/95 shadow", fav ? "text-red-500" : "text-slate-400")}>
          <Heart className={cn("h-4.5 w-4.5", fav && "fill-red-500")} />
        </button>
      </div>
      <div className="p-3.5">
        <h3 className="line-clamp-2 min-h-10 text-sm font-extrabold leading-5">{carName(car)} · {car.year}</h3>
        <div className="mt-1 text-brand text-[17px] font-black">{fmt(car.price)} {LOCAL_SYMBOL}</div>
        <div className="text-[11px] font-semibold text-muted-foreground">≈ ${fmt(usd(car.price))} دولار أمريكي</div>
        <div className="mt-2 flex flex-wrap gap-1.5 text-[11px] font-bold text-muted-foreground">
          <span className="rounded-md bg-muted px-2 py-0.5">🛣️ {fmt(car.km)} كم</span>
          <span className="rounded-md bg-muted px-2 py-0.5">⛽ {car.fuel}</span>
          <span className="rounded-md bg-muted px-2 py-0.5">📍 {car.city}</span>
        </div>
        <div className="mt-3 flex gap-2">
          <button onClick={(e) => { e.stopPropagation(); onFav(car.id); }} className="flex-1 rounded-xl border border-border py-2 text-[13px] font-extrabold hover:bg-muted">
            {fav ? "♥ بالمفضلة" : "♡ مفضلة"}
          </button>
          <button onClick={(e) => { e.stopPropagation(); onCmp(car.id); }} className={cn("flex-1 rounded-xl py-2 text-[13px] font-extrabold text-white", cmp ? "bg-emerald-600" : "bg-navy")}>
            {cmp ? "✓ للمقارنة" : "⚖️ قارن"}
          </button>
        </div>
      </div>
    </article>
  );
}

export function BodyDiagram({ parts, interactive, onChange }: {
  parts: Record<string, PartState>; interactive?: boolean; onChange?: (p: Record<string, PartState>) => void;
}) {
  const [sel, setSel] = useState<string | null>(null);
  const order: PartState[] = ["original", "painted", "putty", "replaced"];
  const tap = (id: string) => {
    setSel(id);
    if (!interactive || !onChange) return;
    const cur = parts[id] ?? "original";
    onChange({ ...parts, [id]: order[(order.indexOf(cur) + 1) % 4] });
  };
  const selPart = PARTS.find((p) => p.id === sel);
  return (
    <div>
      <svg viewBox="0 0 264 140" className="w-full rounded-2xl" style={{ background: "linear-gradient(180deg,#EEF3FA,#DCE7F5)" }} role="img" aria-label="رسم هيكل السيارة">
        <ellipse cx="132" cy="126" rx="112" ry="8" fill="#0B1D3A" opacity="0.12" />
        <path d="M14 108 L40 108 L58 84 L92 66 L150 62 L182 78 L208 88 L250 96 L254 112 L214 116 L196 116 A20 20 0 0 0 156 116 L106 116 A20 20 0 0 0 66 116 L44 116 Z" fill="#B9CBE4" stroke="#0B1D3A" strokeWidth="1.6" />
        <circle cx="86" cy="116" r="17" fill="#0B1D3A" /><circle cx="86" cy="116" r="8" fill="#8FA6C4" />
        <circle cx="176" cy="116" r="17" fill="#0B1D3A" /><circle cx="176" cy="116" r="8" fill="#8FA6C4" />
        {PARTS.map((p) => {
          const st = parts[p.id] ?? "original";
          return (
            <g key={p.id} onClick={() => tap(p.id)} className="cursor-pointer">
              <rect x={p.x} y={p.y} width={p.w} height={p.h} rx="6" fill={PART_STATES[st].c} fillOpacity="0.85"
                stroke={sel === p.id ? "#FFFFFF" : "#0B1D3A"} strokeWidth={sel === p.id ? 2.4 : 1.4} />
              <text x={p.x + p.w / 2} y={p.y + p.h / 2 + 3} textAnchor="middle" fontSize="7.5" fill="#fff" fontWeight="700" pointerEvents="none">
                {p.n.split(" ")[0]}
              </text>
            </g>
          );
        })}
      </svg>
      <div className="mt-3 flex flex-wrap gap-2">
        {order.map((s) => (
          <span key={s} className="flex items-center gap-1.5 rounded-full bg-muted px-3 py-1 text-xs font-bold">
            <i className="inline-block h-3 w-3 rounded" style={{ background: PART_STATES[s].c }} />{PART_STATES[s].ar}
          </span>
        ))}
        <span className="rounded-full bg-navy px-3 py-1 text-xs font-extrabold text-white">نظافة الهيكل {bodyScore(parts)}%</span>
      </div>
      <p className="mt-2 min-h-5 text-center text-xs font-semibold text-muted-foreground">
        {selPart ? (
          <>قطعة <b className="text-foreground">{selPart.n}</b> — حالتها: <b style={{ color: PART_STATES[parts[selPart.id] ?? "original"].c }}>{PART_STATES[parts[selPart.id] ?? "original"].ar}</b>{interactive ? " (انقر للتغيير)" : ""}</>
        ) : interactive ? "انقر كل قطعة لتحديد حالتها..." : "انقر أي قطعة في الرسم لعرض حالتها الحقيقية"}
      </p>
    </div>
  );
}

export function EmptyState({ icon, title, body, action }: { icon: React.ReactNode; title: string; body?: string; action?: React.ReactNode }) {
  return (
    <div className="flex flex-col items-center px-6 py-16 text-center">
      <div className="text-muted-foreground/60">{icon}</div>
      <h3 className="mt-3 text-lg font-black">{title}</h3>
      {body && <p className="mt-1 max-w-sm text-sm leading-7 text-muted-foreground">{body}</p>}
      {action && <div className="mt-4">{action}</div>}
    </div>
  );
}
export const EmptySearch = () => <EmptyState icon={<SearchX className="h-14 w-14" />} title="لا توجد نتائج مطابقة" body="جرّب توسيع نطاق السعر أو إزالة بعض الفلاتر" />;
export const EmptyOffline = ({ retry }: { retry: () => void }) => (
  <EmptyState icon={<WifiOff className="h-14 w-14" />} title="انقطع الاتصال بالإنترنت" body="تحقق من الشبكة ثم حاول مجدداً"
    action={<button onClick={retry} className="rounded-xl bg-brand px-5 py-2.5 font-extrabold text-white">إعادة المحاولة</button>} />
);

export function Verified({ className }: { className?: string }) {
  return <BadgeCheck className={cn("inline h-4.5 w-4.5 text-sky-500", className)} />;
}

export function SectionHead({ title, onMore }: { title: string; onMore?: () => void }) {
  return (
    <div className="mt-8 mb-3.5 flex items-center justify-between">
      <h2 className="text-lg font-black">{title}</h2>
      {onMore && <button onClick={onMore} className="text-sm font-extrabold text-brand">عرض الكل ←</button>}
    </div>
  );
}

export function SkeletonCard() {
  return (
    <div className="overflow-hidden rounded-[18px] border border-border bg-card">
      <div className="h-40 animate-pulse bg-muted" />
      <div className="space-y-2.5 p-3.5">
        <div className="h-3.5 w-4/5 animate-pulse rounded bg-muted" />
        <div className="h-3.5 w-2/5 animate-pulse rounded bg-muted" />
        <div className="h-8 animate-pulse rounded-xl bg-muted" />
      </div>
    </div>
  );
}

export function notifySavedSearch() { toast.success("🔖 تم حفظ البحث — سننبّهك عند نشر سيارة مطابقة"); }
export { CarFront, Check };

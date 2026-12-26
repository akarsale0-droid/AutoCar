import React from "react";
import { Link, useLocation } from "wouter";
import { Bell, MessageCircle, Search, Sun, Moon, Plus, Home, Heart, User, LayoutGrid } from "lucide-react";
import { toast } from "sonner";
import { useTheme } from "@/contexts/ThemeContext";
import { useStore } from "@/store";
import { cn } from "@/lib/utils";

export function Logo({ dark = false }: { dark?: boolean }) {
  return (
    <Link href="/" className="flex items-center gap-2.5">
      <img src="/icon.png" alt="متجر السيارات" className="h-10 w-10 rounded-xl object-cover shadow-lg shadow-brand/30" />
      <span className="leading-tight">
        <b className={cn("block text-[17px] font-black", dark ? "text-white" : "text-navy dark:text-white")}>متجر السيارات</b>
        <small className={cn("block text-[11px] font-semibold", dark ? "text-slate-400" : "text-muted-foreground")}>سيارات جديدة ومستعملة</small>
      </span>
    </Link>
  );
}

export function Header() {
  const { theme, toggleTheme } = useTheme();
  const { setFilters } = useStore();
  const [, navigate] = useLocation();
  const [q, setQ] = React.useState("");
  const submit = (e: React.FormEvent) => { e.preventDefault(); setFilters((f) => ({ ...f, q })); navigate("/browse"); };
  return (
    <header className="sticky top-0 z-40 bg-gradient-to-l from-navy to-navy2 text-white shadow-lg">
      <div className="container flex items-center gap-3 py-3">
        <Logo dark />
        <form onSubmit={submit} className="mx-auto hidden h-11 w-full max-w-xl items-center gap-2 rounded-2xl bg-white px-3 md:flex">
          <Search className="h-5 w-5 shrink-0 text-slate-400" />
          <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="ابحث عن ماركة، موديل، مدينة..." className="w-full bg-transparent text-sm font-semibold text-navy outline-none placeholder:text-slate-400" />
          <button className="shrink-0 rounded-xl bg-brand px-4 py-1.5 text-sm font-extrabold text-white">بحث</button>
        </form>
        <nav className="ms-auto hidden items-center gap-1 text-sm font-bold lg:flex">
          <Link href="/browse" className="rounded-xl px-3 py-2 hover:bg-white/10">تصفح السيارات</Link>
          <Link href="/favorites" className="rounded-xl px-3 py-2 hover:bg-white/10">المفضلة</Link>
          <Link href="/admin" className="rounded-xl px-3 py-2 hover:bg-white/10">لوحة المدير</Link>
        </nav>
        <div className="ms-auto flex items-center gap-2 lg:ms-0">
          <button onClick={toggleTheme} aria-label="الوضع الداكن" className="grid h-10 w-10 place-items-center rounded-xl bg-white/10 hover:bg-white/20">
            {theme === "dark" ? <Sun className="h-5 w-5" /> : <Moon className="h-5 w-5" />}
          </button>
          <button onClick={() => navigate("/notifications")} aria-label="الإشعارات" className="relative grid h-10 w-10 place-items-center rounded-xl bg-white/10 hover:bg-white/20">
            <Bell className="h-5 w-5" /><i className="absolute top-2 start-2.5 h-2 w-2 rounded-full bg-brand ring-2 ring-navy" />
          </button>
          <button onClick={() => navigate("/chats")} aria-label="المحادثات" className="grid h-10 w-10 place-items-center rounded-xl bg-white/10 hover:bg-white/20">
            <MessageCircle className="h-5 w-5" />
          </button>
          <button onClick={() => navigate("/sell")} className="hidden items-center gap-1.5 rounded-xl bg-brand px-4 py-2.5 text-sm font-extrabold text-white shadow-lg shadow-brand/30 hover:bg-brand-dark sm:flex">
            <Plus className="h-4 w-4" /> أضف إعلان
          </button>
        </div>
      </div>
      <form onSubmit={submit} className="container pb-3 md:hidden">
        <div className="flex h-11 items-center gap-2 rounded-2xl bg-white px-3">
          <Search className="h-5 w-5 shrink-0 text-slate-400" />
          <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="ابحث عن ماركة، موديل، مدينة..." className="w-full bg-transparent text-sm font-semibold text-navy outline-none placeholder:text-slate-400" />
          <button className="shrink-0 rounded-xl bg-brand px-4 py-1.5 text-sm font-extrabold text-white">بحث</button>
        </div>
      </form>
    </header>
  );
}

export function MobileNav() {
  const [loc, navigate] = useLocation();
  const items = [
    { href: "/", label: "الرئيسية", icon: Home },
    { href: "/browse", label: "تصفح", icon: LayoutGrid },
    { href: "/favorites", label: "المفضلة", icon: Heart },
    { href: "/profile", label: "حسابي", icon: User },
  ];
  const isOn = (href: string) => href === "/" ? loc === "/" : loc.startsWith(href);
  return (
    <nav className="fixed inset-x-0 bottom-0 z-40 flex items-end border-t border-border bg-card px-2 pb-[env(safe-area-inset-bottom)] pt-2 shadow-[0_-6px_24px_rgba(11,29,58,0.08)] md:hidden">
      <NavBtn active={isOn("/")} icon={<Home className="h-5 w-5" />} label="الرئيسية" onClick={() => navigate("/")} />
      <NavBtn active={isOn("/browse")} icon={<LayoutGrid className="h-5 w-5" />} label="تصفح" onClick={() => navigate("/browse")} />
      <button onClick={() => navigate("/sell")} aria-label="أضف إعلان" className="-mt-6 grid h-14 w-14 shrink-0 place-items-center rounded-full border-4 border-background bg-gradient-to-br from-brand to-brand-dark text-white shadow-xl shadow-brand/40">
        <Plus className="h-7 w-7" />
      </button>
      <NavBtn active={isOn("/favorites")} icon={<Heart className="h-5 w-5" />} label="المفضلة" onClick={() => navigate("/favorites")} />
      <NavBtn active={isOn("/profile")} icon={<User className="h-5 w-5" />} label="حسابي" onClick={() => navigate("/profile")} />
    </nav>
  );
}
function NavBtn({ active, icon, label, onClick }: { active: boolean; icon: React.ReactNode; label: string; onClick: () => void }) {
  return (
    <button onClick={onClick} className={cn("flex flex-1 flex-col items-center gap-0.5 py-1 text-[11px] font-extrabold", active ? "text-navy dark:text-white" : "text-slate-400")}>
      <span className={active ? "text-brand" : ""}>{icon}</span>{label}
    </button>
  );
}

export function CompareBar() {
  const { compare, cars } = useStore();
  const [, navigate] = useLocation();
  if (compare.size === 0) return null;
  const names = cars.filter((c) => compare.has(c.id)).map((c) => c.brand).join(" · ");
  return (
    <div className="fixed inset-x-4 bottom-24 z-40 flex items-center gap-3 rounded-2xl bg-navy px-4 py-3 text-white shadow-2xl md:bottom-6 md:inset-x-auto md:end-6">
      <span className="text-lg">⚖️</span>
      <b className="flex-1 text-[13px]">{compare.size} سيارة للمقارنة — {names}</b>
      <button onClick={() => navigate("/compare")} className="rounded-xl bg-brand px-4 py-2 text-[13px] font-extrabold">قارن الآن</button>
    </div>
  );
}

export function Footer() {
  return (
    <footer className="mt-16 bg-navy text-white">
      <div className="container grid gap-8 py-12 sm:grid-cols-2 lg:grid-cols-4">
        <div>
          <Logo dark />
          <p className="mt-4 text-sm leading-7 text-slate-300">سوق السيارات الأول للبيع والشراء — جديدة ومستعملة، بفحص هيكل شفاف وثقة كاملة بين البائع والمشتري.</p>
        </div>
        <div>
          <h4 className="mb-3 font-black">تصفح</h4>
          <ul className="space-y-2 text-sm text-slate-300">
            <li><Link href="/browse" className="hover:text-brand">كل السيارات</Link></li>
            <li><Link href="/browse" className="hover:text-brand">سيارات جديدة</Link></li>
            <li><Link href="/browse" className="hover:text-brand">سيارات كهربائية</Link></li>
            <li><Link href="/sell" className="hover:text-brand">بع سيارتك</Link></li>
          </ul>
        </div>
        <div>
          <h4 className="mb-3 font-black">حسابي</h4>
          <ul className="space-y-2 text-sm text-slate-300">
            <li><Link href="/profile" className="hover:text-brand">إعلاناتي</Link></li>
            <li><Link href="/favorites" className="hover:text-brand">المفضلة والمقارنة</Link></li>
            <li><Link href="/chats" className="hover:text-brand">المحادثات</Link></li>
            <li><Link href="/notifications" className="hover:text-brand">الإشعارات</Link></li>
          </ul>
        </div>
        <div>
          <h4 className="mb-3 font-black">الدعم</h4>
          <ul className="space-y-2 text-sm text-slate-300">
            <li><a href="mailto:kenan.awad@gmail.com" className="hover:text-brand" dir="ltr">kenan.awad@gmail.com</a></li>
            <li>واتس : <a href="https://wa.me/963957372006" target="_blank" rel="noreferrer" className="hover:text-brand" dir="ltr">00963957372006</a></li>
            <li><a href="https://wa.me/963957372006" target="_blank" rel="noreferrer" className="text-brand font-bold">راسلنا واتساب الآن</a></li>
          </ul>
        </div>
      </div>
      <div className="border-t border-white/10 py-4 text-center text-xs text-slate-400">© 2026 متجر السيارات — جميع الحقوق محفوظة · الأسعار بالليرة السورية الجديدة وما يقابلها بالدولار حسب نشرة المصرف المركزي السوري (134 ل.س/دولار)</div>
    </footer>
  );
}

export function Shell({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1 pb-24 md:pb-0">{children}</main>
      <Footer />
      <MobileNav />
      <CompareBar />
    </div>
  );
}

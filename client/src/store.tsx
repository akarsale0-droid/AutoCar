import React, { createContext, useContext, useEffect, useMemo, useState } from "react";
import { toast } from "sonner";
import { SEED_CARS, SEED_CONVS, type Car, type Conversation } from "./data";

export interface Filters {
  q: string; brand: string; model: string; yearMin: string; yearMax: string;
  priceMax: number; kmMax: number; fuel: string; trans: string; city: string; color: string;
  cond: string; sort: string; type: string;
}
export const DEFAULT_FILTERS: Filters = {
  q: "", brand: "", model: "", yearMin: "", yearMax: "", priceMax: 70000000, kmMax: 300000,
  fuel: "", trans: "", city: "", color: "", cond: "all", sort: "new", type: "",
};

interface Store {
  cars: Car[]; setCars: React.Dispatch<React.SetStateAction<Car[]>>;
  favs: Set<number>; toggleFav: (id: number) => void;
  compare: Set<number>; toggleCmp: (id: number) => void;
  filters: Filters; setFilters: React.Dispatch<React.SetStateAction<Filters>>;
  convs: Conversation[]; setConvs: React.Dispatch<React.SetStateAction<Conversation[]>>;
  blockedSellers: Set<string>; blockSeller: (name: string) => void;
  reports: { carId: number; reason: string }[]; addReport: (carId: number, reason: string) => void;
  savedSearches: Filters[]; saveSearch: () => void;
}

const Ctx = createContext<Store | null>(null);
const load = <T,>(key: string, fallback: T): T => {
  try { const v = localStorage.getItem(key); return v ? (JSON.parse(v) as T) : fallback; } catch { return fallback; }
};

export function StoreProvider({ children }: { children: React.ReactNode }) {
  const [cars, setCars] = useState<Car[]>(() => load("am_cars_v3", SEED_CARS));
  const [favList, setFavList] = useState<number[]>(() => load("am_favs", [1, 3]));
  const [cmpList, setCmpList] = useState<number[]>(() => load("am_cmp", []));
  const [filters, setFilters] = useState<Filters>(DEFAULT_FILTERS);
  const [convs, setConvs] = useState<Conversation[]>(() => load("am_convs", SEED_CONVS));
  const [blocked, setBlocked] = useState<string[]>(() => load("am_blocked", []));
  const [reports, setReports] = useState<{ carId: number; reason: string }[]>(() => load("am_reports", []));
  const [savedSearches, setSavedSearches] = useState<Filters[]>(() => load("am_saved", []));

  useEffect(() => { localStorage.setItem("am_cars_v3", JSON.stringify(cars)); }, [cars]);
  useEffect(() => { localStorage.setItem("am_favs", JSON.stringify(favList)); }, [favList]);
  useEffect(() => { localStorage.setItem("am_cmp", JSON.stringify(cmpList)); }, [cmpList]);
  useEffect(() => { localStorage.setItem("am_convs", JSON.stringify(convs)); }, [convs]);
  useEffect(() => { localStorage.setItem("am_blocked", JSON.stringify(blocked)); }, [blocked]);
  useEffect(() => { localStorage.setItem("am_reports", JSON.stringify(reports)); }, [reports]);
  useEffect(() => { localStorage.setItem("am_saved", JSON.stringify(savedSearches)); }, [savedSearches]);

  const value: Store = useMemo(() => ({
    cars, setCars,
    favs: new Set(favList),
    toggleFav: (id) => {
      setFavList((prev) => {
        const has = prev.includes(id);
        toast.success(has ? "أُزيلت من المفضلة" : "أُضيفت إلى المفضلة ♥");
        return has ? prev.filter((x) => x !== id) : [...prev, id];
      });
    },
    compare: new Set(cmpList),
    toggleCmp: (id) => {
      setCmpList((prev) => {
        if (prev.includes(id)) return prev.filter((x) => x !== id);
        if (prev.length >= 3) { toast.error("المقارنة بحد أقصى 3 سيارات ⚖️"); return prev; }
        toast.success("أُضيفت للمقارنة ⚖️");
        return [...prev, id];
      });
    },
    filters, setFilters, convs, setConvs,
    blockedSellers: new Set(blocked),
    blockSeller: (name) => { setBlocked((p) => [...new Set([...p, name])]); toast.success("تم حظر البائع وإخفاء إعلاناته 🚫"); },
    reports,
    addReport: (carId, reason) => setReports((p) => [...p, { carId, reason }]),
    savedSearches,
    saveSearch: () => { setSavedSearches((p) => [filters, ...p]); toast.success("🔖 تم حفظ البحث — سننبّهك عند نشر سيارة مطابقة"); },
  }), [cars, favList, cmpList, filters, convs, blocked, reports, savedSearches]);

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useStore() {
  const v = useContext(Ctx);
  if (!v) throw new Error("useStore outside provider");
  return v;
}

export function applyFilters(cars: Car[], f: Filters, blocked: Set<string>): Car[] {
  let list = cars.filter((c) => !blocked.has(c.seller));
  if (f.cond === "new") list = list.filter((c) => c.cond === "new");
  if (f.cond === "used") list = list.filter((c) => c.cond === "used");
  if (f.cond === "electric") list = list.filter((c) => c.fuel === "كهرباء" || c.fuel === "هجين");
  if (f.brand) list = list.filter((c) => c.brand === f.brand);
  if (f.model) list = list.filter((c) => c.model === f.model);
  if (f.type) list = list.filter((c) => c.body === f.type || (f.type === "كهربائية" && c.fuel === "كهرباء") || (f.type === "هجينة" && c.fuel === "هجين"));
  if (f.yearMin) list = list.filter((c) => c.year >= +f.yearMin);
  if (f.yearMax) list = list.filter((c) => c.year <= +f.yearMax);
  if (f.priceMax < 70000000) list = list.filter((c) => c.price <= f.priceMax);
  if (f.kmMax < 300000) list = list.filter((c) => c.km <= f.kmMax);
  if (f.fuel) list = list.filter((c) => c.fuel === f.fuel);
  if (f.trans) list = list.filter((c) => c.trans === f.trans);
  if (f.city) list = list.filter((c) => c.city === f.city);
  if (f.color) list = list.filter((c) => c.color === f.color);
  if (f.q.trim()) { const q = f.q.trim(); list = list.filter((c) => `${c.brand} ${c.model} ${c.city} ${c.body}`.includes(q)); }
  const sorted = [...list];
  if (f.sort === "low") sorted.sort((a, b) => a.price - b.price);
  if (f.sort === "high") sorted.sort((a, b) => b.price - a.price);
  if (f.sort === "km") sorted.sort((a, b) => a.km - b.km);
  if (f.sort === "year") sorted.sort((a, b) => b.year - a.year);
  if (f.sort === "new") sorted.sort((a, b) => a.days - b.days);
  return sorted;
}

import { useCallback, useEffect, useRef, useState } from "react";
import { APP_NAME_AR, APP_NAME_EN } from "@/data";

const SESSION_KEY = "storecar_splash_seen";

/**
 * Animated welcome screen (web parity with the Flutter splash):
 * green gradient backdrop, the car drifts in from the left to the centre
 * with a tire-skid sound and smoke puffs, brand text fades in, then the
 * site continues. Shown once per browser session; tap or "تخطي" skips.
 * Audio is fully guarded — a playback failure never breaks the page.
 */
export function Splash() {
  const [visible, setVisible] = useState<boolean>(() => {
    try {
      return sessionStorage.getItem(SESSION_KEY) !== "1";
    } catch {
      return true;
    }
  });
  const [leaving, setLeaving] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const doneRef = useRef(false);

  const finish = useCallback(() => {
    if (doneRef.current) return;
    doneRef.current = true;
    try {
      sessionStorage.setItem(SESSION_KEY, "1");
    } catch {
      /* storage unavailable — splash simply shows again next visit */
    }
    try {
      audioRef.current?.pause();
    } catch {
      /* ignore */
    }
    setLeaving(true);
    window.setTimeout(() => setVisible(false), 450);
  }, []);

  useEffect(() => {
    if (!visible) return;
    // Tire-skid sound while the car slides in (best-effort only).
    try {
      const audio = new Audio("/assets/tire_skid.wav");
      audio.volume = 0.85;
      audioRef.current = audio;
      audio.play().catch(() => {
        /* autoplay policies may block sound — animation continues silently */
      });
    } catch {
      /* ignore */
    }
    const t = window.setTimeout(finish, 3500);
    return () => {
      window.clearTimeout(t);
      try {
        audioRef.current?.pause();
      } catch {
        /* ignore */
      }
    };
  }, [visible, finish]);

  if (!visible) return null;

  return (
    <div
      onClick={finish}
      className={`fixed inset-0 z-[100] cursor-pointer overflow-hidden bg-gradient-to-b from-[#0E7A3E] via-[#0A5C2E] to-[#06401F] text-white transition-opacity duration-500 ${leaving ? "pointer-events-none opacity-0" : "opacity-100"}`}
      role="button"
      aria-label="صفحة ترحيب متجر السيارات"
    >
      {/* soft decorative glows */}
      <div className="absolute -top-[70px] -right-[60px] h-55 w-55 rounded-full bg-white/10" />
      <div className="absolute top-[55%] -left-20 h-65 w-65 rounded-full bg-white/5" />

      {/* brand text */}
      <div className="splash-brand absolute inset-x-0 top-[13%] px-6 text-center">
        <div className="text-[42px] leading-tight font-black drop-shadow-[0_4px_14px_rgba(0,0,0,0.35)] sm:text-5xl">
          {APP_NAME_AR}
        </div>
        <div className="mt-2 text-lg font-semibold tracking-[0.3em] text-white/85" dir="ltr">
          {APP_NAME_EN}
        </div>
        <div className="mt-2.5 text-[15px] text-white/75">سيارات جديدة ومستعملة · بيع وشراء بثقة</div>
      </div>

      {/* skip */}
      <button
        onClick={(e) => {
          e.stopPropagation();
          finish();
        }}
        className="absolute top-4 start-4 rounded-xl px-3 py-2 text-sm font-bold text-white hover:bg-white/10"
      >
        تخطي ⏭
      </button>

      {/* road */}
      <div className="absolute inset-x-0 bottom-[24%] h-[54px] bg-[#263238]">
        <div className="h-0.5 bg-white/85" />
        <div className="flex h-full items-center justify-evenly px-2">
          {Array.from({ length: 9 }).map((_, i) => (
            <span key={i} className="h-[5px] w-8 rounded bg-white/90" />
          ))}
        </div>
      </div>

      {/* drifting car + smoke */}
      <div className="splash-car absolute bottom-[calc(24%+14px)] w-[78%] max-w-[560px]" dir="ltr">
        <img src="/assets/splash_car.png" alt="" className="w-full" draggable={false} />
        <div className="pointer-events-none absolute bottom-0 left-[10%] h-full w-40" aria-hidden>
          {Array.from({ length: 7 }).map((_, i) => (
            <span key={i} className="splash-puff absolute rounded-full bg-white" style={{ animationDelay: `${i * 0.32}s` }} />
          ))}
        </div>
      </div>

      {/* loading dots */}
      <div className="absolute inset-x-0 bottom-11 flex justify-center gap-1.5" aria-hidden>
        {[0, 1, 2].map((i) => (
          <span key={i} className="splash-dot h-2.5 w-2.5 rounded-full bg-white" style={{ animationDelay: `${i * 0.3}s` }} />
        ))}
      </div>

      <style>{`
        @keyframes splashDrive {
          0% { transform: translateX(-110vw) rotate(0.05rad); }
          55% { transform: translateX(-38vw) rotate(0.035rad); }
          78% { transform: translateX(-16vw) rotate(0.012rad); }
          100% { transform: translateX(-12vw) rotate(0rad); }
        }
        @keyframes splashBrandIn {
          from { opacity: 0; transform: translateY(14px); }
          to { opacity: 1; transform: translateY(0); }
        }
        @keyframes splashPuff {
          0% { width: 14px; height: 14px; left: 0; bottom: 6px; opacity: 0.55; }
          100% { width: 60px; height: 60px; left: -90px; bottom: 28px; opacity: 0; }
        }
        @keyframes splashDotPulse {
          0%, 100% { transform: scale(0.7); opacity: 0.6; }
          50% { transform: scale(1.25); opacity: 1; }
        }
        .splash-car { animation: splashDrive 2.6s cubic-bezier(0.22, 0.61, 0.36, 1) forwards; }
        .splash-brand { opacity: 0; animation: splashBrandIn 0.7s ease-out 0.9s forwards; }
        .splash-puff { animation: splashPuff 1.8s ease-out infinite; }
        .splash-dot { animation: splashDotPulse 0.9s ease-in-out infinite; }
        @media (prefers-reduced-motion: reduce) {
          .splash-car, .splash-brand, .splash-puff, .splash-dot { animation-duration: 0.01s; animation-delay: 0s; }
        }
      `}</style>
    </div>
  );
}

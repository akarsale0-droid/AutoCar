import { useCallback, useEffect, useRef, useState } from "react";
import { APP_NAME_EN } from "@/data";

const SESSION_KEY = "storecar_splash_seen";

/**
 * Animated welcome screen (web parity with the Flutter splash):
 * solid navy backdrop with only two elements centred — a white line-art
 * luxury sedan rendered as SVG layers (body under two independently
 * rotating wheels) that drives in from the right, overshoots, drifts and
 * settles — then the "Store Car" wordmark appears letter by letter. The
 * synthesized drift sound (engine + screech + wind) plays underneath.
 * Shown once per browser session; tap anywhere skips.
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
    // Drift sound (engine + screech + wind, 4.4s) matched to the drive-in.
    try {
      const audio = new Audio("/assets/drift.wav");
      audio.volume = 0.9;
      audioRef.current = audio;
      audio.play().catch(() => {
        /* autoplay policies may block sound — animation continues silently */
      });
    } catch {
      /* ignore */
    }
    const t = window.setTimeout(finish, 4100);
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
      className={`fixed inset-0 z-[100] cursor-pointer overflow-hidden bg-[#0A0A6E] text-white transition-opacity duration-500 ${leaving ? "pointer-events-none opacity-0" : "opacity-100"}`}
      role="button"
      aria-label="صفحة ترحيب متجر السيارات"
    >
      <div className="flex h-full flex-col items-center justify-center px-[18px] pb-[18px]">
        {/* white line-art sedan: body layer over two spinning wheel layers */}
        <div className="splash-stage relative w-[min(73vw,475px)]" dir="ltr">
          <div
            className="splash-carwrap relative w-full"
            role="img"
            aria-label="رسم خطي أبيض لسيارة سيدان فاخرة تنجرف وتتوقف في وسط الشاشة"
          >
            <svg className="block h-auto w-full overflow-visible" viewBox="0 0 900 360" aria-hidden="true">
              {/* luxury sports sedan, clean white line art (front to the left) */}
              <g fill="none" stroke="#ffffff" strokeLinecap="round" strokeLinejoin="round">
                <path strokeWidth="13" d="M64 244 C58 222 76 208 118 200 L318 184 C368 128 420 102 500 100 C580 100 648 128 716 172 L812 188 C842 194 856 212 852 240 C848 264 832 276 802 278 L762 278 A72 72 0 0 0 618 278 L282 278 A72 72 0 0 0 138 278 L98 278 C76 278 66 264 64 244 Z" />
                <path strokeWidth="10" d="M342 182 C384 132 430 116 498 115 C564 116 618 140 674 180" />
                <path strokeWidth="9" d="M514 116 L518 182" />
                <path strokeWidth="8" opacity=".85" d="M132 224 C360 205 640 205 830 230" />
                <path strokeWidth="6" opacity=".55" d="M296 260 L604 260" />
                <path strokeWidth="7" opacity=".7" d="M474 198 C480 226 482 252 480 274" />
                <path strokeWidth="7" opacity=".7" d="M596 200 C602 226 606 250 606 272" />
                <path strokeWidth="8" d="M422 226 L464 226" />
                <path strokeWidth="8" d="M544 226 L586 226" />
                <path strokeWidth="7" d="M304 212 L348 206 L340 226 L302 230 Z" />
                <path strokeWidth="7" opacity=".8" d="M74 254 L132 250" />
                <path strokeWidth="9" d="M332 172 q-40 -10 -50 10 q20 16 52 8" />
              </g>
              <path d="M78 218 L170 205 L152 227 L84 235 Z" fill="#ffffff" />
              <path d="M92 223 L148 214" stroke="#0a0a6e" strokeWidth="6" strokeLinecap="round" />
              <path d="M784 212 L844 223 L840 241 L790 235 L786 224 Z" fill="#ffffff" opacity=".92" />

              {/* front wheel — spins while driving (tire r54+6 inscribed, stays circular) */}
              <g className="splash-wheel">
                <circle cx="210" cy="278" r="54" fill="#0a0a6e" stroke="#ffffff" strokeWidth="12" />
                <circle cx="210" cy="278" r="40" fill="none" stroke="#ffffff" strokeWidth="5" opacity=".9" />
                <g stroke="#ffffff" strokeWidth="6" strokeLinecap="round">
                  <path d="M210 278 L210 242" /><path d="M210 278 L231 249" /><path d="M210 278 L244 267" />
                  <path d="M210 278 L244 289" /><path d="M210 278 L231 307" /><path d="M210 278 L210 314" />
                  <path d="M210 278 L189 307" /><path d="M210 278 L176 289" /><path d="M210 278 L176 267" />
                  <path d="M210 278 L189 249" />
                </g>
                <circle cx="210" cy="278" r="9" fill="#ffffff" />
              </g>
              {/* rear wheel */}
              <g className="splash-wheel">
                <circle cx="690" cy="278" r="54" fill="#0a0a6e" stroke="#ffffff" strokeWidth="12" />
                <circle cx="690" cy="278" r="40" fill="none" stroke="#ffffff" strokeWidth="5" opacity=".9" />
                <g stroke="#ffffff" strokeWidth="6" strokeLinecap="round">
                  <path d="M690 278 L690 242" /><path d="M690 278 L711 249" /><path d="M690 278 L724 267" />
                  <path d="M690 278 L724 289" /><path d="M690 278 L711 307" /><path d="M690 278 L690 314" />
                  <path d="M690 278 L669 307" /><path d="M690 278 L656 289" /><path d="M690 278 L656 267" />
                  <path d="M690 278 L669 249" />
                </g>
                <circle cx="690" cy="278" r="9" fill="#ffffff" />
              </g>
            </svg>
          </div>
        </div>

        {/* wordmark appears letter by letter */}
        <h1 className="mt-1.5 max-w-[96vw] text-[clamp(42px,11vw,68px)] leading-[1.05] font-extrabold whitespace-nowrap text-white" dir="ltr" aria-label={APP_NAME_EN}>
          <span className="inline-block whitespace-nowrap" aria-hidden="true">
            {APP_NAME_EN.split("").map((ch, i) =>
              ch === " " ? (
                <span key={i} className="inline-block">&nbsp;</span>
              ) : (
                <span key={i} className="splash-ch inline-block" style={{ ["--i" as string]: i }}>{ch}</span>
              ),
            )}
          </span>
        </h1>
      </div>

      <style>{`
        .splash-carwrap { transform: translateX(125vw); will-change: transform; animation: splashCarDrive 3.2s cubic-bezier(.16,.84,.3,1) forwards; }
        @keyframes splashCarDrive {
          0% { transform: translateX(125vw) translateY(0) rotate(0deg); }
          18% { transform: translateX(52vw) translateY(-4px) rotate(-.6deg); }
          34% { transform: translateX(-7vw) translateY(2px) rotate(1.1deg); }
          46% { transform: translateX(-11vw) translateY(-3px) rotate(-3.4deg); }
          58% { transform: translateX(-4vw) translateY(3px) rotate(2.2deg); }
          70% { transform: translateX(1.6vw) translateY(-5px) rotate(-1deg); }
          80% { transform: translateX(0) translateY(4px) rotate(.4deg); }
          88% { transform: translateX(0) translateY(-3px) rotate(0deg); }
          94% { transform: translateX(0) translateY(2px); }
          100% { transform: translateX(0) translateY(0); }
        }
        .splash-wheel { transform-box: fill-box; transform-origin: center; animation: splashWheelSpin .457s linear 7; }
        @keyframes splashWheelSpin { to { transform: rotate(-360deg); } }
        .splash-ch { transform: translateY(26px); opacity: 0; animation: splashLetterIn .6s cubic-bezier(.2,1.4,.35,1) forwards; animation-delay: calc(450ms + var(--i) * 55ms); }
        @keyframes splashLetterIn { to { transform: translateY(0); opacity: 1; } }
        @media (prefers-reduced-motion: reduce) {
          .splash-carwrap { animation: splashCarFade .8s ease forwards; }
          .splash-wheel { animation: none; }
          @keyframes splashCarFade { from { transform: none; opacity: 0; } to { transform: none; opacity: 1; } }
        }
      `}</style>
    </div>
  );
}

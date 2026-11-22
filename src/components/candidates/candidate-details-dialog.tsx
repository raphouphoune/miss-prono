"use client";

import Image from "next/image";
import { useEffect } from "react";
import { ArrowUpRight, BriefcaseBusiness, CalendarDays, Heart, MapPin, Ruler, UserRound, X } from "lucide-react";
import type { Candidate } from "@/types";

export function CandidateDetailsDialog({ candidate, onClose }: { candidate: Candidate | null; onClose: () => void }) {
  useEffect(() => {
    if (!candidate) return;
    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const onKeyDown = (event: KeyboardEvent) => { if (event.key === "Escape") onClose(); };
    window.addEventListener("keydown", onKeyDown);
    return () => {
      document.body.style.overflow = previousOverflow;
      window.removeEventListener("keydown", onKeyDown);
    };
  }, [candidate, onClose]);

  if (!candidate) return null;

  return (
    <div className="fixed inset-0 z-[60] flex items-start justify-center overflow-y-auto overscroll-contain bg-black/80 p-3 backdrop-blur-sm sm:items-center sm:p-6" onMouseDown={(event) => { if (event.target === event.currentTarget) onClose(); }}>
      <section role="dialog" aria-modal="true" aria-labelledby="candidate-dialog-title" className="relative grid h-[calc(100svh-1.5rem)] w-full max-w-3xl grid-rows-[minmax(0,36svh)_minmax(0,1fr)] overflow-hidden rounded-2xl border border-gold/25 bg-[#171614] shadow-2xl sm:h-[min(88svh,760px)] sm:grid-rows-[minmax(0,1fr)] md:grid-cols-[minmax(220px,0.8fr)_minmax(0,1.2fr)]">
        <div className="relative min-h-0 bg-[#211a12]">
          <Image src={candidate.imageSrc} alt={`Portrait de ${candidate.name}, Miss ${candidate.region} 2027`} fill sizes="(max-width: 767px) 100vw, 40vw" className="object-contain" />
          <span className="absolute left-4 top-4 rounded-full border border-gold/25 bg-black/55 px-3 py-1.5 text-xs font-medium text-champagne backdrop-blur">N° {String(candidate.number).padStart(2, "0")}</span>
        </div>
        <div className="relative min-h-0 overflow-y-auto overscroll-contain p-5 sm:p-7">
          <button type="button" onClick={onClose} aria-label="Fermer la fiche candidate" className="absolute right-3 top-3 rounded-full border border-white/10 bg-black/30 p-2 text-white/65 hover:bg-white/10 hover:text-white"><X size={18} /></button>
          <p className="section-eyebrow pr-10">Candidate Miss France 2027</p>
          <h2 id="candidate-dialog-title" className="mt-2 pr-8 font-display text-3xl leading-tight text-champagne sm:text-4xl">{candidate.name}</h2>
          <p className="mt-2 flex items-center gap-2 text-sm text-gold"><MapPin size={15} /> Miss {candidate.region}</p>
          <dl className="mt-5 grid grid-cols-2 gap-3 text-sm">
            {candidate.age && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><CalendarDays size={13} /> Âge</dt><dd className="mt-1 text-ivory">{candidate.age} ans</dd></div>}
            {candidate.heightCm && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><Ruler size={13} /> Taille</dt><dd className="mt-1 text-ivory">{candidate.heightCm} cm</dd></div>}
            {candidate.hometown && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><MapPin size={13} /> Ville</dt><dd className="mt-1 text-ivory">{candidate.hometown}</dd></div>}
            {candidate.electedAt && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><CalendarDays size={13} /> Élection régionale</dt><dd className="mt-1 text-ivory">{candidate.electedAt}</dd></div>}
            {candidate.education && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><UserRound size={13} /> Études</dt><dd className="mt-1 text-ivory">{candidate.education}</dd></div>}
            {candidate.occupation && <div className="rounded-xl border border-white/[0.08] p-3"><dt className="flex items-center gap-1.5 text-xs text-white/40"><BriefcaseBusiness size={13} /> Activité</dt><dd className="mt-1 text-ivory">{candidate.occupation}</dd></div>}
          </dl>
          {candidate.passions?.length ? <div className="mt-5"><h3 className="flex items-center gap-2 text-xs uppercase tracking-wider text-white/45"><Heart size={14} className="text-gold" /> Passions</h3><p className="mt-2 text-sm leading-6 text-ivory">{candidate.passions.join(" · ")}</p></div> : null}
          {candidate.commitments?.length ? <div className="mt-4"><h3 className="text-xs uppercase tracking-wider text-white/45">Engagements</h3><ul className="mt-2 list-inside list-disc space-y-1 text-sm leading-6 text-ivory">{candidate.commitments.map((item) => <li key={item}>{item}</li>)}</ul></div> : null}
          {candidate.biography && <div className="mt-4"><h3 className="text-xs uppercase tracking-wider text-white/45">Parcours</h3><p className="mt-2 text-sm leading-6 text-ivory">{candidate.biography}</p></div>}
          <a href={`/candidates/${candidate.slug}`} className="mt-6 inline-flex min-h-10 items-center gap-2 rounded-full border border-gold/25 px-4 text-xs font-medium text-champagne hover:bg-gold/10">Voir la fiche complète <ArrowUpRight size={14} /></a>
        </div>
      </section>
    </div>
  );
}

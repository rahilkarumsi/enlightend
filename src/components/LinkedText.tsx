import { Fragment, useMemo } from "react";
import { Link } from "react-router-dom";
import type { CharacterRef } from "../types";
import { GLOSSARY_TERMS, type GlossaryEntry } from "../glossary";

interface Props {
  text: string;
  characters: CharacterRef[];
  className?: string;
  onSelectGlossary?: (entry: GlossaryEntry) => void;
}

function escapeRegExp(s: string) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

// Renders narrative text as paragraphs, turning character names into
// links to the character page, and sacred concepts into illuminated
// dharmic gloss triggers. Longest names match first so "Lakshman"
// wins over "Ram" inside overlapping candidates.
export default function LinkedText({
  text,
  characters,
  className,
  onSelectGlossary,
}: Props) {
  const { pattern, charLookup, glossLookup } = useMemo(() => {
    const charLookup = new Map<string, string>();
    for (const c of characters) {
      charLookup.set(c.name.toLowerCase(), c.id);
      for (const alias of c.aliases) charLookup.set(alias.toLowerCase(), c.id);
    }

    const glossLookup = new Map<string, GlossaryEntry>();
    if (onSelectGlossary) {
      for (const g of GLOSSARY_TERMS) {
        const lowerTerm = g.term.toLowerCase();
        if (!charLookup.has(lowerTerm)) {
          glossLookup.set(lowerTerm, g);
        }
        for (const alias of g.aliases) {
          const lowerAlias = alias.toLowerCase();
          if (!charLookup.has(lowerAlias)) {
            glossLookup.set(lowerAlias, g);
          }
        }
      }
    }

    const allKeys = [...charLookup.keys(), ...glossLookup.keys()].sort(
      (a, b) => b.length - a.length,
    );
    const pattern = allKeys.length
      ? new RegExp(`\\b(${allKeys.map(escapeRegExp).join("|")})\\b`, "gi")
      : null;

    return { pattern, charLookup, glossLookup };
  }, [characters, onSelectGlossary]);

  const paragraphs = text.split(/\n\n+/);

  return (
    <div className={className}>
      {paragraphs.map((para, pi) => {
        if (!pattern) return <p key={pi}>{para}</p>;
        const parts = para.split(pattern);
        return (
          <p key={pi}>
            {parts.map((part, i) => {
              const lower = part.toLowerCase();
              const charId = charLookup.get(lower);
              if (charId) {
                return (
                  <Link
                    key={i}
                    className="char-link"
                    to={`/character/${charId}`}
                    viewTransition
                  >
                    {part}
                  </Link>
                );
              }
              const glossEntry = glossLookup.get(lower);
              if (glossEntry) {
                return (
                  <button
                    key={i}
                    type="button"
                    className="glossary-link"
                    onClick={() => onSelectGlossary?.(glossEntry)}
                    aria-haspopup="dialog"
                    title={`${glossEntry.term} (${glossEntry.sanskrit}): ${glossEntry.definition}`}
                  >
                    {part}
                  </button>
                );
              }
              return <Fragment key={i}>{part}</Fragment>;
            })}
          </p>
        );
      })}
    </div>
  );
}
